import 'dart:convert';
import 'package:coramdeo/app/liturgia_diaria/data.dart';
import 'package:coramdeo/utils/base_provider.dart';

class LiturgiaDiariaProvider extends BaseProvider {
  LiturgiaDiariaProvider() {
    _initialize();
  }

  LiturgiaDiaria data = LiturgiaDiaria();

  int _loadGeneration = 0;
  bool _isStale(int generation) => generation != _loadGeneration;

  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  int _day = DateTime.now().day;
  String _date = "";
  String _liturgia = "";
  String _primeiraLeituraTitulo = "";
  String _primeiraLeituraReferencia = "";
  String _primeiraLeituraTexto = "";
  String _salmoReferencia = "";
  String _salmoRefrao = "";
  String _salmoTexto = "";
  String _segundaLeituraTitulo = "";
  String _segundaLeituraReferencia = "";
  String _segundaLeituraTexto = "";
  String _evangelhoTitulo = "";
  String _evangelhoReferencia = "";
  String _evangelhoTexto = "";

  // Dedicated properties for today's liturgy (used by HomePage LiturgiaCard)
  String _todayLiturgia = "";
  String _todayPrimeiraLeituraReferencia = "";
  String _todaySalmoReferencia = "";
  String _todaySalmoRefrao = "";
  String _todaySegundaLeituraReferencia = "";
  String _todayEvangelhoReferencia = "";

  int get year => _year;
  int get month => _month;
  int get day => _day;
  String get date => _date;
  String get liturgia => _liturgia;
  String get primeiraLeituraTitulo => _primeiraLeituraTitulo;
  String get primeiraLeituraReferencia => _primeiraLeituraReferencia;
  String get primeiraLeituraText => _primeiraLeituraTexto;
  String get salmoReferencia => _salmoReferencia;
  String get salmoRefrao => _salmoRefrao;
  String get salmoText => _salmoTexto;
  String get segundaLeituraTitulo => _segundaLeituraTitulo;
  String get segundaLeituraReferencia => _segundaLeituraReferencia;
  String get segundaLeituraText => _segundaLeituraTexto;
  String get evangelhoTitle => _evangelhoTitulo;
  String get evangelhoReferencia => _evangelhoReferencia;
  String get evangelhoText => _evangelhoTexto;

  // Getters for today's liturgy (guarantees HomePage card always shows today)
  String get todayLiturgia => _todayLiturgia.isNotEmpty ? _todayLiturgia : _liturgia;
  String get todayPrimeiraLeituraReferencia => _todayPrimeiraLeituraReferencia.isNotEmpty ? _todayPrimeiraLeituraReferencia : _primeiraLeituraReferencia;
  String get todaySalmoReferencia => _todaySalmoReferencia.isNotEmpty ? _todaySalmoReferencia : _salmoReferencia;
  String get todaySalmoRefrao => _todaySalmoRefrao.isNotEmpty ? _todaySalmoRefrao : _salmoRefrao;
  String get todaySegundaLeituraReferencia => _todaySegundaLeituraReferencia.isNotEmpty ? _todaySegundaLeituraReferencia : _segundaLeituraReferencia;
  String get todayEvangelhoReferencia => _todayEvangelhoReferencia.isNotEmpty ? _todayEvangelhoReferencia : _evangelhoReferencia;

  bool _isToday(int day, int month, int year) {
    final now = DateTime.now();
    return day == now.day && month == now.month && year == now.year;
  }

  void _syncTodayFields() {
    _todayLiturgia = _liturgia;
    _todayPrimeiraLeituraReferencia = _primeiraLeituraReferencia;
    _todaySalmoReferencia = _salmoReferencia;
    _todaySalmoRefrao = _salmoRefrao;
    _todaySegundaLeituraReferencia = _segundaLeituraReferencia;
    _todayEvangelhoReferencia = _evangelhoReferencia;
  }

  String _cacheKey(int day, int month, int year) => "liturgia_cache_${day}_${month}_$year";

  Future<void> _initialize() async {
    final generation = ++_loadGeneration;
    final targetDay = _day;
    final targetMonth = _month;
    final targetYear = _year;
    setLoading(true);

    final loaded = await _loadFromCache(
      targetDay,
      targetMonth,
      targetYear,
      generation: generation,
    );
    if (_isStale(generation)) return;

    if (!loaded || _liturgia.isEmpty) {
      clearError();
      await _fetchFreshData(
        generation: generation,
        targetDay: targetDay,
        targetMonth: targetMonth,
        targetYear: targetYear,
      );
      if (_isStale(generation)) return;
    }

    setLoading(false);
    notifyListeners();
  }

