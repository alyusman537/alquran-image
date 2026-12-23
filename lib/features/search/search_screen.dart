import 'package:flutter/material.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/surah.dart';
import '../../data/repositories/quran_repository.dart';
import '../reader/reader_args.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final QuranRepository _repo = QuranRepository();
  final TextEditingController _searchController = TextEditingController();
  late Future<List<Surah>> _surahsFuture;
  late Future<List<JuzInfo>> _juzFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _surahsFuture = _repo.getAllSurahs();
    _juzFuture = _repo.getJuzList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value.trim();
      _surahsFuture = _repo.searchSurah(_query);
    });
  }

  Future<void> _openPage(int page) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.reader,
      arguments: ReaderArgs(initialPage: page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cari Surah & Juz'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Surah'),
              Tab(text: 'Juz'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _surahTab(),
            _juzTab(),
          ],
        ),
      ),
    );
  }

  Widget _surahTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Cari nomor, nama surah, atau arti...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Surah>>(
            future: _surahsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data ?? const <Surah>[];
              if (items.isEmpty) {
                return const Center(child: Text('Surah tidak ditemukan.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final s = items[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        foregroundColor: Theme.of(context).colorScheme.primary,
                        child: Text('${s.number}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                      title: Text(s.englishName, style: AppTextStyles.subtitle(context)),
                      subtitle: Text('${s.englishNameTranslation} • ${s.ayahCount} ayat • ${s.revelationType}'),
                      trailing: Text(
                        s.name,
                        textDirection: TextDirection.rtl,
                        style: AppTextStyles.arabic(context).copyWith(fontSize: 20),
                      ),
                      onTap: () async {
                        final page = await _repo.getSurahStartPage(s.number);
                        if (page == null || !mounted) return;
                        await _openPage(page);
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _juzTab() {
    return FutureBuilder<List<JuzInfo>>(
      future: _juzFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? const <JuzInfo>[];
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final j = items[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
                  child: Text('${j.juz}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
                title: Text('Juz ${j.juz}', style: AppTextStyles.subtitle(context)),
                subtitle: Text('Mulai halaman ${j.startPage}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openPage(j.startPage),
              ),
            );
          },
        );
      },
    );
  }
}
