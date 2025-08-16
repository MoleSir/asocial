

import 'package:asocial/data/notifiers.dart';
import 'package:asocial/modules/daatbase.dart';
import 'package:asocial/modules/face.dart';
import 'package:asocial/modules/voice.dart';
import 'package:asocial/views/widget_tree.dart';
import 'package:flutter/material.dart';

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  @override
  void initState() {
    super.initState();
    // 创建 `LoadingPage` 执行 `_initializeAll`，由于这是一个异步任务，所以并不保证执行完成
    // 窗口会先现实，然后 `_initializeAll` 任务会后台执行
    _initializeAll();
  }

  Future<void> _initializeAll() async {
    try {
      // 1. 初始化数据库
      await SocialDatabase().init();
      print("init SocialDatabase");

      // 2. 初始化 FaceRecognizer
      await FaceRecognizer().init();
      print("init FaceRecognizer");

      // 3. 初始化 VoiceRecognizer
      await VoiceRecognizer().init();
      print("init VoiceRecognizer");

      // 4. 初始化 PeoplesNotifier
      await peoplesNotifier.init();
      print("init peoplesNotifier");

      // 5. 全部初始化完成后跳转到主界面
      /// mounted 是 State 类的只读属性，表示当前 State 是否仍然挂载在 widget tree 上。
      /// 在 initState 之后 mounted = true；在 dispose() 执行后 mounted = false。
      /// 
      /// 因为 `_initializeAll` 是异步的，在执行过程中当前页面可能已经被销毁。
      /// 如果在页面销毁后继续调用 `Navigator.of(context)`，会因为 context 已经无效而抛错。
      /// 
      /// 所以在跳转前加上 `if (mounted)`，确保当前 State 还存在于 widget tree，
      /// 这样才能安全地使用 context 进行导航操作。
      if (mounted) {
        /*
          Navigator.of(context) 其实是从 context 向上查找最近的 NavigatorState。
          如果当前页面已经被销毁，即使你手里还拿着 context，它也不再合法使用。
          所以 mounted 检查是为了确保 context 仍然有效。
        */
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const WdigetTree()),
        );
      }
    } catch (e) {
      debugPrint("初始化失败: $e");
      // 可以弹出错误提示
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
