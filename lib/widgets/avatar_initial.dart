import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Lingkaran berisi 1–2 huruf inisial nama dengan latar aksen lembut.
class AvatarInitial extends StatelessWidget {
  const AvatarInitial({
    super.key,
    required this.name,
    this.size = 42,
    this.backgroundColor = AppColors.accentSoft,
    this.foregroundColor = AppColors.accent,
  });

  final String name;
  final double size;
  final Color backgroundColor;
  final Color foregroundColor;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: TextStyle(
          fontFamily: AppTheme.bodyFont,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: foregroundColor,
        ),
      ),
    );
  }
}
