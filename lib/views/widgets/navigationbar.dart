import 'package:flutter/material.dart';
import 'package:asocial/data/notifiers.dart';

class NavigationBarWidget extends StatelessWidget {
  const NavigationBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: selectedPageNotifier, 
      builder: (context, selectedPage, child) {
        return NavigationBar(
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.camera),
              label: 'Camera',
            ),
            NavigationDestination(
              icon: Icon(Icons.mic_none_rounded),
              label: 'Mic',
            ),
            NavigationDestination(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],

          onDestinationSelected: (int value) {
            selectedPageNotifier.value = value;
          },

          selectedIndex: selectedPage,
        );
      },
    );
  }
}