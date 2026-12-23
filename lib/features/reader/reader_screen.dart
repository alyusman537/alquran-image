import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/khatam_schedule.dart';
import '../../data/repositories/bookmark_repository.dart';
import '../../data/repositories/khatam_repository.dart';
import '../../data/repositories/quran_repository.dart';
import '../../data/services/khatam_progress_service.dart';
import 'controllers/reader_controller.dart';
import 'reader_args.dart';
import 'widgets/jump_to_page_dialog.dart';
import 'widgets/page_info_sheet.dart';
import 'widgets/quran_page_view.dart';

export 'reader_args.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.args,
    this.quranRepository,
    this.bookmarkRepository,
    this.khatamRepository,
  });

  final ReaderArgs args;
  final QuranRepository? quranRepository;
  final BookmarkRepository? bookmarkRepository;
  final KhatamRepository? khatamRepository;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  // Test hooks
  bool debugGoNext() => _controller.next();
  bool debugGoPrev() => _controller.prev();

  late final ReaderController _controller;
  late final QuranRepository _quranRepository;
  late final BookmarkRepository _bookmarkRepository;
  late final KhatamRepository _khatamRepository;
  late final KhatamProgressService _khatamProgressService;
  PageInfo? _pageInfo;
  bool _loadingInfo = true;
  bool _showChrome = true;
  bool _isBookmarked = false;
  int? _markedLastPage;

  @override
  void initState() {
    super.initState();
    _quranRepository = widget.quranRepository ?? QuranRepository();
    _bookmarkRepository = widget.bookmarkRepository ?? BookmarkRepository();
    _khatamRepository = widget.khatamRepository ?? KhatamRepository();
    _controller = ReaderController(widget.args);
    _khatamProgressService = KhatamProgressService(repository: _khatamRepository);
    _controller.addListener(_onPageChanged);
    _loadPageInfo();
    _loadLastReadMark();
  }

  @override
  void dispose() {
    _controller.removeListener(_onPageChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged() {
    _loadPageInfo();
    final scheduleId = widget.args.scheduleId;
    if (scheduleId != null) {
      _khatamProgressService.markSessionDoneIfNeeded(scheduleId, _controller.currentPage);
    }
    setState(() {});
  }

  Future<void> _loadPageInfo() async {
    setState(() => _loadingInfo = true);
    final info = await _quranRepository.getPageInfo(_controller.currentPage);
    final bookmarked = await _bookmarkRepository.isBookmarked(_controller.currentPage);
    if (!mounted) return;
    setState(() {
      _pageInfo = info;
      _isBookmarked = bookmarked;
      _loadingInfo = false;
    });
  }

  Future<void> _loadLastReadMark() async {
    final targetId = widget.args.targetId;
    if (targetId == null) return;
    final page = await _khatamRepository.getLastReadPage(targetId);
    if (!mounted) return;
    setState(() => _markedLastPage = page);
  }

  Future<void> _markLastReadPage() async {
    final targetId = widget.args.targetId;
    if (targetId == null) return;
    final page = _controller.currentPage;
    await _khatamRepository.setLastReadPage(targetId, page);
    if (!mounted) return;
    setState(() => _markedLastPage = page);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Halaman $page ditandai sebagai terakhir dibaca.')));
  }

  Future<void> _clearLastReadPage() async {
    final targetId = widget.args.targetId;
    if (targetId == null) return;
    await _khatamRepository.clearLastReadPage(targetId);
    if (!mounted) return;
    setState(() => _markedLastPage = null);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Tanda halaman terakhir dihapus.')));
  }

  Future<void> _markSessionDone() async {
    final scheduleId = widget.args.scheduleId;
    if (scheduleId == null) return;
    await _khatamRepository.updateScheduleStatus(scheduleId, SessionStatus.done);
    final targetId = widget.args.targetId;
    if (targetId != null) {
      final schedules = await _khatamRepository.getSchedules(targetId);
      if (schedules.isNotEmpty && schedules.every((s) => s.status == SessionStatus.done)) {
        await _khatamRepository.markTargetDone(targetId);
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Sesi ditandai selesai.')));
  }

  Future<void> _toggleBookmark() async {
    final page = _controller.currentPage;
    final nowBookmarked = await _bookmarkRepository.toggleBookmark(page);
    if (!mounted) return;
    setState(() => _isBookmarked = nowBookmarked);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(nowBookmarked ? 'Halaman $page ditandai.' : 'Bookmark halaman $page dihapus.'),
          duration: const Duration(milliseconds: 900),
        ),
      );
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 200) return;
    // Swipe right (positive velocity) = next page.
    // Swipe left (negative velocity) = previous page.
    if (velocity > 0) {
      final ok = _controller.next();
      if (!ok) _showBlockedMessage(next: true);
    } else {
      final ok = _controller.prev();
      if (!ok) _showBlockedMessage(next: false);
    }
  }

  void _showBlockedMessage({required bool next}) {
    final msg = _controller.isSchedule
        ? (next
            ? 'Sudah di batas akhir sesi (hal. ${_controller.rangeEnd}).'
            : 'Sudah di batas awal sesi (hal. ${_controller.rangeStart}).')
        : (next ? 'Ini halaman terakhir.' : 'Ini halaman pertama.');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(milliseconds: 900)));
  }

  Future<void> _jumpToPage() async {
    final page = await showJumpToPageDialog(
      context,
      currentPage: _controller.currentPage,
      minPage: _controller.rangeStart,
      maxPage: _controller.rangeEnd,
    );
    if (page == null) return;
    final ok = _controller.goTo(page);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Halaman $page di luar rentang bacaan.')),
      );
    }
  }

  void _showInfo() {
    final info = _pageInfo;
    if (info == null) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => PageInfoSheet(info: info),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _controller.currentPage;
    final info = _pageInfo;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _showChrome
          ? AppBar(
              titleSpacing: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    info == null ? 'Halaman $page' :  info.surahName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    _loadingInfo
                        ? 'Memuat info...'
                        : 'Juz ${info?.juz ?? '-'} • Hal. $page/${AppConstants.totalPages}',
                    style: TextStyle(fontSize: 12, color: AppTextStyles.body(context).color),
                  ),
                ],
              ),
              actions: [
                if (!_controller.isSchedule)
                  IconButton(
                    tooltip: _isBookmarked ? 'Hapus bookmark' : 'Tandai bookmark',
                    onPressed: _toggleBookmark,
                    icon: Icon(_isBookmarked ? Icons.bookmark : Icons.bookmark_border),
                  ),
                IconButton(tooltip: 'Info halaman', onPressed: _showInfo, icon: const Icon(Icons.info_outline)),
                IconButton(tooltip: 'Lompat halaman', onPressed: _jumpToPage, icon: const Icon(Icons.numbers)),
              ],
            )
          : null,
      body: SafeArea(
        top: !_showChrome,
        bottom: false,
        child: Column(
          children: [
            if (_controller.isSchedule) _scheduleBanner(),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showChrome = !_showChrome),
                onHorizontalDragEnd: _handleHorizontalDragEnd,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeOut,
                  child: KeyedSubtree(
                    key: ValueKey<int>(page),
                    child: QuranPageView(page: page),
                  ),
                ),
              ),
            ),
            // _bottomBar(),
            // if (_controller.isSchedule) _scheduleActions(),
            if (_showChrome) ...[
              _bottomBar(),
              if (_controller.isSchedule) _scheduleActions(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _scheduleBanner() {
    final args = widget.args;
    final day = args.dayIndex == null ? '-' : '${args.dayIndex! + 1}';
    final session = args.sessionIndex == null ? '-' : '${args.sessionIndex! + 1}';
    final isMarked = _markedLastPage == _controller.currentPage;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Mode Jadwal • Hari $day, Sesi $session • Hal. ${_controller.rangeStart}-${_controller.rangeEnd}',
              style: TextStyle(color: Theme.of(context).colorScheme.onSecondaryContainer, fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
          TextButton.icon(
            onPressed: isMarked ? _clearLastReadPage : _markLastReadPage,
            icon: Icon(isMarked ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined, size: 18),
            label: Text(isMarked ? 'Hapus tanda' : 'Tandai terakhir'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scheduleActions() {
    final atEnd = _controller.currentPage >= _controller.rangeEnd;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        children: [
          Expanded(
            child: Text(
              _markedLastPage == null
                  ? 'Belum ada tanda halaman terakhir.'
                  : 'Halaman terakhir ditandai: $_markedLastPage',
              style: AppTextStyles.label(context),
            ),
          ),
          if (atEnd)
            TextButton(
              onPressed: _markSessionDone,
              child: const Text('Tandai sesi selesai'),
            ),
        ],
      ),
    );
  }

  // Widget _bottomBar() {
  //   return Container(
  //     padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
  //     decoration: BoxDecoration(
  //       color: Theme.of(context).colorScheme.surface,
  //       border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
  //     ),
  //     child: Row(
  //       children: [
  //         IconButton(
  //           tooltip: 'Sebelumnya',
  //           onPressed: _controller.canPrev
  //               ? () {
  //                   final ok = _controller.prev();
  //                   if (!ok) _showBlockedMessage(next: false);
  //                 }
  //               : null,
  //           icon: const Icon(Icons.chevron_left),
  //         ),
  //         Expanded(
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Text('Halaman ${_controller.currentPage}', style: AppTextStyles.subtitle(context)),
  //               const SizedBox(height: 2),
  //               Text(
  //                 _controller.isSchedule
  //                     ? 'Rentang ${_controller.rangeStart}-${_controller.rangeEnd}'
  //                     : 'Geser kanan: lanjut • Geser kiri: kembali',
  //                 style: AppTextStyles.label(context),
  //                 textAlign: TextAlign.center,
  //               ),
  //             ],
  //           ),
  //         ),
  //         IconButton(
  //           tooltip: 'Berikutnya',
  //           onPressed: _controller.canNext
  //               ? () {
  //                   final ok = _controller.next();
  //                   if (!ok) _showBlockedMessage(next: true);
  //                 }
  //               : null,
  //           icon: const Icon(Icons.chevron_right),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _bottomBar() {
    final atEnd = _controller.currentPage >= _controller.rangeEnd;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (atEnd)
            TextButton(
              onPressed: _markSessionDone,
              child: const Text('Tandai sesi selesai'),
            ),
          Text('Halaman', style: AppTextStyles.subtitle(context)),
          Text('${_controller.currentPage}', style: AppTextStyles.subtitle(context)),
        ],
      ),
    );
  }
}
