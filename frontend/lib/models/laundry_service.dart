import 'package:flutter/material.dart';

class LaundryService {
  final int id;
  final String name;
  final String unit; // kg, pasang, pcs
  final int regulerPrice;
  final int expressPrice;
  final int regulerJam;
  final int expressJam;
  final IconData icon;

  const LaundryService({
    required this.id,
    required this.name,
    required this.unit,
    this.regulerPrice = 0,
    this.expressPrice = 0,
    this.regulerJam = 48,
    this.expressJam = 24,
    this.icon = Icons.water_drop_outlined,
  });

  /// Dari GET /api/layanan
  factory LaundryService.fromJson(Map<String, dynamic> j) => LaundryService(
        id: (j['id'] as num).toInt(),
        name: j['nama'] as String,
        unit: j['satuan'] as String,
        regulerPrice: (j['harga_reguler'] as num).toInt(),
        expressPrice: (j['harga_express'] as num).toInt(),
        regulerJam: (j['estimasi_reguler_jam'] as num).toInt(),
        expressJam: (j['estimasi_express_jam'] as num).toInt(),
      );

  /// Ringkas, dari objek "layanan" di dalam data pesanan.
  factory LaundryService.ref(Map<String, dynamic> j) => LaundryService(
        id: ((j['id'] ?? 0) as num).toInt(),
        name: (j['nama'] ?? '') as String,
        unit: (j['satuan'] ?? 'kg') as String,
      );
}
