<?php

namespace App\Http\Resources;

use App\Enums\StatusId;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Pesanan beserta relasi: status, metode, detail.layanan, riwayat (lihat Pesanan::RELASI). */
class PesananResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $detail = $this->detail->first();
        $layanan = $detail?->layanan;
        $cancelled = $this->id_status === StatusId::Dibatalkan->value;
        $weighed = !$cancelled && $this->id_status >= StatusId::Diterima->value;
        $batal = $this->riwayat->firstWhere('id_status', StatusId::Dibatalkan->value);

        return [
            'id' => $this->id_pesanan,
            'no_pesanan' => $this->no_pesanan,
            'layanan' => [
                'id' => $layanan?->id_layanan,
                'nama' => $layanan?->nama_layanan,
                'satuan' => $layanan?->satuan_hitung,
            ],
            'kecepatan' => $this->kecepatan,   // reguler | express
            'pemisahan' => $this->pemisahan,   // digabung | pisahkan_warna
            'jumlah_kantong' => $this->jumlah_kantong,
            'jumlah_estimasi' => (float) $detail?->jumlah_estimasi,
            'jumlah_final' => $weighed ? (float) $detail?->jumlah : null,
            'alamat' => $this->alamat,
            'jadwal_jemput' => $this->jadwal_jemput?->format('Y-m-d H:i:s'),
            'catatan' => $this->catatan,
            'status' => [
                'id' => $this->id_status,
                'nama' => $this->status?->nama_status,
                'deskripsi' => $this->status?->deskripsi,
            ],
            'dibatalkan' => $cancelled,
            'dibatalkan_pada' => $batal?->waktu?->format('Y-m-d H:i:s'),
            'bisa_dibatalkan' => $this->id_status === StatusId::MenungguDijemput->value,
            'metode' => $this->metode ? strtolower($this->metode->nama_metode) : null, // qris | tunai
            'lunas' => $this->status_bayar === 'lunas',
            'subtotal' => (int) $this->subtotal,
            'total' => (int) $this->total_tagihan,
            'dibuat' => $this->tgl_masuk?->format('Y-m-d H:i:s'),
            'riwayat' => $this->riwayat->map(fn ($r) => [
                'status_id' => $r->id_status,
                'waktu' => $r->waktu?->format('Y-m-d H:i:s'),
            ])->values(),
        ];
    }
}
