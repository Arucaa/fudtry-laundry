import '../../models/models.dart';
import 'api_client.dart';

class AuthResult {
  final String token;
  final UserProfile user;
  AuthResult(this.token, this.user);
}

/// Semua endpoint API Laravel dalam satu tempat.
class LaundryApi {
  LaundryApi(this.client);
  final ApiClient client;

  // ---------- Auth & profil ----------
  Future<AuthResult> login(String identifier, String password) async {
    final j = await client.post('/login', {
      'identifier': identifier,
      'password': password,
    }) as Map<String, dynamic>;
    return _auth(j);
  }

  Future<AuthResult> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String address,
  }) async {
    final j = await client.post('/register', {
      'nama': name,
      'no_hp': phone,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'alamat': address,
    }) as Map<String, dynamic>;
    return _auth(j);
  }

  Future<void> logout() async {
    await client.post('/logout');
  }

  Future<UserProfile> me() async {
    final j = await client.get('/me');
    return UserProfile.fromJson(_data(j));
  }

  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    required String email,
    required String address,
    String? password,
    String? passwordConfirmation,
  }) async {
    final j = await client.put('/me', {
      'nama': name,
      'no_hp': phone,
      'email': email,
      'alamat': address,
      if (password != null && password.isNotEmpty) ...{
        'password': password,
        'password_confirmation': passwordConfirmation ?? '',
      },
    });
    return UserProfile.fromJson(_data(j));
  }

  // ---------- Layanan ----------
  Future<List<LaundryService>> services() async {
    final j = await client.get('/layanan');
    return _list(j, LaundryService.fromJson);
  }

  // ---------- Pesanan ----------
  Future<List<Order>> orders() async {
    final j = await client.get('/pesanan');
    return _list(j, Order.fromJson);
  }

  Future<Order> createOrder({
    required int layananId,
    required bool express,
    required String pemisahan, // digabung | pisahkan_warna
    required int koli,
    required double qty,
    required String alamat,
    required DateTime jadwal,
    String? catatan,
  }) async {
    final j = await client.post('/pesanan', {
      'layanan_id': layananId,
      'kecepatan': express ? 'express' : 'reguler',
      'pemisahan': pemisahan,
      'jumlah_kantong': koli,
      'jumlah_estimasi': qty,
      'alamat': alamat,
      'jadwal_jemput': _fmt(jadwal),
      if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
    });
    return Order.fromJson(_data(j));
  }

  Future<Order> cancelOrder(int id) async =>
      Order.fromJson(_data(await client.post('/pesanan/$id/batal')));

  Future<Order> pay(int id, String metode) async =>
      Order.fromJson(_data(await client.post('/pesanan/$id/bayar', {'metode': metode})));

  // Simulasi admin (demo)
  Future<Order> advance(int id) async =>
      Order.fromJson(_data(await client.post('/demo/pesanan/$id/lanjut')));

  Future<Order> confirmCash(int id) async =>
      Order.fromJson(_data(await client.post('/demo/pesanan/$id/konfirmasi-tunai')));

  // ---------- Notifikasi ----------
  Future<List<AppNotification>> notifications() async {
    final j = await client.get('/notifikasi');
    return _list(j, AppNotification.fromJson);
  }

  Future<void> markRead(int id) async {
    await client.post('/notifikasi/$id/dibaca');
  }

  Future<void> deleteNotification(int id) async {
    await client.delete('/notifikasi/$id');
  }

  Future<void> clearNotifications() async {
    await client.delete('/notifikasi');
  }

  // ---------- helper ----------
  AuthResult _auth(Map<String, dynamic> j) => AuthResult(
        j['token'] as String,
        UserProfile.fromJson(j['user'] as Map<String, dynamic>),
      );

  Map<String, dynamic> _data(dynamic j) =>
      (j as Map<String, dynamic>)['data'] as Map<String, dynamic>;

  List<T> _list<T>(dynamic j, T Function(Map<String, dynamic>) f) =>
      ((j as Map<String, dynamic>)['data'] as List)
          .map((e) => f(e as Map<String, dynamic>))
          .toList();

  String _fmt(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
  }
}
