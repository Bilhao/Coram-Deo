import 'package:coramdeo/utils/base_provider.dart';
import 'package:coramdeo/utils/constants.dart';

class OracoesProvider extends BaseProvider {
  OracoesProvider() {
    _initialize();
  }

  List<String> _favoritas = [];
  int _selectedTabIndex = 0;
  bool _preferencesLoaded = false;

  List<String> get favoritas => List.unmodifiable(_favoritas);
  int get selectedTabIndex => _selectedTabIndex;
  bool get preferencesLoaded => _preferencesLoaded;

  bool isFavorite(String route) => _favoritas.contains(route);

  Future<void> _initialize() async {
    await safePrefOperation((prefs) async {
      _favoritas = prefs.getStringList(AppConstants.favoritePrayersKey) ?? [];
      final savedIndex = prefs.getInt(AppConstants.prayersViewModeKey) ?? 0;
      _selectedTabIndex = savedIndex.clamp(0, 1);
      _preferencesLoaded = true;
      notifyListeners();
      return true;
    }, errorContext: 'Loading prayer preferences');
  }

  Future<void> toggleFavorita(String oracao) async {
    await safePrefOperation((prefs) async {
      if (_favoritas.contains(oracao)) {
        _favoritas.remove(oracao);
      } else {
        _favoritas.add(oracao);
      }
      await prefs.setStringList(AppConstants.favoritePrayersKey, _favoritas);
      notifyListeners();
      return true;
    }, errorContext: 'Toggling favorite prayer');
  }

  Future<void> setSelectedTabIndex(int index) async {
    final clamped = index.clamp(0, 1);
    if (_selectedTabIndex == clamped) return;
    _selectedTabIndex = clamped;
    notifyListeners();

    await safePrefOperation((prefs) async {
      await prefs.setInt(AppConstants.prayersViewModeKey, clamped);
      return true;
    }, errorContext: 'Saving prayer view mode');
  }
}
