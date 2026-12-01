<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pembayaran extends Model
{
    public $timestamps = false;

    protected $table = 'pembayaran';
    protected $primaryKey = 'id_pembayaran';

    protected $fillable = [
        'id_pesanan', 'id_metode', 'id_user', 'jenis', 'jumlah', 'tgl_bayar',
    ];

    protected $casts = ['tgl_bayar' => 'datetime'];
}
