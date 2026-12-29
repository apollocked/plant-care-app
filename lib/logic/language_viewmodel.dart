import 'package:flutter/material.dart';
import 'package:plant_care_app/core/l10n/l10n.dart';
import 'package:plant_care_app/data/services/storage_service.dart';

class LanguageService extends ChangeNotifier {
  LanguageService(this._storageService);
  final StorageService _storageService;
  Locale _locale = const Locale('en');
  Locale get locale => _locale;

  void loadLocale() {
    String? languageCode = _storageService.getLanguage();
    if (languageCode == null) {
      // A first start follows the phone. People who already use the app got
      // English without choosing it, so they keep it. Saved because reminders
      // and the widget read the language from storage.
      String phone =
          WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      if (phone == 'ckb') phone = 'ku'; // Android's code for Sorani Kurdish
      languageCode =
          _storageService.getIsFirstTime() &&
              L10n.all.any((l) => l.languageCode == phone)
          ? phone
          : 'en';
      _storageService.saveLanguage(languageCode);
    }
    if (L10n.all.any((l) => l.languageCode == languageCode)) {
      _locale = Locale(languageCode);
      notifyListeners();
    }
  }

  void setLocale(Locale locale) {
    if (!L10n.all.contains(locale)) return;
    _locale = locale;
    _storageService.saveLanguage(locale.languageCode);
    notifyListeners();
  }
}
