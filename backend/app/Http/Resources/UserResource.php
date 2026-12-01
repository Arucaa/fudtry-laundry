<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id_user,
            'nama' => $this->nama_user,
            'username' => $this->username,
            'email' => $this->email,
            'no_hp' => $this->no_hp,
            'foto' => $this->foto,
            'alamat' => $this->pelanggan?->alamat,
        ];
    }
}
