import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';

Future<int?> showJumpToPageDialog(
  BuildContext context, {
  required int currentPage,
  int minPage = 1,
  int maxPage = AppConstants.totalPages,
}) async {
  final controller = TextEditingController(text: currentPage.toString());
  String? error;

  return showDialog<int>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Lompat ke Halaman'),
            content: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Nomor halaman',
                hintText: '$minPage - $maxPage',
                errorText: error,
              ),
              onSubmitted: (_) {
                final value = int.tryParse(controller.text.trim());
                if (value == null || value < minPage || value > maxPage) {
                  setState(() => error = 'Masukkan angka $minPage-$maxPage');
                  return;
                }
                Navigator.pop(context, value);
              },
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () {
                  final value = int.tryParse(controller.text.trim());
                  if (value == null || value < minPage || value > maxPage) {
                    setState(() => error = 'Masukkan angka $minPage-$maxPage');
                    return;
                  }
                  Navigator.pop(context, value);
                },
                child: const Text('Buka'),
              ),
            ],
          );
        },
      );
    },
  );
}
