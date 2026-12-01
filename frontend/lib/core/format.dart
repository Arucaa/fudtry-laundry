String rupiah(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp ${v < 0 ? '-' : ''}$b';
}

/// Format "Rp. 30.000" (dipakai di Perkiraan Harga)
String rupiahDot(int v) => rupiah(v).replaceFirst('Rp ', 'Rp. ');

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];

String _two(int n) => n.toString().padLeft(2, '0');

/// "08.30"
String timeText(int h, int m) => '${_two(h)}.${_two(m)}';

/// "18 Jun, 08.30"
String dateTimeShort(DateTime d) =>
    '${d.day} ${_bulan[d.month - 1]}, ${timeText(d.hour, d.minute)}';

/// "22 Nov 2026"
String dateText(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// "Hari ini, 10.20" / "Kemarin, 14.35" / "15 Jun, 17.00"
String relativeTime(DateTime t, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  final day = DateTime(t.year, t.month, t.day);
  final diff = today.difference(day).inDays;
  final hm = timeText(t.hour, t.minute);
  if (diff == 0) return 'Hari ini, $hm';
  if (diff == 1) return 'Kemarin, $hm';
  return dateTimeShort(t);
}

/// 4.5 -> "4,5", 3.0 -> "3"
String numText(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString().replaceAll('.', ',');

/// "08674563524" -> "0867 4563 524"
String phoneText(String p) {
  final d = p.replaceAll(RegExp(r'[\s-]'), '');
  final b = StringBuffer();
  for (var i = 0; i < d.length; i++) {
    if (i > 0 && i % 4 == 0) b.write(' ');
    b.write(d[i]);
  }
  return b.toString();
}

/// 48 -> "2 hari", 12 -> "12 jam"
String durasiText(int jam) => jam % 24 == 0 ? '${jam ~/ 24} hari' : '$jam jam';
