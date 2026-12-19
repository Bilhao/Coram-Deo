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
///
/// A divisão adapta as seções tradicionais do devocionário móvel (orações
/// comuns, Trindade, adoração eucarística/Missa, Nossa Senhora, salmos e
/// defuntos/estampas) ao acervo atual do Coram Deo, com nomes objetivos.
class OracoesCatalog {
  OracoesCatalog._();

  static const List<PrayerCategory> categories = [
    PrayerCategory(
      id: 'oracoes_diarias',
      title: 'Orações Diárias',
      description: 'Oferecimento, exame e preces',
      icon: Icons.wb_sunny_outlined,
    ),
    PrayerCategory(
      id: 'eucaristia_missa',
      title: 'Eucaristia e Missa',
      description: 'Adoração, visita e ação de graças',
      icon: Icons.church_outlined,
    ),
    PrayerCategory(
      id: 'nossa_senhora',
      title: 'Nossa Senhora',
      description: 'Rosário, Angelus e súplicas',
      icon: Icons.spa_outlined,
    ),
    PrayerCategory(
      id: 'trindade_fe',
      title: 'Trindade e Fé',
      description: 'Credos e louvor solene',
      icon: Icons.change_history_outlined,
    ),
    PrayerCategory(
      id: 'palavra_meditacao',
      title: 'Palavra e Meditação',
      description: 'Evangelho, meditação e salmo',
      icon: Icons.menu_book_outlined,
    ),
    PrayerCategory(
      id: 'intercessao_defuntos',
      title: 'Intercessão e Defuntos',
      description: 'Estampas e sufrágios',
      icon: Icons.volunteer_activism_outlined,
    ),
  ];

  /// Entradas em ordem alfabética rigorosa (normalizada sem acentos).
  static const List<PrayerCatalogEntry> entries = [
    PrayerCatalogEntry(
      route: 'adoracao-e-bencao-com-o-santissimo',
      title: 'Adoração e Bênção com o Santíssimo',
      categoryId: 'eucaristia_missa',
    ),
    PrayerCatalogEntry(
      route: 'adoro-te-devote',
      title: 'Adoro Te Devote',
      categoryId: 'eucaristia_missa',
    ),
    PrayerCatalogEntry(
      route: 'angelus-regina-caeli',
      title: 'Angelus/Regina Cæli',
      categoryId: 'nossa_senhora',
    ),
    PrayerCatalogEntry(
      route: 'comentario-do-evangelho-do-dia',
      title: 'Comentário do Evangelho do dia',
      categoryId: 'palavra_meditacao',
    ),
    PrayerCatalogEntry(
      route: 'credo-atanasiano',
      title: 'Credo Atanasiano',
      categoryId: 'trindade_fe',
    ),
    PrayerCatalogEntry(
      route: 'credo',
      title: 'Credo Niceno-Constantinopolitano',
      categoryId: 'trindade_fe',
    ),
    PrayerCatalogEntry(
      route: 'estampa-josemaria',
      title: 'Estampa de São Josemaría',
      categoryId: 'intercessao_defuntos',
    ),
    PrayerCatalogEntry(
      route: 'exame-de-consciencia-oracao',
      title: 'Exame de Consciência',
      categoryId: 'oracoes_diarias',
    ),
    PrayerCatalogEntry(
      route: 'gratias-tibi-ago',
      title: 'Gratias tibi ago',
      categoryId: 'eucaristia_missa',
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
      categoryId: 'oracoes_diarias',
    ),
    PrayerCatalogEntry(
      route: 'preces',
      title: 'Preces',
      categoryId: 'oracoes_diarias',
    ),
    PrayerCatalogEntry(
      route: 'responso',
      title: 'Responso',
      categoryId: 'intercessao_defuntos',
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
      categoryId: 'trindade_fe',
    ),
    PrayerCatalogEntry(
      route: 'visita-ao-santissimo',
      title: 'Visita ao Santíssimo',
      categoryId: 'eucaristia_missa',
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
