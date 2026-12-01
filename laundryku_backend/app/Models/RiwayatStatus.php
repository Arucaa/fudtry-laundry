<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class RiwayatStatus extends Model
{
    public $timestamps = false;

    protected $table = 'riwayat_status';
    protected $primaryKey = 'id_riwayat';

    protected $fillable = ['id_pesanan', 'id_status', 'id_user', 'waktu', 'catatan'];

    protected $casts = [
        'id_status' => 'integer',
        'waktu' => 'datetime',
    ];
}
