import '../core/format.dart';
import 'laundry_service.dart';
import 'order_status.dart';
import 'payment_method.dart';

/// Pesanan dari API (immutable). Dibuat ulang setiap kali server membalas.
class Order {
  final int dbId; // id_pesanan (dipakai untuk panggilan API)
  final String id; // no_pesanan, contoh ORD-261124-001 (tampil di layar)
  final LaundryService service;
  final int koli;
  final double qty; // estimasi dari pelanggan
  final bool express;
  final String? separation;
  final String address;
  final String schedule;
  final String note;
  final OrderStatus status;
  final PaymentMethod? method;
  final bool paid;
  final double? finalQty; // hasil timbang (null sebelum ditimbang)
  final bool cancelled;
  final DateTime? cancelledAt;
  final int subtotal;
  final int total;
  final Map<OrderStatus, DateTime> history;

  const Order({
    required this.dbId,
    required this.id,
    required this.service,
    required this.koli,
    required this.qty,
    required this.express,
    required this.address,
    required this.schedule,
    required this.status,
    required this.subtotal,
    required this.total,
    this.separation,
    this.note = '',
    this.method,
    this.paid = false,
    this.finalQty,
    this.cancelled = false,
    this.cancelledAt,
    this.history = const {},
  });

  factory Order.fromJson(Map<String, dynamic> j) {
    final cancelled = j['dibatalkan'] == true;
    final statusId = ((j['status'] as Map)['id'] as num).toInt();

    final history = <OrderStatus, DateTime>{};
    for (final r in (j['riwayat'] as List? ?? const [])) {
      final m = r as Map<String, dynamic>;
      final sid = (m['status_id'] as num).toInt();
      if (sid >= 1 && sid <= 9) {
        history[OrderStatus.fromId(sid)] = _dt(m['waktu'] as String);
      }
    }

    final jadwal = j['jadwal_jemput'] as String?;
    final finalQty = j['jumlah_final'];
    final batalPada = j['dibatalkan_pada'] as String?;

    return Order(
      dbId: (j['id'] as num).toInt(),
      id: j['no_pesanan'] as String,
      service: LaundryService.ref(j['layanan'] as Map<String, dynamic>),
      koli: (j['jumlah_kantong'] as num).toInt(),
      qty: (j['jumlah_estimasi'] as num).toDouble(),
      express: j['kecepatan'] == 'express',
      separation: j['pemisahan'] == 'pisahkan_warna' ? 'Pisahkan Warna' : 'Digabung Semua',
      address: (j['alamat'] ?? '') as String,
      schedule: jadwal == null ? '-' : dateTimeShort(_dt(jadwal)),
      note: (j['catatan'] ?? '') as String,
      status: cancelled ? OrderStatus.menungguDijemput : OrderStatus.fromId(statusId),
      method: PaymentMethod.fromApi(j['metode'] as String?),
      paid: j['lunas'] == true,
      finalQty: finalQty == null ? null : (finalQty as num).toDouble(),
      cancelled: cancelled,
      cancelledAt: batalPada == null ? null : _dt(batalPada),
      subtotal: (j['subtotal'] as num).toInt(),
      total: (j['total'] as num).toInt(),
      history: history,
    );
  }

  static DateTime _dt(String s) => DateTime.parse(s.replaceFirst(' ', 'T'));

  bool get isDone => !cancelled && status == OrderStatus.selesai;
  bool get hasDetail => separation != null;

  /// Boleh dibatalkan hanya selama belum dijemput.
  bool get canCancel => !cancelled && status == OrderStatus.menungguDijemput;

  /// Berat sudah pasti setelah tahap "Menunggu Pembayaran".
  bool get weightFinal =>
      finalQty != null && status.index >= OrderStatus.menungguPembayaran.index;

  /// Rincian tagihan muncul sejak "Diterima di Laundry".
  bool get billVisible =>
      !cancelled && status.index >= OrderStatus.diterima.index;

  bool get needsPaymentChoice =>
      !cancelled && status == OrderStatus.menungguPembayaran && method == null;

  bool get isCashDue => method == PaymentMethod.tunai && !paid;

  double get billedQty => finalQty ?? qty;

  String get speedText => express ? 'Express' : 'Reguler';
  String get summaryQtyText =>
      '${numText(weightFinal ? finalQty! : qty)} ${service.unit}';
  String get billLine => '${numText(billedQty)} ${service.unit} · $speedText';
}
