import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 监听认证状态
    final authAsync = ref.watch(authProvider);

    // 获取认证状态对象
    final authState = authAsync.value;

    // 获取 Token 剩余有效时间
    final remaining = authState?.remainingTime ?? Duration.zero;

    // 转换为分:秒
    final minutes = remaining.inMinutes;
    final seconds = remaining.inSeconds % 60;

    final countdown =
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('主页'),
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('退出登录'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 600),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            primary: true,
            padding: const EdgeInsets.all(16),
            itemCount: 30,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '欢迎回来！',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Access Token 剩余有效时间：'),
                      const SizedBox(height: 8),
                      SelectableText(
                        countdown,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        'Access Token：${authState?.token ?? ""}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const Divider(height: 32),
                    ],
                  ),
                );
              }

              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('$index')),
                  title: Text('列表项目 $index'),
                  subtitle: const Text('用于测试平滑滚动'),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
