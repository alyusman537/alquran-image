import 'package:flutter/material.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/quran_repository.dart';

class PageInfoSheet extends StatelessWidget {
  const PageInfoSheet({super.key, required this.info});

  final PageInfo info;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Info Halaman', style: AppTextStyles.title(context)),
          const SizedBox(height: 14),
          _row(context, 'Halaman', '${info.page} / 604'),
          _row(context, 'Surah', '${info.surahNumber}. ${info.surahEnglishName}'),
          _row(context, 'Nama Arab', info.surahName, arabic: true),
          _row(context, 'Juz', '${info.juz}'),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value, {bool arabic = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 96, child: Text(label, style: AppTextStyles.label(context))),
          Expanded(
            child: Text(
              value,
              style: arabic
                  ? AppTextStyles.arabic(context).copyWith(fontSize: 20)
                  : AppTextStyles.subtitle(context),
              textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
            ),
          ),
        ],
      ),
    );
  }
}
