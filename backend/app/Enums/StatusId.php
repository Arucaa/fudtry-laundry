<?php

namespace App\Enums;

/**
 * ID status_pesanan (harus sama dengan data di laundrywashpoint_v2.sql).
 * 1-9 = tahap timeline di app, 10 = dibatalkan.
 */
enum StatusId: int
{
    case MenungguDijemput = 1;
    case Dijemput = 2;
    case Diterima = 3;
    case MenungguPembayaran = 4;
    case Dicuci = 5;
    case Dikeringkan = 6;
    case SiapDikirim = 7;
    case DalamPengiriman = 8;
    case Selesai = 9;
    case Dibatalkan = 10;
}
