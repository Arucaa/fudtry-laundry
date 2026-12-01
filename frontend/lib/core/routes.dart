import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/order/create_order_screen.dart';
import '../screens/payment/payment_screen.dart';
import '../screens/payment/qris_screen.dart';
import '../screens/price/price_list_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/help_screen.dart';
import '../screens/shell/main_shell.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/status/order_status_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const shell = '/shell';
  static const priceList = '/harga';
  static const createOrder = '/pesan';
  static const orderStatus = '/status'; // arguments: String orderId
  static const payment = '/bayar'; // arguments: String orderId
  static const qris = '/qris'; // arguments: String orderId
  static const editProfile = '/profil/edit';
  static const help = '/bantuan';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final id = settings.arguments is String ? settings.arguments as String : '';
    Widget page;
    switch (settings.name) {
      case splash:
        page = const SplashScreen();
        break;
      case register:
        page = const RegisterScreen();
        break;
      case shell:
        page = const MainShell();
        break;
      case priceList:
        page = const PriceListScreen();
        break;
      case createOrder:
        page = const CreateOrderScreen();
        break;
      case orderStatus:
        page = OrderStatusScreen(orderId: id);
        break;
      case payment:
        page = PaymentScreen(orderId: id);
        break;
      case qris:
        page = QrisScreen(orderId: id);
        break;
      case editProfile:
        page = const EditProfileScreen();
        break;
      case help:
        page = const HelpScreen();
        break;
      case login:
      default:
        page = const LoginScreen();
    }
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
