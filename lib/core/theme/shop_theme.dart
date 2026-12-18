import 'package:flutter/material.dart';

ThemeData buildShopOrbitTheme() {
  const Color bg = Color(0xFF0B1020);
  const Color surface = Color(0xFF131B31);
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF6366F1),
    brightness: Brightness.dark,
    surface: surface,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
  );
}

class OrbitCard extends StatelessWidget {
  const OrbitCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFF131B31),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF233055)),
      ),
      child: child,
    );
  }
}
