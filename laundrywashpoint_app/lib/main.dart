import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'data/api/api_client.dart';
import 'data/api/laundry_api.dart';
import 'data/app_state.dart';
import 'data/token_store.dart';
import 'widgets/busy_overlay.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() {
  final api = LaundryApi(ApiClient(baseUrl: AppConst.baseUrl));
  final state = AppState(api, TokenStore());

  // Token kedaluwarsa / ditolak server -> kembali ke halaman login
  state.onSessionExpired = () => navigatorKey.currentState
      ?.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: const FudtryApp(),
    ),
  );
}

class FudtryApp extends StatelessWidget {
  const FudtryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fudtry Laundry',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      navigatorKey: navigatorKey,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          child ?? const SizedBox.shrink(),
          Consumer<AppState>(
            builder: (_, s, __) =>
                s.busy ? const BusyOverlay() : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
