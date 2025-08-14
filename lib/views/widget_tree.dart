import 'package:flutter/material.dart';
import 'package:asocial/data/notifiers.dart';
import 'package:asocial/views/pages/camera.dart';
import 'package:asocial/views/pages/mic.dart';
import 'package:asocial/views/pages/profile.dart';
import 'package:asocial/views/pages/settings.dart';
import 'package:asocial/views/widgets/navigationbar.dart';

List<Widget> pages = [
  CameraPage(),
  MicPage(),
  ProfilePage(),
];

class WdigetTree extends StatelessWidget {
  const WdigetTree({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Stateful Example"),
          backgroundColor: Colors.teal,
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: () {
                isDarkNotifier.value = !isDarkNotifier.value;
              }, 
              icon: ValueListenableBuilder(
                valueListenable: isDarkNotifier, 
                builder: (context, bool value, child) => Icon(value ? Icons.light_mode : Icons.dark_mode),
              ),
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) {
                    return SettingsPage();
                  })
                );
              }, 
              icon: Icon(Icons.settings)
            ),
          ],
        ),

        body: ValueListenableBuilder(
          valueListenable: selectedPageNotifier, 
          builder:(context, value, child) {
            return pages.elementAt(value);
          },
        ),

        bottomNavigationBar: NavigationBarWidget(),
      );
  }
}
