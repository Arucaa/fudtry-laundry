<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\Pelanggan;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    /** POST /api/register - buat akun pelanggan (users + pelanggan) lalu langsung login. */
    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'nama' => 'required|string|max:100',
            'no_hp' => 'required|string|max:20|unique:users,no_hp',
            'email' => 'required|email|max:100|unique:users,email',
            'password' => 'required|string|min:6|confirmed',
            'alamat' => 'required|string',
        ]);

        $user = DB::transaction(function () use ($data) {
            $user = User::create([
                'nama_user' => $data['nama'],
                'username' => $data['email'],
                'email' => $data['email'],
                'password_hash' => Hash::make($data['password']),
                'role' => 'pelanggan',
                'no_hp' => $data['no_hp'],
                'aktif' => true,
            ]);

            Pelanggan::create([
                'id_user' => $user->id_user,
                'nama_pelanggan' => $data['nama'],
                'no_hp' => $data['no_hp'],
                'alamat' => $data['alamat'],
            ]);

            return $user;
        });

        return $this->tokenResponse($user, 201);
    }

    /** POST /api/login - identifier boleh email, no HP, atau username. */
    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'identifier' => 'required|string',
            'password' => 'required|string',
        ]);

        $id = trim($data['identifier']);

        $user = User::where('role', 'pelanggan')
            ->where('aktif', true)
            ->where(function ($q) use ($id) {
                $q->where('email', $id)->orWhere('no_hp', $id)->orWhere('username', $id);
            })
            ->first();

        if (!$user || !Hash::check($data['password'], $user->password_hash)) {
            return response()->json(['message' => 'Email/No. HP atau password salah'], 401);
        }

        return $this->tokenResponse($user, 200);
    }

    /** POST /api/logout - cabut token yang sedang dipakai. */
    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Berhasil logout']);
    }

    private function tokenResponse(User $user, int $status): JsonResponse
    {
        $user->load('pelanggan');

        return response()->json([
            'token' => $user->createToken('mobile')->plainTextToken,
            'user' => new UserResource($user),
        ], $status);
    }
}
