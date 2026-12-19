import 'package:coramdeo/app/oracoes/catalog.dart';
import 'package:coramdeo/app/oracoes/provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OracoesPage extends StatelessWidget {
  const OracoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OracoesProvider>(
      create: (_) => OracoesProvider(),
      child: const _OracoesView(),
    );
  }
}

class _OracoesView extends StatefulWidget {
  const _OracoesView();

  @override
  State<_OracoesView> createState() => _OracoesViewState();
}

class _OracoesViewState extends State<_OracoesView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _syncedSavedTab = false;
  bool _favoritesExpanded = true;
  final Set<String> _expandedCategories = {
    OracoesCatalog.categories.first.id,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    context.read<OracoesProvider>().setSelectedTabIndex(_tabController.index);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _toggleCategory(String categoryId) {
    setState(() {
      if (!_expandedCategories.remove(categoryId)) {
        _expandedCategories.add(categoryId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OracoesProvider>(
      builder: (context, provider, _) {
        if (!_syncedSavedTab && provider.preferencesLoaded) {
          _syncedSavedTab = true;
          final savedTab = provider.selectedTabIndex;
          if (savedTab != _tabController.index) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && savedTab != _tabController.index) {
                _tabController.index = savedTab;
              }
            });
          }
        }

        final colorScheme = Theme.of(context).colorScheme;
        final favorites = OracoesCatalog.favoritesFromRoutes(provider.favoritas);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Orações', style: TextStyle(fontSize: 20)),
          ),
          bottomNavigationBar: SafeArea(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(
                    text: 'Todas',
                    icon: Icon(Icons.format_list_bulleted),
                  ),
                  Tab(
                    text: 'Categorias',
                    icon: Icon(Icons.category_outlined),
                  ),
                ],
              ),
            ),
          ),
          body: SafeArea(
            child: TabBarView(
              controller: _tabController,
              children: [
                _AllPrayersTab(
                  favorites: favorites,
                  favoritesExpanded: _favoritesExpanded,
                  onToggleFavorites: () {
                    setState(() {
                      _favoritesExpanded = !_favoritesExpanded;
                    });
                  },
                  provider: provider,
                ),
                _CategoriesTab(
                  expandedCategories: _expandedCategories,
                  onToggleCategory: _toggleCategory,
                  provider: provider,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AllPrayersTab extends StatelessWidget {
  const _AllPrayersTab({
    required this.favorites,
    required this.favoritesExpanded,
    required this.onToggleFavorites,
    required this.provider,
  });

  final List<PrayerCatalogEntry> favorites;
  final bool favoritesExpanded;
  final VoidCallback onToggleFavorites;
  final OracoesProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const allEntries = OracoesCatalog.entries;

    return CustomScrollView(
      key: const PageStorageKey<String>('oracoes_tab_todas'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          sliver: SliverToBoxAdapter(
            child: _ExpandableSectionCard(
              title: 'Favoritas',
              subtitle: favorites.isEmpty
                  ? 'Nenhuma oração favoritada ainda'
                  : 'Acesso rápido às suas orações',
              icon: Icons.star_rounded,
              iconColor: colorScheme.onPrimaryContainer,
              iconBackground: colorScheme.primaryContainer,
              count: favorites.length,
              isExpanded: favoritesExpanded,
              onToggle: onToggleFavorites,
              childBuilder: () {
                if (favorites.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Text(
                      'Toque na estrela ao lado de uma oração para mantê-la sempre à mão.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (int i = 0; i < favorites.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      _PrayerListTile(
                        entry: favorites[i],
                        isFavorite: true,
                        onToggleFavorite: () =>
                            provider.toggleFavorita(favorites[i].route),
                      ),
                    ],
                    const SizedBox(height: 6),
                  ],
                );
              },
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Text(
                  'Todas as orações',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                _CountBadge(count: allEntries.length),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.builder(
            itemCount: allEntries.length,
            itemBuilder: (context, index) {
              final entry = allEntries[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == allEntries.length - 1 ? 0 : 6,
                ),
                child: Material(
                  color: colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _PrayerListTile(
                    entry: entry,
                    isFavorite: provider.isFavorite(entry.route),
                    onToggleFavorite: () =>
                        provider.toggleFavorita(entry.route),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoriesTab extends StatelessWidget {
  const _CategoriesTab({
    required this.expandedCategories,
    required this.onToggleCategory,
    required this.provider,
  });

  final Set<String> expandedCategories;
  final ValueChanged<String> onToggleCategory;
  final OracoesProvider provider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const categories = OracoesCatalog.categories;

    return ListView.builder(
      key: const PageStorageKey<String>('oracoes_tab_categorias'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final entries = OracoesCatalog.entriesForCategory(category.id);
        final isExpanded = expandedCategories.contains(category.id);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ExpandableSectionCard(
            title: category.title,
            subtitle: category.description,
            icon: category.icon,
            iconColor: colorScheme.onPrimaryContainer,
            iconBackground: colorScheme.primaryContainer,
            count: entries.length,
            isExpanded: isExpanded,
            onToggle: () => onToggleCategory(category.id),
            // Lazy loading: as linhas só são criadas quando o cartão é expandido.
            childBuilder: () => Column(
              children: [
                for (int i = 0; i < entries.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  _PrayerListTile(
                    entry: entries[i],
                    isFavorite: provider.isFavorite(entries[i].route),
                    onToggleFavorite: () =>
                        provider.toggleFavorita(entries[i].route),
                  ),
                ],
                const SizedBox(height: 6),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ExpandableSectionCard extends StatelessWidget {
  const _ExpandableSectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.count,
    required this.isExpanded,
    required this.onToggle,
    required this.childBuilder,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final int count;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Widget Function() childBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 22, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _CountBadge(count: count),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(
              height: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.35),
            ),
            childBuilder(),
          ],
        ],
      ),
    );
  }
}

class _PrayerListTile extends StatelessWidget {
  const _PrayerListTile({
    required this.entry,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final PrayerCatalogEntry entry;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 6),
      title: Text(
        entry.title,
        style: const TextStyle(fontSize: 16.0),
      ),
      leading: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: colorScheme.onSurfaceVariant,
      ),
      trailing: IconButton(
        tooltip: isFavorite
            ? 'Remover dos favoritos'
            : 'Adicionar aos favoritos',
        onPressed: onToggleFavorite,
        icon: isFavorite
            ? Icon(Icons.star_rounded, color: colorScheme.primary)
            : Icon(
                Icons.star_border_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
      ),
      onTap: () => Navigator.pushNamed(context, '/${entry.route}'),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
