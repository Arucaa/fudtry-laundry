<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class LayananResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id_layanan,
            'nama' => $this->nama_layanan,
            'satuan' => $this->satuan_hitung,
            'harga_reguler' => (int) $this->harga_reguler,
            'harga_express' => (int) $this->harga_express,
            'estimasi_reguler_jam' => (int) $this->estimasi_reguler_jam,
            'estimasi_express_jam' => (int) $this->estimasi_express_jam,
        ];
    }
}
