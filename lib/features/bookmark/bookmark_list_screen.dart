import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/bookmark.dart';
import '../../data/repositories/bookmark_repository.dart';
import '../../data/repositories/quran_repository.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/loading_state.dart';
import '../reader/reader_args.dart';

class BookmarkListScreen extends StatefulWidget {
  const BookmarkListScreen({super.key});

  @override
  State<BookmarkListScreen> createState() => _BookmarkListScreenState();
}

class _BookmarkListScreenState extends State<BookmarkListScreen> {
  final BookmarkRepository _bookmarkRepository = BookmarkRepository();
  final QuranRepository _quranRepository = QuranRepository();
  late Future<List<_BookmarkView>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<_BookmarkView>> _load() async {
    final bookmarks = await _bookmarkRepository.getBookmarks();
    final views = <_BookmarkView>[];
    for (final b in bookmarks) {
      final info = await _quranRepository.getPageInfo(b.page);
      views.add(_BookmarkView(bookmark: b, pageInfo: info));
    }
    return views;
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _delete(Bookmark bookmark) async {
    await _bookmarkRepository.removeBookmark(bookmark.page);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bookmark halaman ${bookmark.page} dihapus.')));
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmark')),
      body: FutureBuilder<List<_BookmarkView>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingState(message: 'Memuat bookmark...');
          }
          if (snapshot.hasError) {
            return ErrorState(message: '${snapshot.error}', onRetry: _refresh);
          }
          final items = snapshot.data ?? const <_BookmarkView>[];
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.bookmark_border,
              title: 'Belum ada bookmark',
              message: 'Tandai halaman saat membaca untuk kembali dengan cepat.',
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                final b = item.bookmark;
                final info = item.pageInfo;
                final date = DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(b.createdAt);
                return Dismissible(
                  key: ValueKey('bookmark-${b.page}-${b.id ?? 0}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.delete_outline, color: AppColors.white),
                  ),
                  onDismissed: (_) => _delete(b),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                        child: Text('${b.page}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                      title: Text(info == null ? 'Halaman ${b.page}' : '${info.surahEnglishName} • Hal. ${b.page}'),
                      subtitle: Text(
                        info == null ? date : 'Juz ${info.juz} • ${info.surahName}\n$date',
                        style: AppTextStyles.body(context).copyWith(fontSize: 12),
                      ),
                      isThreeLine: info != null,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await Navigator.pushNamed(
                          context,
                          AppRoutes.reader,
                          arguments: ReaderArgs(initialPage: b.page),
                        );
                        if (mounted) _refresh();
                      },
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

class _BookmarkView {
  const _BookmarkView({required this.bookmark, required this.pageInfo});
  final Bookmark bookmark;
  final PageInfo? pageInfo;
}
