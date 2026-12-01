enum PaymentMethod {
  qris('QRIS'),
  tunai('Tunai');

  final String label;
  const PaymentMethod(this.label);

  /// Dari API: "qris" / "tunai" / null
  static PaymentMethod? fromApi(String? v) {
    if (v == 'qris') return PaymentMethod.qris;
    if (v == 'tunai') return PaymentMethod.tunai;
    return null;
  }
}
