import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/catalog_cubit.dart';
import '../models/ebook.dart';
import '../services/prefs_service.dart';

class ReaderPage extends StatefulWidget {
  final Ebook ebook;
  final bool isPreview;

  const ReaderPage({
    super.key,
    required this.ebook,
    this.isPreview = false,
  });

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final _prefs = PrefsService();
  late int _currentPage;
  double _fontSize = 16.5;
  String _readerMode = 'light'; // light, sepia, dark

  @override
  void initState() {
    super.initState();
    _currentPage = widget.ebook.lastPage.clamp(
      1,
      widget.ebook.sampleChapters.isEmpty ? 1 : widget.ebook.sampleChapters.length,
    );
    _loadReaderPrefs();
  }

  Future<void> _loadReaderPrefs() async {
    final size = await _prefs.getReaderFontSize();
    final mode = await _prefs.getReaderMode();
    if (!mounted) return;
    setState(() {
      _fontSize = size;
      _readerMode = mode;
    });
  }

  Future<void> _changeFontSize(double delta) async {
    final next = (_fontSize + delta).clamp(13.0, 24.0);
    setState(() => _fontSize = next);
    await _prefs.saveReaderFontSize(next);
  }

  Future<void> _changeReaderMode(String mode) async {
    setState(() => _readerMode = mode);
    await _prefs.saveReaderMode(mode);
  }

  void _goToPage(int page, int total) {
    setState(() => _currentPage = page);
    if (!widget.isPreview && widget.ebook.isOwned) {
      final progress = ((page / total) * 100).round().clamp(1, 100);
      context.read<CatalogCubit>().saveProgress(
            widget.ebook.id,
            progress: progress,
            lastPage: page,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chapters = widget.ebook.sampleChapters.isNotEmpty
        ? widget.ebook.sampleChapters
        : [widget.ebook.description];

    final bgColor = switch (_readerMode) {
      'sepia' => const Color(0xFFF6EEDB),
      'dark' => const Color(0xFF141320),
      _ => Colors.white,
    };
    final textColor = switch (_readerMode) {
      'sepia' => const Color(0xFF3E3022),
      'dark' => const Color(0xFFECEBF5),
      _ => AppColors.textDark,
    };

    final totalPages = chapters.length;
    final progress = (_currentPage / totalPages).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.ebook.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.isPreview
                  ? 'Mode Cuplikan • Hal $_currentPage/$totalPages'
                  : 'Hal $_currentPage/$totalPages (${(progress * 100).round()}%)',
              style: TextStyle(
                fontSize: 11.5,
                color: textColor.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Perkecil teks',
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: () => _changeFontSize(-1.5),
          ),
          IconButton(
            tooltip: 'Perbesar teks',
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: () => _changeFontSize(1.5),
          ),
          PopupMenuButton<String>(
            tooltip: 'Tema Baca',
            icon: const Icon(Icons.palette_outlined),
            onSelected: _changeReaderMode,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'light', child: Text('Terang (Putih)')),
              PopupMenuItem(value: 'sepia', child: Text('Sepia (Nyaman)')),
              PopupMenuItem(value: 'dark', child: Text('Gelap (Malam)')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            color: AppColors.primary,
            backgroundColor: textColor.withValues(alpha: 0.1),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Text(
                chapters[_currentPage - 1],
                style: TextStyle(
                  fontSize: _fontSize,
                  height: 1.8,
                  color: textColor,
                  fontFamily: 'serif',
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              border: Border(
                top: BorderSide(color: textColor.withValues(alpha: 0.12)),
              ),
            ),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _currentPage > 1
                      ? () => _goToPage(_currentPage - 1, totalPages)
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: const Text('Sebelumnya'),
                ),
                const Spacer(),
                Text(
                  '$_currentPage / $totalPages',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _currentPage < totalPages
                      ? () => _goToPage(_currentPage + 1, totalPages)
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('Berikutnya'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
