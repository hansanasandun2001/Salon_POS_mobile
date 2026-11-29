import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_text_styles.dart';

/// Round avatar with the person's initials (e.g. "Hansana Perera" -> "HP").
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.name, this.radius = 18});

  final String name;
  final double radius;

  /// First letters of the first two words; "?" when there is no name.
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'[\s@._-]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = String.fromCharCode(parts.first.runes.first);
    if (parts.length == 1) return first.toUpperCase();
    final second = String.fromCharCode(parts[1].runes.first);
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.petal,
      child: Text(
        initials(name),
        style: AppTextStyles.label.copyWith(
          color: AppColors.rose,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
