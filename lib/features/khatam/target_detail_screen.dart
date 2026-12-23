import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/khatam_schedule.dart';
import '../../data/models/khatam_target.dart';
import '../../data/repositories/khatam_repository.dart';
import '../../data/services/khatam_progress_service.dart';
import '../reader/reader_args.dart';

class TargetDetailScreen extends StatefulWidget {
  const TargetDetailScreen({super.key, required this.targetId});

  final int targetId;

  @override
  State<TargetDetailScreen> createState() => _TargetDetailScreenState();
}

class _TargetDetailScreenState extends State<TargetDetailScreen> {
  final KhatamRepository _repo = KhatamRepository();
  late final KhatamProgressService _progressService;
  late Future<_DetailData> _future;

  @override
  void initState() {
    super.initState();
    _progressService = KhatamProgressService(repository: _repo);
    _future = _load();
  }

  Future<_DetailData> _load() async {
    final target = await _repo.getTargetById(widget.targetId);
    if (target == null) throw Exception('Target tidak ditemukan');
    final schedules = await _repo.getSchedules(widget.targetId);
    final progress = await _progressService.getProgress(target);
    return _DetailData(target: target, schedules: schedules, progress: progress);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _continue(_DetailData data) async {
    final resume = await _progressService.resolveResumeTarget(data.target);
    if (resume == null || !mounted) return;
    await Navigator.pushNamed(
      context,
      AppRoutes.reader,
      arguments: ReaderArgs(
        mode: ReaderMode.schedule,
        initialPage: resume.page,
        rangeStart: resume.schedule.startPage,
        rangeEnd: resume.schedule.endPage,
        targetId: data.target.id,
        scheduleId: resume.schedule.id,
        dayIndex: resume.schedule.dayIndex,
        sessionIndex: resume.schedule.sessionIndex,
      ),
    );
    _reload();
  }

  Future<void> _openSession(KhatamTarget target, KhatamSchedule s) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.reader,
      arguments: ReaderArgs(
        mode: ReaderMode.schedule,
        initialPage: s.startPage,
        rangeStart: s.startPage,
        rangeEnd: s.endPage,
        targetId: target.id,
        scheduleId: s.id,
        dayIndex: s.dayIndex,
        sessionIndex: s.sessionIndex,
      ),
    );
    _reload();
  }

  Future<void> _clearLastRead(KhatamTarget target) async {
    await _repo.clearLastReadPage(target.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tanda halaman terakhir dihapus.')));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Target')),
      body: FutureBuilder<_DetailData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat: ${snapshot.error}'));
          }
          final data = snapshot.data!;
          final t = data.target;
          final p = data.progress;
          final byDay = <int, List<KhatamSchedule>>{};
          for (final s in data.schedules) {
            byDay.putIfAbsent(s.dayIndex, () => <KhatamSchedule>[]).add(s);
          }
          final days = byDay.keys.toList()..sort();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text('${t.targetDays} hari • ${t.sessionsPerDay} sesi/hari', style: AppTextStyles.title(context))),
                          if (t.isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(20)),
                              child: Text('Aktif', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Mulai ${DateFormat('d MMM yyyy', 'id_ID').format(t.startDate)}', style: AppTextStyles.body(context)),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(value: (p.percent / 100).clamp(0, 1), minHeight: 10, backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest),
                      ),
                      const SizedBox(height: 8),
                      Text('${p.completedPages}/${p.totalPages} halaman • ${p.percent.toStringAsFixed(1)}% • Hari ${p.currentDayIndex + 1}/${p.totalDays}', style: AppTextStyles.body(context)),
                      if (t.lastReadPage != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(child: Text('Halaman terakhir ditandai: ${t.lastReadPage}', style: AppTextStyles.label(context))),
                            TextButton(onPressed: () => _clearLastRead(t), child: const Text('Hapus tanda')),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () => _continue(data),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Lanjutkan Bacaan'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Jadwal Harian', style: AppTextStyles.title(context)),
              const SizedBox(height: 10),
              for (final day in days)
                _dayTile(context, t, day, byDay[day] ?? const <KhatamSchedule>[]),
            ],
          );
        },
      ),
    );
  }

  Widget _dayTile(BuildContext context, KhatamTarget target, int dayIndex, List<KhatamSchedule> sessions) {
    final done = sessions.where((s) => s.status == SessionStatus.done).length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        title: Text('Hari ${dayIndex + 1}', style: AppTextStyles.subtitle(context)),
        subtitle: Text('$done/${sessions.length} sesi selesai', style: AppTextStyles.body(context)),
        children: [
          for (final s in sessions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                s.status == SessionStatus.done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: s.status == SessionStatus.done ? AppColors.success : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              title: Text('Sesi ${s.sessionIndex + 1} • Hal. ${s.startPage}-${s.endPage}'),
              subtitle: Text(s.status == SessionStatus.done ? 'Selesai' : 'Belum selesai'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openSession(target, s),
            ),
        ],
      ),
    );
  }
}

class _DetailData {
  const _DetailData({required this.target, required this.schedules, required this.progress});
  final KhatamTarget target;
  final List<KhatamSchedule> schedules;
  final KhatamProgress progress;
}
