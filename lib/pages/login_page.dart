import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

import 'package:flutter_easyloading/flutter_easyloading.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _passwordController = TextEditingController();
  final FocusNode focusNode = FocusNode();

  String? _errorMessage;
  bool _isLoading = false;

  // 登录
  Future<void> _login() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await ref
          .read(authProvider.notifier)
          .login(_passwordController.text);

      if (!mounted) return;

      if (!success) {
        await EasyLoading.showError('密码错误，请重新输入');
        setState(() {
          _errorMessage = '密码错误，请重新输入';
        });
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          focusNode.requestFocus();
        }
        return;
      }
      await EasyLoading.showSuccess('登录成功');

      // 登录成功后不需要手动跳转
      // GoRouter 会自动检测认证状态并进入主页
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = '登录失败，请稍后重试';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
      await Future.delayed(Duration(milliseconds: 300));
      if (mounted) {
        focusNode.requestFocus(); // 如果跳转失败，延迟 0.3 秒获取焦点并弹出键盘
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (mounted) {
      focusNode.requestFocus(); // 获取焦点并弹出键盘
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    focusNode.dispose(); // 释放聚焦节点
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('用户登录')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ListView(
              primary: true,
              shrinkWrap: true,
              children: [
                const Icon(Icons.account_circle, size: 80),

                const SizedBox(height: 24),

                const Text(
                  '欢迎登录',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 32),

                // 密码输入框
                TextField(
                  focusNode: focusNode, // 绑定聚焦节点
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: '密码',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _login(),
                ),

                const SizedBox(height: 16),

                // 错误提示
                if (_errorMessage != null)
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),

                const SizedBox(height: 16),

                // 登录按钮
                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('登录'),
                ),

                const SizedBox(height: 16),

                const Text('示例密码：123', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
