import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scroll_animator/scroll_animator.dart';

import 'pages/routers/app_router.dart';

import 'package:flutter_easyloading/flutter_easyloading.dart';

void main() {
  EasyLoading.instance
    // 样式
    ..loadingStyle = EasyLoadingStyle.dark
    // 加载动画
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    // 遮罩类型
    ..maskType = EasyLoadingMaskType.none
    // Toast 默认位置
    ..toastPosition = EasyLoadingToastPosition.center
    // 默认显示时间
    ..displayDuration = const Duration(seconds: 2)
    // 动画时间
    ..animationDuration = const Duration(milliseconds: 200)
    // 字体大小
    ..fontSize = 14
    // 圆角
    ..radius = 5
    // 加载动画大小
    ..indicatorSize = 40;

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      builder: EasyLoading.init(),
      title: 'Flutter Auth Demo',

      debugShowCheckedModeBanner: false,

      // GoRouter
      routerConfig: router,

      // 平滑滚动的键盘操作
      actions: {
        ...WidgetsApp.defaultActions,
        ScrollIntent: AnimatedScrollAction(),
      },

      theme: ThemeData(colorSchemeSeed: Colors.white, useMaterial3: true),
    );
  }
}
