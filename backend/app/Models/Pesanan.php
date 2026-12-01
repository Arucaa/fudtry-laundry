<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Pesanan extends Model
{
    /** Relasi yang selalu dimuat untuk response API. */
    public const RELASI = ['status', 'metode', 'detail.layanan', 'riwayat'];

    public $timestamps = false; // memakai tgl_masuk

    protected $table = 'pesanan';
    protected $primaryKey = 'id_pesanan';

    protected $fillable = [
        'no_pesanan', 'id_pelanggan', 'id_kasir', 'id_status', 'sumber_order',
        'kecepatan', 'pemisahan', 'alamat', 'jadwal_jemput', 'jumlah_kantong',
        'berat', 'id_metode', 'tgl_masuk', 'tgl_selesai', 'tgl_diambil',
        'subtotal', 'total_tagihan', 'status_bayar', 'catatan',
    ];

    protected $casts = [
        'id_status' => 'integer',
        'id_metode' => 'integer',
        'jumlah_kantong' => 'integer',
        'jadwal_jemput' => 'datetime',
        'tgl_masuk' => 'datetime',
        'tgl_selesai' => 'datetime',
        'tgl_diambil' => 'datetime',
    ];

    /** Hanya pesanan milik pelanggan dari user ini. */
    public function scopeMilik(Builder $query, User $user): Builder
    {
        return $query->where('id_pelanggan', $user->pelanggan?->id_pelanggan ?? 0);
    }

    public function pelanggan(): BelongsTo
    {
        return $this->belongsTo(Pelanggan::class, 'id_pelanggan', 'id_pelanggan');
    }

    public function status(): BelongsTo
    {
        return $this->belongsTo(StatusPesanan::class, 'id_status', 'id_status');
    }

    public function metode(): BelongsTo
    {
        return $this->belongsTo(MetodePembayaran::class, 'id_metode', 'id_metode');
    }

    public function detail(): HasMany
    {
        return $this->hasMany(DetailPesanan::class, 'id_pesanan', 'id_pesanan');
    }

    public function riwayat(): HasMany
    {
        return $this->hasMany(RiwayatStatus::class, 'id_pesanan', 'id_pesanan')
            ->orderBy('waktu')
            ->orderBy('id_riwayat');
    }
}
