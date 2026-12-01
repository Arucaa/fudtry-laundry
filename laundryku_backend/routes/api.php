<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DemoController;
use App\Http\Controllers\Api\LayananController;
use App\Http\Controllers\Api\NotifikasiController;
use App\Http\Controllers\Api\PembayaranController;
use App\Http\Controllers\Api\PesananController;
use App\Http\Controllers\Api\ProfileController;
use Illuminate\Support\Facades\Route;

// Publik
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/layanan', [LayananController::class, 'index']);

// Perlu token (Authorization: Bearer <token>)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/me', [ProfileController::class, 'show']);
    Route::put('/me', [ProfileController::class, 'update']);

    Route::get('/pesanan', [PesananController::class, 'index']);
    Route::post('/pesanan', [PesananController::class, 'store']);
    Route::get('/pesanan/{id}', [PesananController::class, 'show']);
    Route::post('/pesanan/{id}/batal', [PesananController::class, 'batal']);
    Route::post('/pesanan/{id}/bayar', [PembayaranController::class, 'store']);

    Route::get('/notifikasi', [NotifikasiController::class, 'index']);
    Route::post('/notifikasi/{id}/dibaca', [NotifikasiController::class, 'dibaca']);
    Route::delete('/notifikasi/{id}', [NotifikasiController::class, 'destroy']);
    Route::delete('/notifikasi', [NotifikasiController::class, 'destroyAll']);

    // Simulasi admin (demo)
    Route::post('/demo/pesanan/{id}/lanjut', [DemoController::class, 'lanjut']);
    Route::post('/demo/pesanan/{id}/konfirmasi-tunai', [DemoController::class, 'konfirmasiTunai']);
});
