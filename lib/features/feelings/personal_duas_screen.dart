import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system.dart';
import '../../core/theme_service.dart';
import '../../shared/scaffold_with_background.dart';
import '../../shared/share_card_sheet.dart';

class _PersonalDua {
  final String id;
  final String title;
  final String body;
  final bool isFavorite;
  final String createdAt;

  const _PersonalDua({
    required this.id,
    required this.title,
    required this.body,
    this.isFavorite = false,
    required this.createdAt,
  });

  _PersonalDua copyWith({
    String? title,
    String? body,
    bool? isFavorite,
  }) {
    return _PersonalDua(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'isFavorite': isFavorite,
        'createdAt': createdAt,
      };

  factory _PersonalDua.fromJson(Map<String, dynamic> json) => _PersonalDua(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        isFavorite: json['isFavorite'] == true,
        createdAt: json['createdAt']?.toString() ?? '',
      );
}

/// `دَفْتَرُ أَدْعِيَتِي الْخَاصَّةُ` — دفتر خاص ومحفوظ محلياً فقط على الهاتف.
class PersonalDuasScreen extends StatefulWidget {
  const PersonalDuasScreen({super.key});

  @override
  State<PersonalDuasScreen> createState() => _PersonalDuasScreenState();
}

class _PersonalDuasScreenState extends State<PersonalDuasScreen> {
  static const String _prefsKey = 'personal_duas_list_v1';
  List<_PersonalDua> _items = [];
  bool _favoritesOnly = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    final list = <_PersonalDua>[];
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final entry in decoded) {
            if (entry is Map) {
              list.add(_PersonalDua.fromJson(Map<String, dynamic>.from(entry)));
            }
          }
        }
      } catch (_) {
        // Ignore corrupted JSON safely
      }
    }
    if (!mounted) return;
    setState(() {
      _items = list;
      _loaded = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode(_items.map((e) => e.toJson()).toList(growable: false)),
    );
  }

  Future<void> _openEditor({_PersonalDua? existing}) async {
    final isNightMode = ThemeService().isNightMode;
    final primaryColor = isNightMode
        ? const Color(0xFFF5F5DC)
        : const Color(0xFF5D4037);
    final secondaryColor = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.85)
        : const Color(0xFF8D6E63);

    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');

    final result = await showDialog<({String title, String body})>(
      context: context,
      builder: (dialogCtx) {
        String? errorText;
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 22),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: isNightMode
                      ? const Color(0xFF3A2423)
                      : const Color(0xFFFFFCF7),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFE6C98A),
                    width: 1.3,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: Color(0xFFE6C98A),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          existing == null ? 'دعاء جديد' : 'تعديل الدعاء',
                          style: AppTypography.thuluth(
                            fontSize: 22,
                          ).copyWith(color: primaryColor),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: Color(0xFFE6C98A),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.arabic(fontSize: 15).copyWith(
                        color: primaryColor,
                      ),
                      decoration: InputDecoration(
                        labelText: 'عنوان اختياري (مثال: لوالديّ)',
                        filled: true,
                        fillColor: isNightMode
                            ? Colors.white.withValues(alpha: 0.05)
                            : const Color(0xFFFCF2F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: const Color(0xFFE6C98A)
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: bodyCtrl,
                      textDirection: TextDirection.rtl,
                      maxLines: 5,
                      style: AppTypography.arabic(fontSize: 16).copyWith(
                        color: primaryColor,
                        height: 1.6,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتبي ما في قلبكِ من أدعيةٍ وأمنياتٍ…',
                        hintStyle: AppTypography.arabic(fontSize: 14).copyWith(
                          color: secondaryColor.withValues(alpha: 0.7),
                        ),
                        errorText: errorText,
                        filled: true,
                        fillColor: isNightMode
                            ? Colors.white.withValues(alpha: 0.05)
                            : const Color(0xFFFCF2F5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: const Color(0xFFE6C98A)
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogCtx),
                          child: Text(
                            'إلغاء',
                            style: AppTypography.arabic(fontSize: 14).copyWith(
                              color: secondaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            final body = bodyCtrl.text.trim();
                            if (body.isEmpty) {
                              setDialogState(
                                () => errorText = 'اكتبي نص الدعاء أولاً',
                              );
                              return;
                            }
                            Navigator.pop(dialogCtx, (
                              title: titleCtrl.text.trim(),
                              body: body,
                            ));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC09D63),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            existing == null ? 'حفظ' : 'تحديث',
                            style: AppTypography.arabic(fontSize: 14).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    bodyCtrl.dispose();

    if (result == null || !mounted) return;
    setState(() {
      if (existing == null) {
        _items.insert(
          0,
          _PersonalDua(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: result.title,
            body: result.body,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
      } else {
        final idx = _items.indexWhere((e) => e.id == existing.id);
        if (idx != -1) {
          _items[idx] = existing.copyWith(
            title: result.title,
            body: result.body,
          );
        }
      }
    });
    await _save();
  }

  Future<void> _toggleFav(_PersonalDua item) async {
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx == -1) return;
    setState(() {
      _items[idx] = item.copyWith(isFavorite: !item.isFavorite);
    });
    await _save();
  }

  Future<void> _delete(_PersonalDua item) async {
    setState(() => _items.removeWhere((e) => e.id == item.id));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor = isNightMode
            ? const Color(0xFFF5F5DC)
            : const Color(0xFF5D4037);
        final secondaryColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.90)
            : const Color(0xFF8D6E63);

        final visible = _favoritesOnly
            ? _items.where((e) => e.isFavorite).toList(growable: false)
            : _items;

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              'دَفْتَرُ أَدْعِيَتِي الْخَاصَّةُ',
              style: AppTypography.thuluth(
                fontSize: 24,
              ).copyWith(color: primaryColor),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
            actions: [
              IconButton(
                tooltip: _favoritesOnly ? 'عرض الكل' : 'المفضلة فقط',
                icon: Icon(
                  _favoritesOnly
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: const Color(0xFFC09D63),
                ),
                onPressed: () =>
                    setState(() => _favoritesOnly = !_favoritesOnly),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(),
            backgroundColor: const Color(0xFFC09D63),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(
              'أضيفي دعاءً',
              style: AppTypography.arabic(fontSize: 14).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/divider.png',
                      width: 210,
                      height: 26,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'مناجاتكِ الخاصة محفوظةٌ على جهازكِ فقط',
                      style: AppTypography.arabic(fontSize: 13.5).copyWith(
                        color: secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: !_loaded
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFC09D63),
                              ),
                            )
                          : visible.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(28),
                                    child: Container(
                                      padding: const EdgeInsets.all(24),
                                      decoration: BoxDecoration(
                                        color: isNightMode
                                            ? const Color(0xFF2B1A19)
                                                .withValues(alpha: 0.56)
                                            : const Color(0xFFFFFCF8)
                                                .withValues(alpha: 0.86),
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                          color: const Color(0xFFE6C98A)
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.auto_awesome,
                                            size: 30,
                                            color: Color(0xFFE6C98A),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            _favoritesOnly
                                                ? 'لا توجد أدعية مفضلة بعد.'
                                                : 'دفتركِ بانتظار أول دعاءٍ من قلبكِ.\nاضغطي على «أضيفي دعاءً» للبدء.',
                                            textAlign: TextAlign.center,
                                            style: AppTypography.arabic(
                                              fontSize: 15,
                                            ).copyWith(
                                              color: secondaryColor,
                                              height: 1.7,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    18,
                                    4,
                                    18,
                                    90,
                                  ),
                                  itemCount: visible.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final item = visible[index];
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: isNightMode
                                            ? const Color(0xFF2B1A19)
                                                .withValues(alpha: 0.62)
                                            : const Color(0xFFFFFCF8)
                                                .withValues(alpha: 0.88),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: const Color(0xFFE6C98A)
                                              .withValues(alpha: 0.62),
                                          width: 1.1,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          14,
                                          16,
                                          8,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            if (item.title.isNotEmpty) ...[
                                              Text(
                                                item.title,
                                                style: AppTypography.arabic(
                                                  fontSize: 15,
                                                ).copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFFC09D63),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                            ],
                                            Text(
                                              item.body,
                                              textDirection: TextDirection.rtl,
                                              style: AppTypography.arabic(
                                                fontSize: 17,
                                              ).copyWith(
                                                color: primaryColor,
                                                height: 1.75,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Divider(
                                              height: 1,
                                              color: const Color(0xFFE6C98A)
                                                  .withValues(alpha: 0.25),
                                            ),
                                            Row(
                                              children: [
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  icon: Icon(
                                                    item.isFavorite
                                                        ? Icons.favorite_rounded
                                                        : Icons
                                                            .favorite_border_rounded,
                                                    size: 19,
                                                    color: item.isFavorite
                                                        ? const Color(
                                                            0xFFD88BA3,
                                                          )
                                                        : const Color(
                                                            0xFFC09D63,
                                                          ),
                                                  ),
                                                  onPressed: () =>
                                                      _toggleFav(item),
                                                ),
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  icon: const Icon(
                                                    Icons.copy_rounded,
                                                    size: 18,
                                                    color: Color(0xFFC09D63),
                                                  ),
                                                  onPressed: () {
                                                    Clipboard.setData(
                                                      ClipboardData(
                                                        text: item.body,
                                                      ),
                                                    );
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          'تم نسخ الدعاء',
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  icon: const Icon(
                                                    Icons.share_outlined,
                                                    size: 18,
                                                    color: Color(0xFFC09D63),
                                                  ),
                                                  onPressed: () =>
                                                      ShareCardSheet.show(
                                                    context,
                                                    text: item.body,
                                                    sourceLabel: item.title,
                                                    badgeLabel:
                                                        'دُعَاءٌ مِنْ دَفْتَرِي',
                                                  ),
                                                ),
                                                const Spacer(),
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  icon: const Icon(
                                                    Icons.edit_outlined,
                                                    size: 18,
                                                    color: Color(0xFFC09D63),
                                                  ),
                                                  onPressed: () => _openEditor(
                                                    existing: item,
                                                  ),
                                                ),
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  icon: Icon(
                                                    Icons.delete_outline,
                                                    size: 18,
                                                    color: Colors
                                                        .redAccent.shade200,
                                                  ),
                                                  onPressed: () =>
                                                      _delete(item),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
