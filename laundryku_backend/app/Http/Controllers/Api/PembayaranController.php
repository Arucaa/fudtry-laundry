<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PesananResource;
use App\Models\Pesanan;
use App\Services\OrderWorkflow;
use Illuminate\Http\Request;

class PembayaranController extends Controller
{
    public function __construct(private OrderWorkflow $workflow)
    {
    }

    /** POST /api/pesanan/{id}/bayar  body: {"metode": "qris" | "tunai"} */
    public function store(Request $request, int $id): PesananResource
    {
        $data = $request->validate(['metode' => 'required|in:qris,tunai']);

        $pesanan = Pesanan::milik($request->user())->findOrFail($id);
        $this->workflow->pay($pesanan, $data['metode'], $request->user());

        return new PesananResource($pesanan->fresh(Pesanan::RELASI));
    }
}
