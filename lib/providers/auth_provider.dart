import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';

// 认证状态
enum AuthStatus { authenticated, unauthenticated }

// 认证状态对象
class AuthState {
  final AuthStatus status;
  final String? token;
  final Duration remainingTime;

  const AuthState({
    required this.status,
    this.token,
    this.remainingTime = Duration.zero,
  });

  // 是否已登录
  bool get isAuthenticated => status == AuthStatus.authenticated;
}

// 认证状态 Provider
final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthState> {
  late AuthService _authService;

  // 倒计时定时器
  Timer? _countdownTimer;

  @override
  Future<AuthState> build() async {
    _authService = AuthService();

    // Provider 销毁时，取消定时器
    ref.onDispose(() {
      _countdownTimer?.cancel();
    });

    // 读取本地 Token
    final token = await _authService.getToken();

    // 没有 Token
    if (token == null) {
      return const AuthState(status: AuthStatus.unauthenticated);
    }

    // Token 已过期或格式错误
    final expiration = _authService.getExpiration(token);
    final isTokenValid = _authService.isTokenValid(token);

    if (expiration == null || !isTokenValid) {
      await _authService.deleteToken();

      return const AuthState(status: AuthStatus.unauthenticated);
    }

    // 计算剩余有效时间
    final remaining = expiration.difference(DateTime.now().toUtc());

    // 等 build() 返回初始状态后再启动倒计时，避免初始化阶段状态提前变更
    Future.microtask(() {
      _startCountdown(token);
    });

    return AuthState(
      status: AuthStatus.authenticated,
      token: token,
      remainingTime: remaining,
    );
  }

  // 登录
  Future<bool> login(String password) async {
    try {
      // 模拟登录
      await Future.delayed(const Duration(milliseconds: 1000));
      final token = await _authService.login(password);

      // 密码错误
      if (token == null) {
        return false;
      }

      // 获取 Token 过期时间
      final expiration = _authService.getExpiration(token);
      final isTokenValid = _authService.isTokenValid(token);

      if (expiration == null || !isTokenValid) {
        await _authService.deleteToken();
        return false;
      }

      // 计算剩余有效时间
      final remaining = expiration.difference(DateTime.now().toUtc());

      // 更新认证状态
      state = AsyncData(
        AuthState(
          status: AuthStatus.authenticated,
          token: token,
          remainingTime: remaining,
        ),
      );

      // 开始倒计时
      _startCountdown(token);

      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  // 退出登录
  Future<void> logout() async {
    // 取消倒计时
    _countdownTimer?.cancel();

    // 删除本地 Token
    await _authService.deleteToken();

    // 更新认证状态
    state = const AsyncData(AuthState(status: AuthStatus.unauthenticated));
  }

  // 开始倒计时
  void _startCountdown(String token) {
    _countdownTimer?.cancel();

    final expiration = _authService.getExpiration(token);

    if (expiration == null) {
      logout();
      return;
    }

    void updateRemainingTime() {
      final remaining = expiration.difference(DateTime.now().toUtc());

      // Token 已过期
      if (remaining <= Duration.zero) {
        _countdownTimer?.cancel();
        logout();
        return;
      }

      // 更新 Riverpod 状态
      state = AsyncData(
        AuthState(
          status: AuthStatus.authenticated,
          token: token,
          remainingTime: remaining,
        ),
      );
    }

    // 立即更新一次
    updateRemainingTime();

    // 每秒更新一次
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => updateRemainingTime(),
    );
  }
}
