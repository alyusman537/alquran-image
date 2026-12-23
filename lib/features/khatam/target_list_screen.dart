import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/khatam_target.dart';
import '../../data/repositories/khatam_repository.dart';

class TargetListScreen extends StatefulWidget {
  const TargetListScreen({super.key});

  @override
  State<TargetListScreen> createState() => _TargetListScreenState();
}

class _TargetListScreenState extends State<TargetListScreen> {
  final KhatamRepository _repo = KhatamRepository();
  late Future<List<KhatamTarget>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.getTargets();
  }

  void _reload() {
    setState(() => _future = _repo.getTargets());
  }

  Future<void> _setActive(KhatamTarget target) async {
    await _repo.setActiveTarget(target.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Target aktif diperbarui.')));
    _reload();
  }

  Future<void> _delete(KhatamTarget target) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Target'),
        content: const Text('Target dan seluruh jadwalnya akan dihapus. Lanjutkan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _repo.deleteTarget(target.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Target dihapus.')));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Target Khatam')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, AppRoutes.targetCreate);
          _reload();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<KhatamTarget>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const <KhatamTarget>[];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.flag_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 12),
                    Text('Belum ada target khatam', style: AppTextStyles.title(context)),
                    const SizedBox(height: 8),
                    Text('Buat jadwal khatam agar bacaanmu terarah.', style: AppTextStyles.body(context), textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final t = items[index];
                final date = DateFormat('d MMM yyyy', 'id_ID').format(t.startDate);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${t.targetDays} hari • ${t.sessionsPerDay} sesi/hari',
                                style: AppTextStyles.subtitle(context),
                              ),
                            ),
                            if (t.isActive)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(20)),
                                child: Text('Aktif', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Mulai: $date • Status: ${t.status.name}', style: AppTextStyles.body(context)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: () async {
                                await Navigator.pushNamed(context, AppRoutes.targetDetail, arguments: t.id);
                                _reload();
                              },
                              child: const Text('Detail'),
                            ),
                            if (!t.isActive)
                              OutlinedButton(
                                onPressed: () => _setActive(t),
                                child: const Text('Jadikan Aktif'),
                              ),
                            TextButton(
                              onPressed: () => _delete(t),
                              style: TextButton.styleFrom(foregroundColor: AppColors.error),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
