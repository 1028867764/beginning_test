import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Token 在本地保存时使用的键名
  static const _tokenKey = 'access_token';

  // 模拟登录接口
  Future<String?> login(String password) async {
    // 模拟服务器验证密码
    if (password != '123') {
      return null;
    }

    // 当前时间 + 1 分钟
    final expiresAt = DateTime.now().toUtc().add(const Duration(minutes: 1));

    // 转换为 Unix 时间戳（秒）
    final exp = expiresAt.millisecondsSinceEpoch ~/ 1000;

    // JWT Header
    final header = {'alg': 'none', 'typ': 'JWT'};

    // JWT Payload
    final payload = {'exp': exp};

    // Base64URL 编码
    final encodedHeader = base64Url
        .encode(utf8.encode(jsonEncode(header)))
        .replaceAll('=', '');

    final encodedPayload = base64Url
        .encode(utf8.encode(jsonEncode(payload)))
        .replaceAll('=', '');

    // 模拟 JWT
    // 注意：这里没有真实签名，仅用于教学
    final token = '$encodedHeader.$encodedPayload.demo';

    // 保存 Token
    await saveToken(token);

    return token;
  }

  Future<void> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    } catch (_) {}
  }

  Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (_) {}
  }

  // 解析 Token，获取过期时间
  DateTime? getExpiration(String token) {
    try {
      final parts = token.split('.');

      if (parts.length != 3) {
        return null;
      }

      // 解码 Payload
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );

      final data = jsonDecode(payload) as Map<String, dynamic>;

      // 获取 exp
      final exp = data['exp'];

      if (exp is! num) {
        return null;
      }

      // 转换为 DateTime
      return DateTime.fromMillisecondsSinceEpoch(
        exp.toInt() * 1000,
        isUtc: true,
      );
    } catch (_) {
      return null;
    }
  }

  // 判断 Token 是否有效
  bool isTokenValid(String token) {
    final expiration = getExpiration(token);

    if (expiration == null) {
      return false;
    }

    return DateTime.now().toUtc().isBefore(expiration);
  }
}
