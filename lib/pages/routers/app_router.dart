import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scroll_animator/scroll_animator.dart';

import '../../providers/auth_provider.dart';
import '../home_page.dart';
import '../login_page.dart';
import '../splash_page.dart';

// 路由 Provider
final routerProvider = Provider<GoRouter>((ref) {
  // 仅在加载态、错误态、登录态发生变化时才重建 GoRouter，避免每秒倒计时触发多余重建
  final authGuardState = ref.watch(
    authProvider.select(
      (asyncState) => (
        isLoading: asyncState.isLoading,
        hasError: asyncState.hasError,
        isAuthenticated: asyncState.value?.isAuthenticated ?? false,
      ),
    ),
  );

  return GoRouter(
    initialLocation: '/splash',

    // 路由守卫
    redirect: (context, state) {
      final location = state.matchedLocation;

      // 正在初始化，停留在启动页面
      if (authGuardState.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      // 初始化发生错误，要求重新登录
      if (authGuardState.hasError) {
        return location == '/login' ? null : '/login';
      }

      // 未登录，只能访问登录页面
      if (!authGuardState.isAuthenticated) {
        return location == '/login' ? null : '/login';
      }

      // 已登录，不允许停留在登录页或启动页
      if (location == '/login' || location == '/splash') {
        return '/home';
      }

      return null;
    },

    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) {
          return const AnimatedPrimaryScrollController(
            animationFactory: ChromiumEaseInOut(),
            child: SplashPage(),
          );
        },
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) {
          return const AnimatedPrimaryScrollController(
            animationFactory: ChromiumEaseInOut(),
            child: LoginPage(),
          );
        },
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) {
          return const AnimatedPrimaryScrollController(
            animationFactory: ChromiumEaseInOut(),
            child: HomePage(),
          );
        },
      ),
    ],
  );
});
