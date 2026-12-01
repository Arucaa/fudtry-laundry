<?php

namespace App\Services;

use App\Enums\StatusId;
use App\Models\Layanan;
use App\Models\MetodePembayaran;
use App\Models\Notifikasi;
use App\Models\Pembayaran;
use App\Models\Pesanan;
use App\Models\RiwayatStatus;
use App\Models\StatusPesanan;
use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Seluruh aturan bisnis pesanan: buat, batal, bayar, dan pindah status.
 * Setiap perubahan status otomatis mencatat riwayat_status + notifikasi.
 */
class OrderWorkflow
{
    /** Buat pesanan baru dari app (status awal: Menunggu Dijemput). */
    public function create(User $user, array $data): Pesanan
    {
        return DB::transaction(function () use ($user, $data) {
            $pelanggan = $user->pelanggan;
            if (!$pelanggan) {
                abort(403, 'Akun ini bukan akun pelanggan.');
            }

            $layanan = Layanan::where('aktif', true)->findOrFail($data['layanan_id']);
            $harga = $data['kecepatan'] === 'express'
                ? $layanan->harga_express
                : $layanan->harga_reguler;

            $pesanan = Pesanan::create([
                'no_pesanan' => $this->nextNumber(),
                'id_pelanggan' => $pelanggan->id_pelanggan,
                'id_status' => StatusId::MenungguDijemput->value,
                'sumber_order' => 'aplikasi',
                'kecepatan' => $data['kecepatan'],
                'pemisahan' => $data['pemisahan'],
                'alamat' => $data['alamat'],
                'jadwal_jemput' => $data['jadwal_jemput'],
                'jumlah_kantong' => $data['jumlah_kantong'],
                'catatan' => $data['catatan'] ?? null,
                'tgl_masuk' => now(),
            ]);

            // Harga final dihitung saat pesanan ditimbang (subtotal 0 dulu).
            $pesanan->detail()->create([
                'id_layanan' => $layanan->id_layanan,
                'jumlah_estimasi' => $data['jumlah_estimasi'],
                'jumlah' => $data['jumlah_estimasi'],
                'harga_satuan' => $harga,
                'subtotal' => 0,
            ]);

            $this->record($pesanan, StatusId::MenungguDijemput, $user);

            return $pesanan;
        });
    }

    /** Batalkan pesanan (soft delete). Hanya boleh sebelum dijemput. */
    public function cancel(Pesanan $pesanan, User $by): Pesanan
    {
        if ($pesanan->id_status !== StatusId::MenungguDijemput->value) {
            abort(409, 'Pesanan sudah dijemput, tidak bisa dibatalkan.');
        }

        DB::transaction(function () use ($pesanan, $by) {
            $this->record(
                $pesanan,
                StatusId::Dibatalkan,
                $by,
                'Pesanan Dibatalkan',
                "Pesanan {$pesanan->no_pesanan} dibatalkan sebelum dijemput"
            );
        });

        return $pesanan;
    }

    /**
     * Pelanggan memilih metode bayar saat status Menunggu Pembayaran.
     * QRIS  : langsung lunas, pembayaran dicatat, status -> Dicuci.
     * Tunai : status -> Dicuci, belum dibayar (dikonfirmasi saat Dalam Pengiriman).
     */
    public function pay(Pesanan $pesanan, string $metode, User $by): Pesanan
    {
        if ($pesanan->id_status !== StatusId::MenungguPembayaran->value || $pesanan->id_metode !== null) {
            abort(409, 'Pesanan belum bisa dibayar.');
        }

        $method = MetodePembayaran::where('nama_metode', $metode === 'qris' ? 'QRIS' : 'Tunai')
            ->firstOrFail();

        DB::transaction(function () use ($pesanan, $method, $metode, $by) {
            $pesanan->update(['id_metode' => $method->id_metode]);
            if ($metode === 'qris') {
                $this->markPaid($pesanan, $method, $by);
            }
            $this->record($pesanan, StatusId::Dicuci, $by);
        });

        return $pesanan;
    }

    /** (Simulasi admin) uang tunai sudah diterima kurir. */
    public function confirmCash(Pesanan $pesanan, User $by): Pesanan
    {
        $pesanan->loadMissing('metode');
        $method = $pesanan->metode;

        if (!$method || $method->nama_metode !== 'Tunai' || $pesanan->status_bayar === 'lunas') {
            abort(409, 'Tidak ada pembayaran tunai yang perlu dikonfirmasi.');
        }
        if ($pesanan->id_status !== StatusId::DalamPengiriman->value) {
            abort(409, 'Tunai dikonfirmasi saat pesanan dalam pengiriman.');
        }

        DB::transaction(fn () => $this->markPaid($pesanan, $method, $by));

        return $pesanan;
    }

