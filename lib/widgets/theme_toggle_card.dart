import 'package:eventx/services/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ThemeToggleCard extends StatelessWidget {
  const ThemeToggleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SwitchListTile(
        title: const Text("Dark Mode"),
        secondary: const Icon(Icons.dark_mode),
        value: themeProvider.isDarkMode,
        onChanged: (val) => themeProvider.toggleTheme(),
      ),
    );
  }
}
