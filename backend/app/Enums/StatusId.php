<?php

namespace App\Enums;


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
