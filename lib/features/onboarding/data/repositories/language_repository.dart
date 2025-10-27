import '../../domain/entities/language.dart';

abstract class LanguageRepository {
  Future<List<Language>> fetchAllLanguages();
  Future<void> persistSelectedLanguage(Language language);
  Future<Language?> getPersistedSelectedLanguage();
}
