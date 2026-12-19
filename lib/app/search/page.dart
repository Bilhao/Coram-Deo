import 'dart:async';

import 'package:coramdeo/app/biblia/provider.dart';
import 'package:coramdeo/app/livros/point_book_reading_page.dart';
import 'package:coramdeo/app/search/model.dart';
import 'package:coramdeo/app/search/provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GlobalSearchPage extends StatefulWidget {
  final SearchProvider? searchProvider;

  const GlobalSearchPage({super.key, @visibleForTesting this.searchProvider});

  @override
  State<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends State<GlobalSearchPage> {
  static const Duration _debounceDuration = Duration(milliseconds: 250);
  static const List<String> _suggestions = [
    'Rosário',
    'Salmos',
    'Caminho',
    'Evangelho',
    'Amor',
    'Paz',
  ];

  final TextEditingController _searchController = TextEditingController();
  late final SearchProvider _provider;
  late final bool _ownsProvider;
  Timer? _debounceTimer;
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.searchProvider == null;
    _provider = widget.searchProvider ?? SearchProvider();
    _searchController.text = _provider.lastQuery;
    _searchController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.removeListener(_onTextChanged);
    _searchController.dispose();
    if (_ownsProvider) {
      _provider.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _scheduleSearch(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _selectedType = null;
      _provider.clear();
      return;
    }
    _debounceTimer = Timer(_debounceDuration, () {
      _provider.search(trimmed);
    });
  }

  void _submitSearch(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _selectedType = null;
      _provider.clear();
      return;
    }
    _provider.search(trimmed);
  }

  void _applySuggestion(String term) {
    _searchController.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    _selectedType = null;
    _submitSearch(term);
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _searchController.clear();
    _selectedType = null;
    _provider.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider<SearchProvider>.value(
      value: _provider,
      child: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          final allResults = provider.results;
          final availableTypes = _extractAvailableTypes(allResults);
          final activeType = availableTypes.contains(_selectedType)
              ? _selectedType
              : null;
          final filteredResults = activeType == null
              ? allResults
              : allResults.where((r) => r.type == activeType).toList();

          return Scaffold(
            appBar: AppBar(
              titleSpacing: Navigator.canPop(context) ? 0 : 16,
              title: TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: TextStyle(color: colorScheme.onSurface, fontSize: 17),
                cursorColor: colorScheme.primary,
                decoration: InputDecoration(
                  hintText: 'Buscar no Coram Deo...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
                onChanged: _scheduleSearch,
                onSubmitted: _submitSearch,
              ),
              actions: [
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Limpar busca',
                    onPressed: _clearSearch,
                  ),
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  tooltip: 'Pesquisar',
                  onPressed: () => _submitSearch(_searchController.text),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
            body: SafeArea(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : !provider.hasSearched
                  ? _buildInitialState(context)
                  : allResults.isEmpty
                  ? _buildEmptyResults(context, provider.lastQuery)
                  : _buildResultsList(
                      context,
                      allResults: allResults,
                      filteredResults: filteredResults,
                      availableTypes: availableTypes,
                      activeType: activeType,
                    ),
            ),
          );
        },
      ),
    );
  }

  List<String> _extractAvailableTypes(List<SearchResult> results) {
    const order = [
      SearchResultType.oracao,
      SearchResultType.biblia,
      SearchResultType.livro,
    ];
    return order.where((type) => results.any((r) => r.type == type)).toList();
  }

  Widget _buildInitialState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 30,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'O que você quer ler ou rezar?',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Digite ao menos ${SearchProvider.minQueryLength} letras · Bíblia, livros e orações',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _suggestions
                  .map(
                    (term) => ActionChip(
                      label: Text(term),
                      avatar: Icon(
                        Icons.search_rounded,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                      onPressed: () => _applySuggestion(term),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyResults(BuildContext context, String query) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 48,
              color: colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              'Nada encontrado para "$query"',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tente outra palavra ou sem acentos.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList(
    BuildContext context, {
    required List<SearchResult> allResults,
    required List<SearchResult> filteredResults,
    required List<String> availableTypes,
    required String? activeType,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final count = filteredResults.length;
    final countLabel = count == 1 ? '1 resultado' : '$count resultados';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (availableTypes.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                FilterChip(
                  visualDensity: VisualDensity.compact,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  label: Text('Todos (${allResults.length})'),
                  selected: activeType == null,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                for (final type in availableTypes) ...[
                  const SizedBox(width: 6),
                  FilterChip(
                    visualDensity: VisualDensity.compact,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    label: Text(
                      '${_pluralLabelForType(type)} (${allResults.where((r) => r.type == type).length})',
                    ),
                    selected: activeType == type,
                    onSelected: (_) => setState(() {
                      _selectedType = activeType == type ? null : type;
                    }),
                  ),
                ],
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Text(
            countLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: filteredResults.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              indent: 72,
              endIndent: 16,
              color: colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
            itemBuilder: (context, index) =>
                _buildResultTile(context, filteredResults[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildResultTile(BuildContext context, SearchResult result) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final badgeColors = _badgeColorsForType(colorScheme, result.type);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: badgeColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          _getIconForType(result.type),
          size: 20,
          color: badgeColors.foreground,
        ),
      ),
      title: Text(
        result.title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          result.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: colorScheme.outline,
      ),
      onTap: () => _handleNavigation(context, result),
    );
  }

  ({Color background, Color foreground}) _badgeColorsForType(
    ColorScheme colorScheme,
    String type,
  ) {
    switch (type) {
      case SearchResultType.biblia:
        return (
          background: colorScheme.primaryContainer,
          foreground: colorScheme.onPrimaryContainer,
        );
      case SearchResultType.livro:
        return (
          background: colorScheme.secondaryContainer,
          foreground: colorScheme.onSecondaryContainer,
        );
      case SearchResultType.oracao:
      default:
        return (
          background: colorScheme.tertiaryContainer,
          foreground: colorScheme.onTertiaryContainer,
        );
    }
  }

  String _pluralLabelForType(String type) {
    switch (type) {
      case SearchResultType.biblia:
        return 'Bíblia';
      case SearchResultType.livro:
        return 'Livros';
      case SearchResultType.oracao:
        return 'Orações';
      default:
        return type;
    }
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case SearchResultType.biblia:
        return Icons.menu_book_rounded;
      case SearchResultType.livro:
        return Icons.auto_stories_rounded;
      case SearchResultType.oracao:
      default:
        return Icons.volunteer_activism_rounded;
    }
  }

  Future<void> _handleNavigation(
    BuildContext context,
    SearchResult result,
  ) async {
    final data = result.data;

    if (result.type == SearchResultType.biblia) {
      final bibleProvider = Provider.of<BibleProvider>(context, listen: false);
      await bibleProvider.updateValues(
        testament: data['testament']?.toString() ?? 'New',
        book: data['book'].toString(),
        chapter: (data['chapter'] as num).toInt(),
      );
      if (!context.mounted) return;
      Navigator.pushNamed(context, '/biblia-page-2');
    } else if (result.type == SearchResultType.livro) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookReadingPage(
            bookName: data['bookName'].toString(),
            points: [(data['contentId'] as num).toInt()],
            title: data['title'].toString(),
          ),
        ),
      );
    } else if (result.type == SearchResultType.oracao) {
      Navigator.pushNamed(context, '/${data['route']}');
    }
  }
}
