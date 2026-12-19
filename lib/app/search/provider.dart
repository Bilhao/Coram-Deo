import 'package:coramdeo/app/biblia/data.dart';
import 'package:coramdeo/app/livros/data.dart';
import 'package:coramdeo/app/search/model.dart';
import 'package:coramdeo/utils/base_provider.dart';
import 'package:coramdeo/utils/constants.dart';
import 'package:flutter/foundation.dart';

class SearchProvider extends BaseProvider {
  static const int minQueryLength = 3;

  List<SearchResult> _results = [];
  String _lastQuery = '';
  int _searchGeneration = 0;

  List<SearchResult> get results => List.unmodifiable(_results);
  String get lastQuery => _lastQuery;
  bool get hasSearched => _lastQuery.length >= minQueryLength;

  final Biblia _bibleDb = Biblia();

  final List<String> _bookNames = const [
    'caminho',
    'sulco',
    'forja',
    'amigos_de_deus',
    'e_cristo_que_passa',
    'santo_rosario_livro',
    'via_sacra_livro',
  ];

  Map<String, String> get prayers => Map.unmodifiable(_prayers);

  // Mapa de orações (rota -> título) em ordem alfabética (espelha OracoesPage).
  final Map<String, String> _prayers = const {
    'adoracao-e-bencao-com-o-santissimo':
        'Adoração e Bênção com o Santíssimo',
    'adoro-te-devote': 'Adoro Te Devote',
    'angelus-regina-caeli': 'Angelus/Regina Cæli',
    'comentario-do-evangelho-do-dia': 'Comentário do Evangelho do dia',
    'credo-atanasiano': 'Credo Atanasiano',
    'credo': 'Credo Niceno-Constantinopolitano',
    'estampa-josemaria': 'Estampa de São Josemaría',
    'exame-de-consciencia-oracao': 'Exame de Consciência',
    'gratias-tibi-ago': 'Gratias tibi ago',
    'lembrai-vos': 'Lembrai-Vos',
    'falar-com-deus': 'Meditação Diária do Falar com Deus',
    'oferecimento-de-obras': 'Oferecimento de Obras',
    'preces': 'Preces',
    'responso': 'Responso',
    'salmo-2': 'Salmo 2',
    'santo-rosario': 'Santo Rosário',
    'te-deum': 'Te Deum',
    'visita-ao-santissimo': 'Visita ao Santíssimo',
  };

  Future<void> search(String query) async {
    final trimmed = query.trim();
    final generation = ++_searchGeneration;
    _lastQuery = trimmed;

    if (trimmed.length < minQueryLength) {
      _results = [];
      setLoading(false);
      return;
    }

    setLoading(true);
    _results = [];

    // Executa as buscas em paralelo sem compartilhar lista mutável.
    final groups = await Future.wait<List<SearchResult>>([
      _searchPrayers(trimmed),
      _searchBible(trimmed),
      _searchBooks(trimmed),
    ]);

    if (generation != _searchGeneration) return;

    _results = [for (final group in groups) ...group];
    setLoading(false);
  }

  void clear() {
    ++_searchGeneration;
    _lastQuery = '';
    _results = [];
    setLoading(false);
  }

  Future<List<SearchResult>> _searchBible(String query) async {
    final found = <SearchResult>[];
    try {
      final prefs = await BaseProvider.getPrefs();
      final version =
          prefs.getString(AppConstants.bibleVersionKey) ??
          AppConstants.defaultBibleVersion;

      _bibleDb.setVersion(version);
      final db = await _bibleDb.initDb();
      final List<Map<String, dynamic>> maps = await db.rawQuery(
        'SELECT book, chapter, verse_id, verse, book_id, testament '
        'FROM bible WHERE verse LIKE ? OR book LIKE ? LIMIT 20',
        ['%$query%', '%$query%'],
      );

      for (final map in maps) {
        final bookId = (map['book_id'] as num?)?.toInt() ?? 1;
        found.add(
          SearchResult(
            title: "${map['book']} ${map['chapter']}:${map['verse_id']}",
            subtitle: map['verse'].toString(),
            type: SearchResultType.biblia,
            data: {
              'book': map['book'],
              'chapter': map['chapter'],
              'verse_id': map['verse_id'],
              'testament': map['testament'] ?? (bookId <= 46 ? 'Old' : 'New'),
            },
          ),
        );
      }
    } catch (e) {
      debugPrint('Error searching Bible: $e');
    }
    return found;
  }

  Future<List<SearchResult>> _searchBooks(String query) async {
    final found = <SearchResult>[];
    for (final bookName in _bookNames) {
      try {
        final bookDb = Livros(bookName: bookName);
        final db = await bookDb.initDb();
        final displayTitle = formatBookName(bookName);

        final List<Map<String, dynamic>> maps = await db.rawQuery(
          'SELECT content_id, content FROM book WHERE content LIKE ? LIMIT 5',
          ['%$query%'],
        );

        for (final map in maps) {
          var snippet = map['content']
              .toString()
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
          if (snippet.length > 110) {
            snippet = '${snippet.substring(0, 110).trimRight()}...';
          }

          found.add(
            SearchResult(
              title: "$displayTitle - Ponto ${map['content_id']}",
              subtitle: snippet,
              type: SearchResultType.livro,
              data: {
                'bookName': bookName,
                'contentId': map['content_id'],
                'title': displayTitle,
              },
            ),
          );
        }
      } catch (e) {
        debugPrint('Error searching book $bookName: $e');
      }
    }
    return found;
  }

  Future<List<SearchResult>> _searchPrayers(String query) async {
    final normalizedQuery = normalizeForSearch(query);
    final found = <SearchResult>[];

    _prayers.forEach((route, title) {
      if (normalizeForSearch(title).contains(normalizedQuery)) {
        found.add(
          SearchResult(
            title: title,
            subtitle: 'Oração',
            type: SearchResultType.oracao,
            data: {'route': route},
          ),
        );
      }
    });
    return found;
  }

  /// Normaliza acentos e caixa alta para melhorar buscas em português.
  @visibleForTesting
  static String normalizeForSearch(String input) {
    const replacements = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ã': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'õ': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
      'æ': 'ae',
    };

    final buffer = StringBuffer();
    for (final rune in input.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      buffer.write(replacements[char] ?? char);
    }
    return buffer.toString();
  }

  @visibleForTesting
  static String formatBookName(String name) {
    switch (name) {
      case 'caminho':
        return 'Caminho';
      case 'sulco':
        return 'Sulco';
      case 'forja':
        return 'Forja';
      case 'amigos_de_deus':
        return 'Amigos de Deus';
      case 'e_cristo_que_passa':
        return 'É Cristo que passa';
      case 'santo_rosario_livro':
        return 'Santo Rosário';
      case 'via_sacra_livro':
        return 'Via Sacra';
      default:
        return name;
    }
  }

  @visibleForTesting
  void setResultsForTesting({
    required List<SearchResult> results,
    String query = '',
  }) {
    ++_searchGeneration;
    _lastQuery = query.trim();
    _results = List<SearchResult>.from(results);
    setLoading(false);
  }
}
