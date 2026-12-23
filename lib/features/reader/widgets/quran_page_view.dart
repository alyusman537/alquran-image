import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/convert_image.dart';

class QuranPageView extends StatelessWidget {
  const QuranPageView({super.key, required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final image = ConvertImage(
      assetPath: AppConstants.quranPageAsset(page),
      width: MediaQuery.of(context).size.width,
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          height: 320,
          child: Center(child: Text('Gagal memuat halaman $page')),
        );
      },
    );

    if (isLandscape) {
      return InteractiveViewer(
        minScale: 1,
        maxScale: 3,
        child: SingleChildScrollView(child: image),
      );
    }

    return Center(child: image);
  }
}
