<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PesananResource;
use App\Models\Pesanan;
use App\Services\OrderWorkflow;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class PesananController extends Controller
{
    public function __construct(private OrderWorkflow $workflow)
    {
    }

    /** GET /api/pesanan - semua pesanan milik pelanggan (terbaru dulu). */
    public function index(Request $request): AnonymousResourceCollection
    {
        $list = Pesanan::with(Pesanan::RELASI)
            ->milik($request->user())
            ->orderByDesc('id_pesanan')
            ->get();

        return PesananResource::collection($list);
    }

    /** POST /api/pesanan - buat pesanan jemput. */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'layanan_id' => 'required|integer|exists:layanan,id_layanan',
            'kecepatan' => 'required|in:reguler,express',
            'pemisahan' => 'required|in:digabung,pisahkan_warna',
            'jumlah_kantong' => 'required|integer|min:1|max:50',
            'jumlah_estimasi' => 'required|numeric|min:0.1|max:1000',
            'alamat' => 'required|string',
            'jadwal_jemput' => 'required|date|after:now',
            'catatan' => 'nullable|string|max:500',
        ]);

        $pesanan = $this->workflow->create($request->user(), $data);

        return (new PesananResource($pesanan->load(Pesanan::RELASI)))
            ->response()
            ->setStatusCode(201);
    }

    /** GET /api/pesanan/{id} */
    public function show(Request $request, int $id): PesananResource
    {
        $pesanan = Pesanan::with(Pesanan::RELASI)->milik($request->user())->findOrFail($id);

        return new PesananResource($pesanan);
    }

    /** POST /api/pesanan/{id}/batal - hanya jika belum dijemput. */
    public function batal(Request $request, int $id): PesananResource
    {
        $pesanan = Pesanan::milik($request->user())->findOrFail($id);
        $this->workflow->cancel($pesanan, $request->user());

        return new PesananResource($pesanan->fresh(Pesanan::RELASI));
    }
}
