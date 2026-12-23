import 'package:flutter/material.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/khatam_target.dart';
import '../../data/models/surah.dart';
import '../../data/repositories/khatam_repository.dart';
import '../../data/repositories/quran_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/khatam_progress_service.dart';
import '../reader/reader_args.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.khatamRepository,
    this.quranRepository,
    this.settingsRepository,
  });

  final KhatamRepository? khatamRepository;
  final QuranRepository? quranRepository;
  final SettingsRepository? settingsRepository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final KhatamRepository _khatamRepository;
  late final QuranRepository _quranRepository;
  late final SettingsRepository _settingsRepository;
  late final KhatamProgressService _progressService;
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _khatamRepository = widget.khatamRepository ?? KhatamRepository();
    _quranRepository = widget.quranRepository ?? QuranRepository();
    _settingsRepository = widget.settingsRepository ?? SettingsRepository();
    _progressService = KhatamProgressService(repository: _khatamRepository);
    _future = _load();
  }

  Future<_DashboardData> _load() async {
    final target = await _khatamRepository.getActiveTarget();
    final progress = target == null
        ? null
        : await _progressService.getProgress(target);
    final shortcutIds = await _settingsRepository.getShortcutSurahs();
    final shortcuts = <_ShortcutSurah>[];
    for (final id in shortcutIds) {
      final surah = await _quranRepository.getSurahByNumber(id);
      if (surah == null) continue;
      final startPage = await _quranRepository.getSurahStartPage(id);
      if (startPage == null) continue;
      shortcuts.add(_ShortcutSurah(surah: surah, startPage: startPage, juzPage: surah.juz));
    }
    return _DashboardData(
      target: target,
      progress: progress,
      shortcuts: shortcuts,
    );
  }

  Future<void> _reload() async {
    setState(() => _future = _load());
    await _future;
  }

  Future<void> _openCreateTarget() async {
    await Navigator.pushNamed(context, AppRoutes.targetCreate);
    await _reload();
  }

  Future<void> _continueReading(KhatamTarget? target) async {
    if (target == null) {
      await Navigator.pushNamed(
        context,
        AppRoutes.reader,
        arguments: const ReaderArgs(initialPage: 1),
      );
      await _reload();
      return;
    }
    final resume = await _progressService.resolveResumeTarget(target);
    if (!mounted) return;
    if (resume == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jadwal target tidak ditemukan.')),
      );
      return;
    }
    await Navigator.pushNamed(
      context,
      AppRoutes.reader,
      arguments: ReaderArgs(
        mode: ReaderMode.schedule,
        initialPage: resume.page,
        rangeStart: resume.schedule.startPage,
        rangeEnd: resume.schedule.endPage,
        targetId: target.id,
        scheduleId: resume.schedule.id,
        dayIndex: resume.schedule.dayIndex,
        sessionIndex: resume.schedule.sessionIndex,
      ),
    );
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Khatmilku'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: () async {
              await Navigator.pushNamed(context, AppRoutes.settings);
              await _reload();
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: FutureBuilder<_DashboardData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat dashboard: ${snapshot.error}'),
            );
          }
          final data = snapshot.data;
          final target = data?.target;
          final progress = data?.progress;
          final shortcuts = data?.shortcuts ?? const <_ShortcutSurah>[];
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _greetingCard(),
                const SizedBox(height: 16),
                _quickActions(target),
                const SizedBox(height: 16),
                _progressCard(target, progress),
                const SizedBox(height: 20),
                _sectionHeader(
                  'Navigasi Cepat Surah',
                  action: 'Atur',
                  onTap: () async {
                    await Navigator.pushNamed(context, AppRoutes.settings);
                    await _reload();
                  },
                ),
                const SizedBox(height: 10),
                _shortcuts(shortcuts),
                const SizedBox(height: 20),
                _sectionHeader(
                  'Lainnya',
                  action: 'Daftar Target',
                  onTap: () async {
                    await Navigator.pushNamed(context, AppRoutes.targets);
                    await _reload();
                  },
                ),
                const SizedBox(height: 10),
                _smallAction(
                  icon: Icons.flag_outlined,
                  label: 'Kelola Target Khatam',
                  onTap: () async {
                    await Navigator.pushNamed(context, AppRoutes.targets);
                    await _reload();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _greetingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.deepNavy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.steelBlue),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Assalamu'alaikum,",
            style: TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            "Semangat Khatam!",
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
            style: TextStyle(
              fontFamily: AppTextStyles.arabicFontFamily,
              color: AppColors.beige,
              fontSize: 26,
              height: 1.8,
            ),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _progressCard(KhatamTarget? target, KhatamProgress? progress) {
    final hasTarget = target != null && progress != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Progres Khataman',
                    style: AppTextStyles.title(context),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    hasTarget ? 'Target aktif' : 'Belum ada target',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              hasTarget
                  ? 'Hari ${progress.currentDayIndex + 1} dari ${progress.totalDays} • ${target.sessionsPerDay} sesi/hari'
                  : 'Buat target khatam untuk mulai melacak progres bacaanmu.',
              style: AppTextStyles.body(context),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: hasTarget ? (progress.percent / 100).clamp(0.0, 1.0) : 0,
                minHeight: 10,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  hasTarget
                      ? '${progress.completedPages} / ${progress.totalPages} halaman'
                      : '0 / 604 halaman',
                  style: AppTextStyles.label(context),
                ),
                Text(
                  hasTarget ? '${progress.percent.toStringAsFixed(1)}%' : '0%',
                  style: AppTextStyles.label(context),
                ),
              ],
            ),
            if (hasTarget) ...[
              const SizedBox(height: 10),
              Text(
                'Sesi hari ini: ${progress.todayCompletedSessions}/${progress.todayTotalSessions} selesai',
                style: AppTextStyles.body(
                  context,
                ).copyWith(color: Theme.of(context).colorScheme.onSurface),
              ),
            ],
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _openCreateTarget,
                    icon: const Icon(Icons.flag_outlined),
                    label: const Text('Buat Jadwal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _continueReading(target),
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Lanjut Baca'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActions(KhatamTarget? target) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _smallAction(
                icon: Icons.book_sharp,
                label: 'Baca Al-Qur\'an',
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.targetDetail,// .search,
                ).then((_) => _reload()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _smallAction(
                icon: Icons.bookmark_outline,
                label: 'Bookmark',
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.bookmarks,
                ).then((_) => _reload()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _smallAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {String? action, VoidCallback? onTap}) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppTextStyles.title(context))),
        if (action != null) TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }

  Widget _shortcuts(List<_ShortcutSurah> shortcuts) {
    if (shortcuts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                Icons.auto_awesome_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(
                'Belum ada surah cepat',
                style: AppTextStyles.subtitle(context),
              ),
              const SizedBox(height: 6),
              Text(
                'Pilih surah favorit di Pengaturan agar muncul di sini.',
                style: AppTextStyles.body(context),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: shortcuts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) {
        final item = shortcuts[index];
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await Navigator.pushNamed(
              context,
              AppRoutes.reader,
              arguments: ReaderArgs(initialPage: item.startPage),
            );
            await _reload();
          },
          child: Ink(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    '${item.surah.number}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.surah.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.subtitle(context),
                      ),
                      Text(
                        'Juz ${item.juzPage} - Hal. ${item.startPage}',
                        style: AppTextStyles.label(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DashboardData {
  const _DashboardData({
    required this.target,
    required this.progress,
    required this.shortcuts,
  });
  final KhatamTarget? target;
  final KhatamProgress? progress;
  final List<_ShortcutSurah> shortcuts;
}

class _ShortcutSurah {
  const _ShortcutSurah({required this.surah, required this.startPage, required this.juzPage});
  final Surah surah;
  final int startPage;
  final int juzPage;
}
