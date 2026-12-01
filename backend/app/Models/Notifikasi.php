<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Notifikasi extends Model
{
    const UPDATED_AT = null; // tabel hanya punya created_at

    protected $table = 'notifikasi';
    protected $primaryKey = 'id_notifikasi';

    protected $fillable = [
        'id_user', 'id_pesanan', 'id_status', 'judul', 'isi', 'dibaca',
    ];

    protected $casts = [
        'id_status' => 'integer',
        'dibaca' => 'boolean',
        'created_at' => 'datetime',
    ];
}
