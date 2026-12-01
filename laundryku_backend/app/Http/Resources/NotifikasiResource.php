<?php

namespace App\Http\Resources;

use App\Enums\StatusId;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NotifikasiResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id_notifikasi,
            'judul' => $this->judul,
            'isi' => $this->isi,
            'dibaca' => (bool) $this->dibaca,
            'waktu' => $this->created_at?->format('Y-m-d H:i:s'),
            'pesanan_id' => $this->id_pesanan,
            'status_id' => $this->id_status,
            'batal' => $this->id_status === StatusId::Dibatalkan->value,
        ];
    }
}
