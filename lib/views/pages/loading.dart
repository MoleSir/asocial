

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
      if (mounted) {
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
