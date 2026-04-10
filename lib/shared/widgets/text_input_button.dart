import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class TextInputButton extends StatelessWidget {
  final VoidCallback onTap;

  const TextInputButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            'T',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.onSurfaceDark
                  : AppColors.onSurfaceLight,
            ),
          ),
        ),
      ),
    );
  }
}
