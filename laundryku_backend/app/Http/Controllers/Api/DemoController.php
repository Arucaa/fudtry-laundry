<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PesananResource;
use App\Models\Pesanan;
use App\Services\OrderWorkflow;
use Illuminate\Http\Request;

/**
 * Endpoint khusus demo ("Simulasi Admin" di app).
 * Di sistem sungguhan, aksi ini dilakukan admin/kasir lewat web admin.
 */
class DemoController extends Controller
{
    public function __construct(private OrderWorkflow $workflow)
    {
    }

    /** POST /api/demo/pesanan/{id}/lanjut */
    public function lanjut(Request $request, int $id): PesananResource
    {
        $pesanan = Pesanan::milik($request->user())->findOrFail($id);
        $this->workflow->advance($pesanan, $request->user());

        return new PesananResource($pesanan->fresh(Pesanan::RELASI));
    }

    /** POST /api/demo/pesanan/{id}/konfirmasi-tunai */
    public function konfirmasiTunai(Request $request, int $id): PesananResource
    {
        $pesanan = Pesanan::milik($request->user())->findOrFail($id);
        $this->workflow->confirmCash($pesanan, $request->user());

        return new PesananResource($pesanan->fresh(Pesanan::RELASI));
    }
}
