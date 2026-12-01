<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\LayananResource;
use App\Models\Layanan;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class LayananController extends Controller
{
    /** GET /api/layanan - layanan aktif beserta harga reguler/express. */
    public function index(): AnonymousResourceCollection
    {
        return LayananResource::collection(
            Layanan::where('aktif', true)->orderBy('id_layanan')->get()
        );
    }
}
