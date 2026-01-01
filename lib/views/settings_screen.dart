import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('அமைப்புகள்'), // Settings
      ),
      body: ListView(
        children: [
          Obx(() => ListTile(
            leading: Icon(
              themeController.isDarkMode.value ? Icons.dark_mode : Icons.light_mode
            ),
            title: const Text('Dark Mode'),
            trailing: Switch(
              value: themeController.isDarkMode.value,
              onChanged: (val) => themeController.toggleTheme(),
            ),
          )),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            trailing: Text('1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.code),
            title: Text('Developed with Flutter'),
          ),
        ],
      ),
    );
  }
}
