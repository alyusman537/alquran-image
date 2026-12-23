import 'package:flutter/material.dart';

class ConvertImage extends StatelessWidget {
  const ConvertImage({
    super.key,
    required this.assetPath,
    this.width,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.errorBuilder,
  });

  final String assetPath;
  final double? width;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final ImageErrorWidgetBuilder? errorBuilder;

  static const List<double> _invertMatrix = <double>[
    -1,  0,  0, 0, 255,
     0, -1,  0, 0, 255,
     0,  0, -1, 0, 255,
     0,  0,  0, 1,   0,
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final image = Image.asset(
      assetPath,
      width: width,
      fit: fit,
      alignment: alignment,
      errorBuilder: errorBuilder,
    );

    if (!isDark) {
      return image;
    }

    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(_invertMatrix),
      child: image,
    );
  }
}