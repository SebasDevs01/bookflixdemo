import 'package:flutter/material.dart';

/// Imagen de red que fuerza https y muestra un ícono de respaldo si falla.
class SecureNetworkImage extends StatelessWidget {
  const SecureNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.image_not_supported_outlined,
    this.iconSize,
    this.iconColor = Colors.grey,
  });

  final String? url;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double? iconSize;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final w = width;
    final h = height;
    final secure = _toHttps(url);
    final fallback = Center(
      child: Icon(fallbackIcon, size: iconSize ?? ((w != null && h != null) ? (w < h ? w * 0.6 : h * 0.6) : 28), color: iconColor),
    );

    Widget content;
    if (secure.isEmpty) {
      content = fallback;
    } else {
      content = Image.network(
        secure,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    final clipped = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: content,
    );

    if (w != null || h != null) {
      return SizedBox(width: w, height: h, child: clipped);
    }
    return clipped;
  }

  String _toHttps(String? input) {
    if (input == null || input.isEmpty || input == 'N/A') return '';
    return input.replaceFirst('http://', 'https://');
  }
}
