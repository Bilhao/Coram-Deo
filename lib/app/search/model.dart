/// Tipos suportados pela busca global do Coram Deo.
class SearchResultType {
  SearchResultType._();

  static const String biblia = 'Bíblia';
  static const String livro = 'Livro';
  static const String oracao = 'Oração';
}

/// Resultado unificado exibido na tela de busca global.
class SearchResult {
  final String title;
  final String subtitle;
  final String type;
  final Map<String, dynamic> data;

  const SearchResult({
    required this.title,
    required this.subtitle,
    required this.type,
    required this.data,
  });
}
