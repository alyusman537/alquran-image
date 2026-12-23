import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/khatam_repository.dart';

class CreateTargetScreen extends StatefulWidget {
  const CreateTargetScreen({super.key, this.repository});

  final KhatamRepository? repository;

  @override
  State<CreateTargetScreen> createState() => _CreateTargetScreenState();
}

class _CreateTargetScreenState extends State<CreateTargetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _daysController = TextEditingController(text: '30');
  final _sessionsController = TextEditingController(text: '4');
  late final KhatamRepository _repo;
  DateTime _startDate = DateTime.now();
  bool _makeActive = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? KhatamRepository();
  }

  @override
  void dispose() {
    _daysController.dispose();
    _sessionsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final days = int.parse(_daysController.text.trim());
    final sessions = int.parse(_sessionsController.text.trim());
    setState(() => _saving = true);
    try {
      await _repo.createTarget(
        targetDays: days,
        sessionsPerDay: sessions,
        startDate: _startDate,
        makeActive: _makeActive,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Jadwal khatam berhasil dibuat.')));
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membuat jadwal: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = int.tryParse(_daysController.text.trim()) ?? 0;
    final sessions = int.tryParse(_sessionsController.text.trim()) ?? 0;
    final pagesPerDay = days > 0 ? (604 / days).toStringAsFixed(1) : '-';
    final pagesPerSession = (days > 0 && sessions > 0) ? (604 / days / sessions).toStringAsFixed(2) : '-';

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Jadwal Khatam')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Atur target khatam', style: AppTextStyles.title(context)),
            const SizedBox(height: 6),
            Text('Jadwal akan dibagi merata ke 604 halaman.', style: AppTextStyles.body(context)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _daysController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target hari', hintText: 'Contoh: 30'),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Masukkan jumlah hari yang valid';
                if (n > 604) return 'Maksimal 604 hari';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _sessionsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Sesi per hari', hintText: 'Contoh: 4'),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n <= 0) return 'Masukkan jumlah sesi yang valid';
                if (n > 604) return 'Terlalu banyak sesi';
                return null;
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Tanggal mulai'),
                child: Row(
                  children: [
                    Expanded(child: Text(DateFormat('dd MMM yyyy').format(_startDate))),
                    const Icon(Icons.calendar_today_outlined, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Jadikan target aktif'),
              subtitle: const Text('Target aktif dipakai untuk progres & notifikasi.'),
              value: _makeActive,
              onChanged: (v) => setState(() => _makeActive = v),
            ),
            const SizedBox(height: 10),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Perkiraan jadwal', style: AppTextStyles.subtitle(context)),
                    const SizedBox(height: 8),
                    Text('Total halaman: 604', style: AppTextStyles.body(context).copyWith(color: Theme.of(context).colorScheme.onSurface)),
                    Text('Rata-rata: $pagesPerDay halaman/hari', style: AppTextStyles.body(context).copyWith(color: Theme.of(context).colorScheme.onSurface)),
                    Text('Rata-rata: $pagesPerSession halaman/sesi', style: AppTextStyles.body(context).copyWith(color: Theme.of(context).colorScheme.onSurface)),
                    const SizedBox(height: 6),
                    Text(
                      'Sisa pembagian akan didistribusikan merata ke hari/sesi awal.',
                      style: AppTextStyles.body(context).copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? 'Menyimpan...' : 'Buat Jadwal'),
            ),
          ],
        ),
      ),
    );
  }
}
