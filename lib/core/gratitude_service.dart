import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class GratitudeEntry {
  final String date;
  final String content;
  final List<String> imagePaths;

  GratitudeEntry({
    required this.date,
    required this.content,
    this.imagePaths = const [],
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'content': content,
        'imagePaths': imagePaths,
      };

  factory GratitudeEntry.fromJson(Map<String, dynamic> json) => GratitudeEntry(
        date: json['date'] as String,
        content: json['content'] as String,
        imagePaths: (json['imagePaths'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
      );
}

class GratitudeService extends ChangeNotifier {
  static final GratitudeService _instance = GratitudeService._internal();
  factory GratitudeService() => _instance;
  GratitudeService._internal();

  static const String _storageKey = 'gratitude_entries';
  final List<GratitudeEntry> _entries = [];
  List<GratitudeEntry> get entries => List.unmodifiable(_entries);

  GratitudeEntry? get latestEntry => _entries.isEmpty ? null : _entries.last;

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? encodedData = prefs.getString(_storageKey);
      if (encodedData != null) {
        final List<dynamic> decodedData = json.decode(encodedData);
        _entries.clear();
        _entries.addAll(
          decodedData.map((item) => GratitudeEntry.fromJson(item)).toList(),
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('GratitudeService initialization failed: $e');
    }
  }

  Future<void> addEntry(
    String content, {
    List<String> imagePaths = const [],
  }) async {
    final now = DateTime.now();
    final dateStr = '${now.day}/${now.month}/${now.year}';

    // Check if we already have an entry for today and update it, or add new
    final index = _entries.indexWhere((e) => e.date == dateStr);
    if (index != -1) {
      _entries[index] = GratitudeEntry(
        date: dateStr,
        content: content,
        imagePaths: List<String>.from(imagePaths),
      );
    } else {
      _entries.add(GratitudeEntry(
        date: dateStr,
        content: content,
        imagePaths: List<String>.from(imagePaths),
      ));
    }

    notifyListeners();
    await _saveToStorage();
  }

  GratitudeEntry? getTodaysEntry() {
    final now = DateTime.now();
    final dateStr = '${now.day}/${now.month}/${now.year}';
    try {
      return _entries.firstWhere((e) => e.date == dateStr);
    } catch (_) {
      return null;
    }
  }

  static bool isToday(String dateStr) {
    final now = DateTime.now();
    return dateStr == '${now.day}/${now.month}/${now.year}';
  }

  static String formatArabicDate(String rawDate) {
    final parts = rawDate.split('/');
    if (parts.length != 3) return rawDate;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null || month < 1 || month > 12) {
      return rawDate;
    }
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return '$day ${months[month - 1]} $year';
  }

  Future<void> deleteEntry(String dateStr) async {
    _entries.removeWhere((e) => e.date == dateStr);
    notifyListeners();
    await _saveToStorage();
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encodedData = json.encode(
        _entries.map((e) => e.toJson()).toList(),
      );
      await prefs.setString(_storageKey, encodedData);
    } catch (e) {
      debugPrint('Failed to save gratitude entries: $e');
    }
  }
}