  Future<bool> _loadFromCache(
    int day,
    int month,
    int year, {
    required int generation,
  }) async {
    bool loaded = false;
    await safePrefOperation((prefs) async {
      if (_isStale(generation)) return false;
      final key = _cacheKey(day, month, year);
      final cachedJson = prefs.getString(key);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        try {
          final Map<String, dynamic> map = jsonDecode(cachedJson);
          _applyDataMap(map, day: day, month: month, year: year);
          loaded = _liturgia.isNotEmpty;
          return true;
        } catch (_) {}
      }

      // Fallback: check legacy keys if this matches todayKey
      final todayKey = "$day-$month-$year";
      final storedDate = prefs.getString('liturgiaDiariaDate');
      if (storedDate == todayKey) {
        _date = prefs.getString('liturgiaDiaria_date') ?? '';
        _liturgia = prefs.getString('liturgiaDiaria_liturgia') ?? '';
        _primeiraLeituraReferencia = prefs.getString('liturgiaDiaria_primeiraLeituraReferencia') ?? '';
        _primeiraLeituraTitulo = prefs.getString('liturgiaDiaria_primeiraLeituraTitulo') ?? '';
        _primeiraLeituraTexto = prefs.getString('liturgiaDiaria_primeiraLeituraTexto') ?? '';
        _salmoReferencia = prefs.getString('liturgiaDiaria_salmoReferencia') ?? '';
        _salmoRefrao = prefs.getString('liturgiaDiaria_salmoRefrao') ?? '';
        _salmoTexto = prefs.getString('liturgiaDiaria_salmoTexto') ?? '';
        _segundaLeituraReferencia = prefs.getString('liturgiaDiaria_segundaLeituraReferencia') ?? '';
        _segundaLeituraTitulo = prefs.getString('liturgiaDiaria_segundaLeituraTitulo') ?? '';
        _segundaLeituraTexto = prefs.getString('liturgiaDiaria_segundaLeituraTexto') ?? '';
        _evangelhoReferencia = prefs.getString('liturgiaDiaria_evangelhoReferencia') ?? '';
        _evangelhoTitulo = prefs.getString('liturgiaDiaria_evangelhoTitulo') ?? '';
        _evangelhoTexto = prefs.getString('liturgiaDiaria_evangelhoTexto') ?? '';
        if (_isToday(day, month, year)) {
          _syncTodayFields();
        }
        loaded = _liturgia.isNotEmpty;
        return true;
      }
      return false;
    }, errorContext: 'Loading cached daily liturgy');
    return loaded;
  }

  void _applyDataMap(
    Map<String, dynamic> map, {
    required int day,
    required int month,
    required int year,
  }) {
    _date = map['date'] ?? '';
    _liturgia = map['liturgia'] ?? '';
    _primeiraLeituraReferencia = map['primeiraLeituraReferencia'] ?? '';
    _primeiraLeituraTitulo = map['primeiraLeituraTitulo'] ?? '';
    _primeiraLeituraTexto = map['primeiraLeituraTexto'] ?? '';
    _salmoReferencia = map['salmoReferencia'] ?? '';
    _salmoRefrao = map['salmoRefrao'] ?? '';
    _salmoTexto = map['salmoTexto'] ?? '';
    _segundaLeituraReferencia = map['segundaLeituraReferencia'] ?? '';
    _segundaLeituraTitulo = map['segundaLeituraTitulo'] ?? '';
    _segundaLeituraTexto = map['segundaLeituraTexto'] ?? '';
    _evangelhoReferencia = map['evangelhoReferencia'] ?? '';
    _evangelhoTitulo = map['evangelhoTitulo'] ?? '';
    _evangelhoTexto = map['evangelhoTexto'] ?? '';

    if (_isToday(day, month, year)) {
      _syncTodayFields();
    }
  }

  Future<void> _fetchFreshData({
    required int generation,
    required int targetDay,
    required int targetMonth,
    required int targetYear,
  }) async {
    await safeAsync(() async {
      await data.initLD(day: targetDay, month: targetMonth, year: targetYear);
      if (_isStale(generation)) return false;
      if (data.data == null) {
        setError('Erro ao carregar liturgia diária');
        return false;
      } else {
        _date = data.getDate();
        _liturgia = data.getLiturgia();
        _primeiraLeituraReferencia = data.getPrimeiraLeituraReferencia();
        _primeiraLeituraTitulo = data.getPrimeiraLeituraTitulo();
        _primeiraLeituraTexto = data.getPrimeiraLeituraTexto();
        _salmoReferencia = data.getSalmoReferencia();
        _salmoRefrao = data.getSalmoRefrao();
        _salmoTexto = data.getSalmoTexto();
        _segundaLeituraReferencia = data.getSegundaLeituraReferencia();
        _segundaLeituraTitulo = data.getSegundaLeituraTitulo();
        _segundaLeituraTexto = data.getSegundaLeituraTexto();
        _evangelhoReferencia = data.getEvangelhoReferencia();
        _evangelhoTitulo = data.getEvangelhoTitulo();
        _evangelhoTexto = data.getEvangelhoTexto();

        if (_isToday(targetDay, targetMonth, targetYear)) {
          _syncTodayFields();
        }

        await _cacheData();
        return !_isStale(generation);
      }
    }, errorContext: 'Fetching daily liturgy');
  }

  Future<void> _cacheData() async {
    await safePrefOperation((prefs) async {
      final key = _cacheKey(_day, _month, _year);
      final map = {
        'date': _date,
        'liturgia': _liturgia,
        'primeiraLeituraReferencia': _primeiraLeituraReferencia,
        'primeiraLeituraTitulo': _primeiraLeituraTitulo,
        'primeiraLeituraTexto': _primeiraLeituraTexto,
        'salmoReferencia': _salmoReferencia,
        'salmoRefrao': _salmoRefrao,
        'salmoTexto': _salmoTexto,
        'segundaLeituraReferencia': _segundaLeituraReferencia,
        'segundaLeituraTitulo': _segundaLeituraTitulo,
        'segundaLeituraTexto': _segundaLeituraTexto,
        'evangelhoReferencia': _evangelhoReferencia,
        'evangelhoTitulo': _evangelhoTitulo,
        'evangelhoTexto': _evangelhoTexto,
      };
      await prefs.setString(key, jsonEncode(map));

      // If today, also update legacy keys for backward compatibility
      if (_isToday(_day, _month, _year)) {
        final todayKey = "$_day-$_month-$_year";
        await prefs.setString('liturgiaDiariaDate', todayKey);
        await prefs.setString('liturgiaDiaria_date', _date);
        await prefs.setString('liturgiaDiaria_liturgia', _liturgia);
        await prefs.setString('liturgiaDiaria_primeiraLeituraReferencia', _primeiraLeituraReferencia);
        await prefs.setString('liturgiaDiaria_primeiraLeituraTitulo', _primeiraLeituraTitulo);
        await prefs.setString('liturgiaDiaria_primeiraLeituraTexto', _primeiraLeituraTexto);
        await prefs.setString('liturgiaDiaria_salmoReferencia', _salmoReferencia);
        await prefs.setString('liturgiaDiaria_salmoRefrao', _salmoRefrao);
        await prefs.setString('liturgiaDiaria_salmoTexto', _salmoTexto);
        await prefs.setString('liturgiaDiaria_segundaLeituraReferencia', _segundaLeituraReferencia);
        await prefs.setString('liturgiaDiaria_segundaLeituraTitulo', _segundaLeituraTitulo);
        await prefs.setString('liturgiaDiaria_segundaLeituraTexto', _segundaLeituraTexto);
        await prefs.setString('liturgiaDiaria_evangelhoReferencia', _evangelhoReferencia);
        await prefs.setString('liturgiaDiaria_evangelhoTitulo', _evangelhoTitulo);
        await prefs.setString('liturgiaDiaria_evangelhoTexto', _evangelhoTexto);
      }
      return true;
    }, errorContext: 'Caching daily liturgy');
  }

  Future<void> changeDate(int day, int month, {int? year, bool forceRefresh = false}) async {
    final targetYear = year ?? _year;

    // If already loaded in memory and not forcing refresh, return immediately
    if (!forceRefresh && _day == day && _month == month && _year == targetYear && _liturgia.isNotEmpty) {
      return;
    }

    final generation = ++_loadGeneration;
    _day = day;
    _month = month;
    _year = targetYear;
    setLoading(true);
    clearError();

    bool loadedFromCache = false;
    if (!forceRefresh) {
      loadedFromCache = await _loadFromCache(
        day,
        month,
        targetYear,
        generation: generation,
      );
      if (_isStale(generation)) return;
    }

    if (!loadedFromCache) {
      await _fetchFreshData(
        generation: generation,
        targetDay: day,
        targetMonth: month,
        targetYear: targetYear,
      );
      if (_isStale(generation)) return;
    }

    setLoading(false);
    notifyListeners();
  }
}
