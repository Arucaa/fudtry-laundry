<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotifikasiResource;
use App\Models\Notifikasi;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;

class NotifikasiController extends Controller
{
    /** GET /api/notifikasi */
    public function index(Request $request): AnonymousResourceCollection
    {
        $list = Notifikasi::where('id_user', $request->user()->id_user)
            ->orderByDesc('created_at')
            ->orderByDesc('id_notifikasi')
            ->get();

        return NotifikasiResource::collection($list);
    }

    /** POST /api/notifikasi/{id}/dibaca */
    public function dibaca(Request $request, int $id): NotifikasiResource
    {
        $notif = Notifikasi::where('id_user', $request->user()->id_user)->findOrFail($id);
        $notif->update(['dibaca' => true]);

        return new NotifikasiResource($notif);
    }

    /** DELETE /api/notifikasi/{id} */
    public function destroy(Request $request, int $id): Response
    {
        Notifikasi::where('id_user', $request->user()->id_user)->findOrFail($id)->delete();

        return response()->noContent();
    }

    /** DELETE /api/notifikasi - hapus semua notifikasi milik user. */
    public function destroyAll(Request $request): Response
    {
        Notifikasi::where('id_user', $request->user()->id_user)->delete();

        return response()->noContent();
    }
}
