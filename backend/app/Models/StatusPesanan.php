<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class StatusPesanan extends Model
{
    public $timestamps = false;

    protected $table = 'status_pesanan';
    protected $primaryKey = 'id_status';

    protected $casts = ['kirim_notifikasi' => 'boolean'];
}
