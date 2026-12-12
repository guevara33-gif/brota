import 'package:flutter/material.dart';

/// Muestra una imagen de `assets/images/`. Si el archivo aún no existe,
/// dibuja un círculo con un ícono para que la app nunca se rompa.
class BrandImage extends StatelessWidget {
  const BrandImage({
    super.key,
    required this.asset,
    required this.size,
    this.fallbackIcon = Icons.spa_rounded,
  });

  final String asset;
  final double size;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Ilustración',
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(fallbackIcon, size: size * 0.48, color: colors.primary),
      ),
    );
  }
}
