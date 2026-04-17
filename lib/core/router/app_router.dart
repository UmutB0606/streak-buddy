import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/partner/screens/partner_screen.dart';
import '../../features/home/screens/home_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _RouterNotifier(ref),
    redirect: (context, state) {
      final userAsync = ref.read(currentUserProvider);

      return userAsync.when(
        loading: () => null,
        error: (_, __) => '/login',
        data: (user) {
          final loggedIn = user != null;
          final onLogin = state.matchedLocation == '/login';

          if (!loggedIn) return onLogin ? null : '/login';
          if (onLogin || state.matchedLocation == '/') {
            return user.hasPartner ? '/home' : '/partner';
          }
          if (!user.hasPartner && state.matchedLocation != '/partner') {
            return '/partner';
          }
          if (user.hasPartner && state.matchedLocation == '/partner') {
            return '/home';
          }
          return null;
        },
      );
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/partner', builder: (context, state) => const PartnerScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    ],
  );
});

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(Ref ref) {
    ref.listen(currentUserProvider, (_, __) {
      notifyListeners();
    });
  }
}