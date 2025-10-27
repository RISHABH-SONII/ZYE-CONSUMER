import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/language_repository.dart';
import '../../domain/entities/language.dart';

class LocalLanguageRepository implements LanguageRepository {
  static const _kSelectedLangKey = 'selected_language';

  final List<Language> _languages = const [
    Language(code: 'hi', name: 'Hindi'),
    Language(code: 'en', name: 'English'),
    Language(code: 'kn', name: 'Kannada'),
    Language(code: 'mr', name: 'Marathi'),
    Language(code: 'bn', name: 'Bengali'),
    Language(code: 'ta', name: 'Tamil'),
  ];

  @override
  Future<List<Language>> fetchAllLanguages() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return List<Language>.from(_languages);
  }

  @override
  Future<void> persistSelectedLanguage(Language language) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(_kSelectedLangKey, json.encode(language.toJson()));
  }

  @override
  Future<Language?> getPersistedSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_kSelectedLangKey);
    if (jsonStr == null) return null;
    try {
      final map = json.decode(jsonStr) as Map<String, dynamic>;
      return Language.fromJson(map);
    } catch (_) {
      return null;
    }
  }
}
