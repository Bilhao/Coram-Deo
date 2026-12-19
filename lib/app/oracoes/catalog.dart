import 'package:flutter/material.dart';

/// Categoria temática do devocionário.
class PrayerCategory {
  final String id;
  final String title;
  final String description;
  final IconData icon;

  const PrayerCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });
}

/// Entrada individual de oração no catálogo unificado do app.
class PrayerCatalogEntry {
  final String route;
  final String title;
  final String categoryId;

  const PrayerCatalogEntry({
    required this.route,
    required this.title,
    required this.categoryId,
  });
}

/// Catálogo único de orações e categorias compartilhado entre Orações e Busca.
class OracoesCatalog {
  OracoesCatalog._();

  static const List<PrayerCategory> categories = [
    PrayerCategory(
      id: 'oracoes_do_dia',
      title: 'Orações do Dia',
      description: 'Oferecimento, orações diárias e ação de graças',
      icon: Icons.wb_sunny_outlined,
    ),
    PrayerCategory(
      id: 'eucaristia_adoracao',
      title: 'Eucaristia e Adoração',
      description: 'Hinos e orações diante do Santíssimo',
      icon: Icons.church_outlined,
    ),
    PrayerCategory(
      id: 'nossa_senhora',
      title: 'Nossa Senhora',
      description: 'Devoções marianas tradicionais',
      icon: Icons.spa_outlined,
    ),
    PrayerCategory(
      id: 'palavra_meditacao',
      title: 'Palavra e Meditação',
      description: 'Evangelho, meditação diária e Salmos',
      icon: Icons.menu_book_outlined,
    ),
    PrayerCategory(
      id: 'profissao_fe_louvor',
      title: 'Profissão de Fé e Louvor',
      description: 'Símbolos da fé e cânticos de louvor',
      icon: Icons.auto_stories_outlined,
    ),
    PrayerCategory(
      id: 'santos_intercessao',
      title: 'Santos e Intercessão',
      description: 'Orações de intercessão e súplica',
      icon: Icons.stars_outlined,
    ),
  ];

  /// Entradas em ordem alfabética rigorosa (normalizada sem acentos).
  static const List<PrayerCatalogEntry> entries = [
    PrayerCatalogEntry(
      route: 'adoracao-e-bencao-com-o-santissimo',
      title: 'Adoração e Bênção com o Santíssimo',
      categoryId: 'eucaristia_adoracao',
    ),
    PrayerCatalogEntry(
      route: 'adoro-te-devote',
      title: 'Adoro Te Devote',
      categoryId: 'eucaristia_adoracao',
    ),
    PrayerCatalogEntry(
      route: 'angelus-regina-caeli',
      title: 'Angelus/Regina Cæli',
      categoryId: 'oracoes_do_dia',
    ),
    PrayerCatalogEntry(
      route: 'comentario-do-evangelho-do-dia',
      title: 'Comentário do Evangelho do dia',
      categoryId: 'palavra_meditacao',
    ),
    PrayerCatalogEntry(
      route: 'credo-atanasiano',
      title: 'Credo Atanasiano',
      categoryId: 'profissao_fe_louvor',
    ),
    PrayerCatalogEntry(
      route: 'credo',
      title: 'Credo Niceno-Constantinopolitano',
      categoryId: 'profissao_fe_louvor',
    ),
    PrayerCatalogEntry(
      route: 'estampa-josemaria',
      title: 'Estampa de São Josemaría',
      categoryId: 'santos_intercessao',
    ),
    PrayerCatalogEntry(
      route: 'exame-de-consciencia-oracao',
      title: 'Exame de Consciência',
      categoryId: 'oracoes_do_dia',
    ),
    PrayerCatalogEntry(
      route: 'gratias-tibi-ago',
      title: 'Gratias tibi ago',
      categoryId: 'oracoes_do_dia',
    ),
    PrayerCatalogEntry(
      route: 'lembrai-vos',
      title: 'Lembrai-Vos',
      categoryId: 'nossa_senhora',
    ),
    PrayerCatalogEntry(
      route: 'falar-com-deus',
      title: 'Meditação Diária do Falar com Deus',
      categoryId: 'palavra_meditacao',
    ),
    PrayerCatalogEntry(
      route: 'oferecimento-de-obras',
      title: 'Oferecimento de Obras',
      categoryId: 'oracoes_do_dia',
    ),
    PrayerCatalogEntry(
      route: 'preces',
      title: 'Preces',
      categoryId: 'oracoes_do_dia',
    ),
    PrayerCatalogEntry(
      route: 'responso',
      title: 'Responso',
      categoryId: 'santos_intercessao',
    ),
    PrayerCatalogEntry(
      route: 'salmo-2',
      title: 'Salmo 2',
      categoryId: 'palavra_meditacao',
    ),
    PrayerCatalogEntry(
      route: 'santo-rosario',
      title: 'Santo Rosário',
      categoryId: 'nossa_senhora',
    ),
    PrayerCatalogEntry(
      route: 'te-deum',
      title: 'Te Deum',
      categoryId: 'profissao_fe_louvor',
    ),
    PrayerCatalogEntry(
      route: 'visita-ao-santissimo',
      title: 'Visita ao Santíssimo',
      categoryId: 'eucaristia_adoracao',
    ),
  ];

  /// Mapa imutável `rota -> título` preservando a ordem alfabética.
  static final Map<String, String> routeToName = Map.unmodifiable({
    for (final entry in entries) entry.route: entry.title,
  });

  static final Map<String, List<PrayerCatalogEntry>> _entriesByCategory = {
    for (final category in categories)
      category.id: List.unmodifiable(
        entries.where((entry) => entry.categoryId == category.id).toList(),
      ),
  };

  /// Retorna as orações pertencentes à categoria informada em ordem alfabética.
  static List<PrayerCatalogEntry> entriesForCategory(String categoryId) {
    return _entriesByCategory[categoryId] ?? const [];
  }

  /// Retorna apenas as entradas favoritas válidas em ordem alfabética.
  static List<PrayerCatalogEntry> favoritesFromRoutes(
    Iterable<String> favoriteRoutes,
  ) {
    final set = favoriteRoutes.toSet();
    return entries.where((entry) => set.contains(entry.route)).toList();
  }

  static String normalizeForSort(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[áàâãä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[íìîï]'), 'i')
        .replaceAll(RegExp(r'[óòôõö]'), 'o')
        .replaceAll(RegExp(r'[úùûü]'), 'u')
        .replaceAll(RegExp(r'[ç]'), 'c');
  }
}
