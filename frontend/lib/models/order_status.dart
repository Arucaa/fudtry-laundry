enum OrderStatus {
  menungguDijemput('Menunggu Dijemput', 'Pesanan diterima, menunggu kurir menjemput'),
  dijemput('Dijemput', 'Kurir sudah menjemput pakaian kamu'),
  diterima('Diterima di Laundry', 'Pakaian sudah sampai di laundry dan sedang ditimbang'),
  menungguPembayaran('Menunggu Pembayaran', 'Silakan pilih metode pembayaran'),
  dicuci('Dicuci', 'Pakaian sedang dicuci'),
  dikeringkan('Dikeringkan', 'Pakaian sedang dikeringkan'),
  siapDikirim('Siap Dikirim', 'Pakaian siap dikirim'),
  dalamPengiriman('Dalam Pengiriman', 'Pakaian dalam perjalanan pengiriman'),
  selesai('Selesai', 'Pesanan selesai, terima kasih');

  final String label;
  final String description;
  const OrderStatus(this.label, this.description);

  OrderStatus? get next =>
      index + 1 < OrderStatus.values.length ? OrderStatus.values[index + 1] : null;

  /// id_status dari API (1-9) -> enum. (10 = Dibatalkan ditangani terpisah)
  static OrderStatus fromId(int id) {
    final i = id < 1 ? 0 : (id > 9 ? 8 : id - 1);
    return OrderStatus.values[i];
  }
}
