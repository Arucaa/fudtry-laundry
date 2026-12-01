<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\Pelanggan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class ProfileController extends Controller
{
    /** GET /api/me */
    public function show(Request $request): UserResource
    {
        return new UserResource($request->user()->load('pelanggan'));
    }

    /** PUT /api/me - password boleh kosong (= tidak diganti). */
    public function update(Request $request): UserResource
    {
        $user = $request->user();

        $data = $request->validate([
            'nama' => 'required|string|max:100',
            'no_hp' => [
                'required', 'string', 'max:20',
                Rule::unique('users', 'no_hp')->ignore($user->id_user, 'id_user'),
            ],
            'email' => [
                'required', 'email', 'max:100',
                Rule::unique('users', 'email')->ignore($user->id_user, 'id_user'),
            ],
            'alamat' => 'required|string',
            'password' => 'nullable|string|min:6|confirmed',
        ]);

        DB::transaction(function () use ($user, $data) {
            $attrs = [
                'nama_user' => $data['nama'],
                'no_hp' => $data['no_hp'],
                'email' => $data['email'],
            ];
            // username pelanggan = email, ikut diperbarui
            if ($user->username === $user->email) {
                $attrs['username'] = $data['email'];
            }
            if (!empty($data['password'])) {
                $attrs['password_hash'] = Hash::make($data['password']);
            }
            $user->update($attrs);

            Pelanggan::updateOrCreate(
                ['id_user' => $user->id_user],
                [
                    'nama_pelanggan' => $data['nama'],
                    'no_hp' => $data['no_hp'],
                    'alamat' => $data['alamat'],
                ]
            );
        });

        return new UserResource($user->fresh('pelanggan'));
    }
}
