import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'api/api_client.dart';
import 'api/laundry_api.dart';
import 'token_store.dart';

/// State aplikasi. Semua data berasal dari API Laravel.
/// Method aksi mengembalikan pesan error (String?) atau null jika berhasil.
class AppState extends ChangeNotifier {
  AppState(this._api, this._store) {
    _api.client.onUnauthorized = _handleUnauthorized;
  }

  final LaundryApi _api;
  final TokenStore _store;

  /// Dipanggil saat token ditolak server (diarahkan ke halaman login).
  VoidCallback? onSessionExpired;

  UserProfile? user;
  List<LaundryService> services = [];
  List<Order> orders = [];
  List<AppNotification> notifications = [];

  /// Tab aktif bottom nav: 0 Beranda, 1 Pesanan, 2 Notifikasi, 3 Profil
  int tab = 0;

  bool busy = false; // aksi sedang berjalan (overlay loading)
  bool loading = false; // memuat data
  String? error; // error terakhir saat memuat data

  final Map<int, Timer> _pendingDeletes = {};

  bool get isLoggedIn => user != null;
  List<Order> get activeOrders =>
      orders.where((o) => !o.isDone && !o.cancelled).toList();
  int get unreadCount => notifications.where((n) => !n.read).length;

  Order? get awaitingPayment {
    for (final o in orders) {
      if (o.needsPaymentChoice) return o;
    }
    return null;
  }

  Order? orderById(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  Order? orderByDbId(int id) {
    for (final o in orders) {
      if (o.dbId == id) return o;
    }
    return null;
  }

  void goTab(int i) {
    tab = i;
    notifyListeners();
    if (i == 1) loadOrders();
    if (i == 2) loadNotifications();
  }

  // ---------- Sesi ----------
  /// Dipanggil saat aplikasi dibuka: login otomatis jika token tersimpan.
  Future<bool> restoreSession() async {
    final token = await _store.read();
    if (token == null || token.isEmpty) return false;

    _api.client.token = token;
    try {
      user = await _api.me();
    } on ApiException {
      _api.client.token = null;
      return false;
    }
    await refresh();
    return true;
  }

  Future<String?> login(String identifier, String password) => _guard(() async {
        final res = await _api.login(identifier, password);
        await _startSession(res);
      });

  Future<String?> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String address,
  }) =>
      _guard(() async {
        final res = await _api.register(
          name: name,
          phone: phone,
          email: email,
          password: password,
          address: address,
        );
        await _startSession(res);
      });

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {}
    await _clearSession();
  }

  Future<void> _startSession(AuthResult res) async {
    _api.client.token = res.token;
    await _store.save(res.token);
    user = res.user;
    tab = 0;
    await refresh();
  }

  Future<void> _clearSession() async {
    _api.client.token = null;
    await _store.clear();
    for (final t in _pendingDeletes.values) {
      t.cancel();
    }
    _pendingDeletes.clear();
    user = null;
    orders = [];
    notifications = [];
    error = null;
    tab = 0;
    notifyListeners();
  }

  void _handleUnauthorized() {
    _clearSession().then((_) => onSessionExpired?.call());
  }

  // ---------- Memuat data ----------
  Future<void> refresh() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final r = await Future.wait<Object>([
        _api.services(),
        _api.orders(),
        _api.notifications(),
      ]);
      services = r[0] as List<LaundryService>;
      orders = r[1] as List<Order>;
      notifications = _withoutPending(r[2] as List<AppNotification>);
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadOrders() async {
    try {
      orders = await _api.orders();
      error = null;
    } on ApiException catch (e) {
      error = e.message;
    }
    notifyListeners();
  }

  Future<void> loadNotifications() async {
    try {
      notifications = _withoutPending(await _api.notifications());
    } on ApiException catch (e) {
      error = e.message;
    }
    notifyListeners();
  }

  List<AppNotification> _withoutPending(List<AppNotification> list) =>
      list.where((n) => !_pendingDeletes.containsKey(n.id)).toList();

  // ---------- Profil ----------
  Future<String?> updateProfile({
    required String name,
    required String phone,
    required String email,
    required String address,
    String? password,
    String? passwordConfirmation,
  }) =>
      _guard(() async {
        user = await _api.updateProfile(
          name: name,
          phone: phone,
          email: email,
          address: address,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );
      });

  // ---------- Pesanan ----------
  /// Mengembalikan (pesanan, null) jika berhasil atau (null, pesanError).
  Future<(Order?, String?)> createOrder({
    required LaundryService service,
    required bool express,
    required String pemisahan,
    required int koli,
    required double qty,
    required String address,
    required DateTime pickup,
    String note = '',
  }) {
    return _busyRun<(Order?, String?)>(() async {
      try {
        final o = await _api.createOrder(
          layananId: service.id,
          express: express,
          pemisahan: pemisahan,
          koli: koli,
          qty: qty,
          alamat: address,
          jadwal: pickup,
          catatan: note,
        );
        _replace(o);
        await loadNotifications();
        return (o, null);
      } on ApiException catch (e) {
        return (null, e.message);
      }
    });
  }

  /// Simulasi admin: maju ke tahap berikutnya.
  Future<String?> advance(Order o) => _orderAction(() => _api.advance(o.dbId));

  /// QRIS: lunas, langsung Dicuci.
  Future<String?> payQris(Order o) => _orderAction(() => _api.pay(o.dbId, 'qris'));

  /// Tunai: bayar ke kurir, langsung Dicuci, belum dibayar.
  Future<String?> chooseCash(Order o) => _orderAction(() => _api.pay(o.dbId, 'tunai'));

  /// Simulasi admin: uang tunai diterima.
  Future<String?> confirmCash(Order o) =>
      _orderAction(() => _api.confirmCash(o.dbId));

  /// Batalkan pesanan (hanya sebelum dijemput).
  Future<String?> cancelOrder(Order o) => _orderAction(() => _api.cancelOrder(o.dbId));

  Future<String?> _orderAction(Future<Order> Function() call) => _guard(() async {
        _replace(await call());
        await loadNotifications();
      });

  void _replace(Order o) {
    final i = orders.indexWhere((x) => x.dbId == o.dbId);
    if (i >= 0) {
      orders[i] = o;
    } else {
      orders.insert(0, o);
    }
  }

  // ---------- Notifikasi ----------
  void markRead(AppNotification n) {
    if (n.read) return;
    n.read = true;
    notifyListeners();
    unawaited(_api.markRead(n.id).catchError((_) {}));
  }

  /// Hapus dari layar dulu; ke server baru setelah 4 detik (bisa diurungkan).
  void deleteNotification(AppNotification n) {
    notifications.remove(n);
    notifyListeners();
    _pendingDeletes[n.id]?.cancel();
    _pendingDeletes[n.id] = Timer(const Duration(seconds: 4), () {
      _pendingDeletes.remove(n.id);
      unawaited(_api.deleteNotification(n.id).catchError((_) {}));
    });
  }

  void restoreNotification(AppNotification n, int index) {
    _pendingDeletes.remove(n.id)?.cancel();
    final i = index > notifications.length ? notifications.length : index;
    notifications.insert(i, n);
    notifyListeners();
  }

  Future<String?> clearNotifications() => _guard(() async {
        await _api.clearNotifications();
        notifications = [];
      });

  // ---------- helper ----------
  Future<T> _busyRun<T>(Future<T> Function() f) async {
    busy = true;
    notifyListeners();
    try {
      return await f();
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<String?> _guard(Future<void> Function() f) => _busyRun<String?>(() async {
        try {
          await f();
          return null;
        } on ApiException catch (e) {
          return e.message;
        }
      });
}
