<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MetodePembayaran extends Model
{
    public $timestamps = false;

    protected $table = 'metode_pembayaran';
    protected $primaryKey = 'id_metode';
}
