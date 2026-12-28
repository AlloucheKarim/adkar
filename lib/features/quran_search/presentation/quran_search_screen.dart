import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../../core/transitions.dart';
import '../../../shared/scaffold_with_background.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/screens/quran_reader_screen.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../quran/presentation/widgets/quran_vintage_chrome.dart';

/// محرك البحث المحلي دون إنترنت (اسم السورة، النص العربي، الترجمة، رقم الآية).
class QuranSearchScreen extends ConsumerStatefulWidget {
  const QuranSearchScreen({super.key});

  @override
  ConsumerState<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends ConsumerState<QuranSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<QuranSearchResult> _results = const [];
  bool _isSearching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () async {
      final query = value.trim();
      if (query.isEmpty) {
        if (!mounted) return;
        setState(() {
          _results = const [];
          _isSearching = false;
        });
        return;
      }
      setState(() => _isSearching = true);
      final found =
          await ref.read(quranRepositoryProvider).searchLocal(query);
      if (!mounted) return;
      setState(() {
        _results = found;
        _isSearching = false;
      });
    });
  }

  void _clearQuery() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _results = const [];
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return ScaffoldWithBackground(
          body: SafeArea(
            child: Column(
              children: [
                QuranVintageHeader(
                  palette: palette,
                  title: 'الْبَحْثُ فِي الْقُرْآنِ',
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: QuranDoubleGoldCard(
                    palette: palette,
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      onChanged: _onChanged,
                      style: AppTypography.uiBody(
                        fontSize: 15,
                        color: palette.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اسم سورة، كلمة عربية، أو آية مثل 2:255',
                        hintStyle: AppTypography.uiBody(
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: palette.deepGold,
                        ),
                        suffixIcon: _controller.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'مسح البحث',
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 19,
                                  color: palette.textSecondary,
                                ),
                                onPressed: _clearQuery,
                              ),
                      ),
                    ),
                  ),
                ),
                if (_isSearching)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        color: palette.deepGold,
                        backgroundColor: palette.cardBorder,
                      ),
                    ),
                  ),
                Expanded(
                  child: _results.isEmpty
                      ? QuranEmptyStateCard(
                          palette: palette,
                          icon: _controller.text.trim().isEmpty
                              ? Icons.menu_book_rounded
                              : Icons.search_off_rounded,
                          title: _controller.text.trim().isEmpty
                              ? 'ابحثي في كلام الله'
                              : 'لا توجد نتائج مطابقة',
                          subtitle: _controller.text.trim().isEmpty
                              ? 'يمكنكِ البحث عن اسم سورة، أو كلمة من الآيات، أو رقم آية مثل 2:255 دون إنترنت.'
                              : 'جرّبي كلمة أخرى أو تأكدي من تنزيل السور المطلوبة.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                          itemCount: _results.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 9),
                          itemBuilder: (context, index) {
                            final item = _results[index];
                            final isArabicSnippet =
                                item.type == QuranSearchResultType.verseArabic ||
                                    item.type == QuranSearchResultType.reference;
                            return QuranDoubleGoldCard(
                              palette: palette,
                              padding: const EdgeInsets.all(14),
                              onTap: () async {
                                final chapter = await ref
                                    .read(quranRepositoryProvider)
                                    .getChapterById(item.chapterId);
                                if (chapter != null && context.mounted) {
                                  Navigator.push(
                                    context,
                                    BookPageRoute(
                                      page: QuranReaderScreen(
                                        chapter: chapter,
                                        initialVerseKey: item.verseKey,
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  QuranGoldMedallion(
                                    palette: palette,
                                    icon: item.type ==
                                            QuranSearchResultType.chapter
                                        ? Icons.auto_stories_rounded
                                        : Icons.format_quote_rounded,
                                    size: 38,
                                    iconSize: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          item.title,
                                          style: AppTypography.uiBody(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: palette.deepGold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.highlightSnippet ??
                                              item.subtitle,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          textDirection: isArabicSnippet
                                              ? TextDirection.rtl
                                              : TextDirection.ltr,
                                          style: isArabicSnippet
                                              ? AppTypography.scheherazade(
                                                  fontSize: 20,
                                                  color: palette.textPrimary,
                                                )
                                              : AppTypography.phonetic(
                                                  fontSize: 13,
                                                  color: palette.textPrimary,
                                                ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Icon(
                                      Icons.chevron_left_rounded,
                                      size: 20,
                                      color: palette.deepGold
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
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