    /** (Simulasi admin) maju ke tahap berikutnya. */
    public function advance(Pesanan $pesanan, User $by): Pesanan
    {
        $pesanan->loadMissing('metode');
        $current = StatusId::from($pesanan->id_status);

        if ($current === StatusId::Selesai || $current === StatusId::Dibatalkan) {
            abort(409, 'Pesanan sudah selesai atau dibatalkan.');
        }
        if ($current === StatusId::MenungguPembayaran && $pesanan->id_metode === null) {
            abort(409, 'Menunggu pelanggan memilih metode pembayaran.');
        }
        if ($current === StatusId::DalamPengiriman
            && $pesanan->metode?->nama_metode === 'Tunai'
            && $pesanan->status_bayar !== 'lunas') {
            abort(409, 'Konfirmasi tunai diterima terlebih dahulu.');
        }

        $next = StatusId::from($current->value + 1);

        DB::transaction(function () use ($pesanan, $next, $by) {
            if ($next === StatusId::Diterima) {
                $this->weigh($pesanan);
            }
            if ($next === StatusId::Selesai) {
                $pesanan->update(['tgl_selesai' => now()]);
            }
            $this->record($pesanan, $next, $by);
        });

        return $pesanan;
    }

    // ------------------------------------------------------------------

    /** Simulasi timbang: kiloan +0,5 kg dari estimasi, lalu hitung tagihan. */
    private function weigh(Pesanan $pesanan): void
    {
        $detail = $pesanan->detail()->with('layanan')->firstOrFail();
        $isKg = $detail->layanan->satuan_hitung === 'kg';

        $final = (float) $detail->jumlah_estimasi + ($isKg ? 0.5 : 0);
        $subtotal = (int) round((float) $detail->harga_satuan * $final);

        $detail->update(['jumlah' => $final, 'subtotal' => $subtotal]);
        $pesanan->update([
            'berat' => $isKg ? $final : null,
            'subtotal' => $subtotal,
            'total_tagihan' => $subtotal, // antar jemput gratis
        ]);
    }

    private function markPaid(Pesanan $pesanan, MetodePembayaran $method, User $by): void
    {
        $pesanan->update(['status_bayar' => 'lunas']);
        Pembayaran::create([
            'id_pesanan' => $pesanan->id_pesanan,
            'id_metode' => $method->id_metode,
            'id_user' => $by->id_user,
            'jenis' => 'pelunasan',
            'jumlah' => $pesanan->total_tagihan,
            'tgl_bayar' => now(),
        ]);
    }

    /** Ubah status + catat riwayat + kirim notifikasi (jika status.kirim_notifikasi). */
    private function record(
        Pesanan $pesanan,
        StatusId $status,
        User $by,
        ?string $judul = null,
        ?string $isi = null
    ): void {
        $pesanan->update(['id_status' => $status->value]);

        RiwayatStatus::create([
            'id_pesanan' => $pesanan->id_pesanan,
            'id_status' => $status->value,
            'id_user' => $by->id_user,
            'waktu' => now(),
        ]);

        $info = StatusPesanan::find($status->value);
        $pesanan->loadMissing('pelanggan');
        $owner = $pesanan->pelanggan?->id_user;

        if ($owner && $info?->kirim_notifikasi) {
            Notifikasi::create([
                'id_user' => $owner,
                'id_pesanan' => $pesanan->id_pesanan,
                'id_status' => $status->value,
                'judul' => $judul ?? $info->nama_status,
                'isi' => $isi ?? $info->deskripsi,
            ]);
        }
    }

    /** Format ORD-yymmdd-001 (urut per hari). */
    private function nextNumber(): string
    {
        $prefix = 'ORD-' . now()->format('ymd') . '-';

        $last = Pesanan::where('no_pesanan', 'like', $prefix . '%')
            ->lockForUpdate()
            ->orderByDesc('no_pesanan')
            ->value('no_pesanan');

        $n = $last ? ((int) substr($last, -3)) + 1 : 1;

        return $prefix . str_pad((string) $n, 3, '0', STR_PAD_LEFT);
    }
}
