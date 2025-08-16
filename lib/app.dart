import 'package:asocial/views/pages/welcome.dart';
import 'package:flutter/material.dart';
import 'package:asocial/data/notifiers.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 监听 `isDarkNotifier` 变量
    return ValueListenableBuilder(
      valueListenable: isDarkNotifier, 
      builder: (context, bool isDark, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          // 根据 `isDarkNotifier` 决定 `ThemeData` 的主题
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: isDark ? Brightness.dark : Brightness.light
            ),
            useMaterial3: true,
          ),
          // 初始是 `WelcomePage`
          home: WelcomePage()
        );      
      },
    );
  }
}