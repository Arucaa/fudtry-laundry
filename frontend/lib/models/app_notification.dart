import 'order_status.dart';

class AppNotification {
  final int id;
  final String title;
  final String body;
  final DateTime time;
  final int? pesananId;
  final OrderStatus? status;
  final bool isCancel;
  bool read;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.pesananId,
    this.status,
    this.isCancel = false,
    this.read = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> j) {
    final cancel = j['batal'] == true;
    final sid = j['status_id'];
    final pid = j['pesanan_id'];
    return AppNotification(
      id: (j['id'] as num).toInt(),
      title: j['judul'] as String,
      body: j['isi'] as String,
      time: DateTime.parse((j['waktu'] as String).replaceFirst(' ', 'T')),
      pesananId: pid == null ? null : (pid as num).toInt(),
      status: (sid == null || cancel) ? null : OrderStatus.fromId((sid as num).toInt()),
      isCancel: cancel,
      read: j['dibaca'] == true,
    );
  }
}
