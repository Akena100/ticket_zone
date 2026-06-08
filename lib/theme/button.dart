import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';

class ToggleThemeButton extends StatelessWidget {
  const ToggleThemeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isDarkMode = themeProvider.themeMode == ThemeMode.dark;

    return Switch(
      value: isDarkMode,
      onChanged: (value) {
        themeProvider.toggleTheme(value);
      },
      activeTrackColor: Colors.blueGrey.shade700, // Dark mode track color
      inactiveTrackColor:
          Colors.orangeAccent.shade100, // Light mode track color
      activeThumbColor: Colors.blueGrey, // Thumb color for dark mode
      inactiveThumbColor: Colors.orangeAccent, // Thumb color for light mode
      thumbIcon: WidgetStateProperty.resolveWith<Icon?>(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return const Icon(Icons.nightlight_round,
                color: Colors.white); // 🌙 Moon icon when active
          }
          return const Icon(Icons.wb_sunny,
              color: Colors.white); // ☀️ Sun icon when inactive
        },
      ),
    );
  }
}
