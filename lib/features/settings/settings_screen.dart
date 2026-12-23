// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/db/app_database.dart';
import '../../data/models/surah.dart';
import '../../data/repositories/quran_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../core/theme/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsRepository _settingsRepo = SettingsRepository();
  final QuranRepository _quranRepo = QuranRepository();

  bool _loading = true;
  List<int> _shortcutIds = <int>[];
  List<Surah> _allSurahs = const <Surah>[];
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final shortcuts = await _settingsRepo.getShortcutSurahs();
    final surahs = await _quranRepo.getAllSurahs();
    if (!mounted) return;
    setState(() {
      _shortcutIds = shortcuts;
      _allSurahs = surahs;
      _loading = false;
    });
  }

  Future<void> _pickShortcuts() async {
    final selected = Set<int>.from(_shortcutIds);
    final result = await showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.8,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pilih Surah Cepat',
                            style: AppTextStyles.title(context),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, selected.toList()..sort()),
                          child: const Text('Simpan'),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Pilih surah yang ingin ditampilkan di dashboard.',
                        style: AppTextStyles.body(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _allSurahs.length,
                      itemBuilder: (context, index) {
                        final s = _allSurahs[index];
                        final checked = selected.contains(s.number);
                        return CheckboxListTile(
                          value: checked,
                          title: Text('${s.number}. ${s.englishName}'),
                          subtitle: Text(s.englishNameTranslation),
                          secondary: Text(
                            s.name,
                            textDirection: TextDirection.rtl,
                            style: AppTextStyles.arabic(
                              context,
                            ).copyWith(fontSize: 20),
                          ),
                          onChanged: (v) {
                            setModalState(() {
                              if (v == true) {
                                selected.add(s.number);
                              } else {
                                selected.remove(s.number);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (result == null) return;
    await _settingsRepo.setShortcutSurahs(result);
    if (!mounted) return;
    setState(() => _shortcutIds = result);
  }

  Future<void> _resetData() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Data Lokal'),
        content: const Text(
          'Bookmark, target khatam, jadwal, dan pengaturan akan dihapus. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await AppDatabase.instance.resetUserData();
    if (!mounted) return;
    await _load();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Data lokal direset.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Tampilan', style: AppTextStyles.title(context)),
                const SizedBox(height: 8),
                Card(
                  child: SwitchListTile(
                    secondary: Icon(
                      _isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text('Mode gelap'),
                    subtitle: Text(
                      _isDarkMode
                          ? 'Aktif (mengabaikan tema sistem)'
                          : 'Nonaktif (tema terang)',
                    ),
                    value: _isDarkMode,
                    onChanged: (value) async {
                      setState(() => _isDarkMode = value);
                      final nextMode = value ? ThemeMode.dark : ThemeMode.light;
                      // ThemeController.instance.setMode(nextMode);
                      await ThemeController.instance.setMode(
                        nextMode,
                        // value ? ThemeMode.dark : ThemeMode.light,
                      );
                      // Opsional: simpan ke SettingsRepository agar bertahan setelah restart
                      // await _settingsRepo.setThemeMode(nextMode);
                    },
                  ),
                ),
                Text('Navigasi Cepat', style: AppTextStyles.title(context)),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.star_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text('Surah cepat dashboard'),
                    subtitle: Text(
                      _shortcutIds.isEmpty
                          ? 'Belum ada surah dipilih'
                          : '${_shortcutIds.length} surah dipilih',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _pickShortcuts,
                  ),
                ),
                const SizedBox(height: 20),
                Text('Target Khatam', style: AppTextStyles.title(context)),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.flag_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text('Kelola target khatam'),
                    subtitle: const Text('Lihat, aktifkan, atau hapus target.'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/targets',
                    ).then((_) => _load()),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Aplikasi', style: AppTextStyles.title(context)),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: const Text('Khatmilku'),
                        subtitle: const Text('Versi 1.0.0'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.delete_outline,
                          color: AppColors.error,
                        ),
                        title: const Text('Reset data lokal'),
                        subtitle: const Text(
                          'Hapus bookmark, target, jadwal, dan pengaturan.',
                        ),
                        onTap: _resetData,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
