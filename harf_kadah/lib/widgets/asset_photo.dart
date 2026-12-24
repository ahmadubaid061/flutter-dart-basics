import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows an image from assets.
/// If the file is missing, a placeholder icon is shown instead of an error.
class AssetPhoto extends StatelessWidget {
  final String path;
  final IconData fallbackIcon;
  final BoxFit fit;

  const AssetPhoto({
    super.key,
    required this.path,
    this.fallbackIcon = Icons.menu_book,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppColors.sage,
        alignment: Alignment.center,
        child: Icon(fallbackIcon, color: Colors.white, size: 32),
      ),
    );
  }
}
