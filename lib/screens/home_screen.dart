import 'package:material_ui/material_ui.dart';

import '../models/reference_item.dart';
import '../repositories/reference_repository.dart';
import '../theme/obsidian_theme.dart';
import '../theme/theme_controller.dart';
import 'detail_screen.dart';
import 'editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  static const Key favoritesButtonKey = Key('home-favorites-button');

  final ReferenceRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _query = '';
  String _selectedCategory = ReferenceRepository.allCategories;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void onSearchChanged(String value) {
    setState(() {
      _query = value;
    });
  }

  List<ReferenceItem> get _items {
    if (_selectedCategory == ReferenceRepository.favoritesCategory) {
      return widget.repository.filter(query: _query, favoritesOnly: true);
    }
    return widget.repository.filter(category: _selectedCategory, query: _query);
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  void _toggleFavoritesView() {
    setState(() {
      _selectedCategory =
          _selectedCategory == ReferenceRepository.favoritesCategory
          ? ReferenceRepository.allCategories
          : ReferenceRepository.favoritesCategory;
    });
  }

  Future<void> _openItem(ReferenceItem item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(item: item, repository: widget.repository),
      ),
    );
    if (context.mounted) {
      setState(() {});
    }
  }

  Future<void> _openEditor({ReferenceItem? item}) async {
    final saved = await Navigator.of(context).push<ReferenceItem>(
      MaterialPageRoute<ReferenceItem>(
        builder: (_) =>
            ArticleEditorScreen(repository: widget.repository, item: item),
      ),
    );
    if (saved != null && context.mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ObsidianPalette.of(context);
    final items = _items;
    final categories = <String>[
      ReferenceRepository.allCategories,
      ReferenceRepository.favoritesCategory,
      ...widget.repository.getCategories(),
    ];
    final wide = MediaQuery.of(context).size.width >= 760;
    final favoritesSelected =
        _selectedCategory == ReferenceRepository.favoritesCategory;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: wide
            ? null
            : IconButton(
                icon: const Icon(Icons.menu),
                tooltip: 'Категории',
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
        title: const Text('Electronic Reference'),
        actions: <Widget>[
          IconButton(
            key: HomeScreen.favoritesButtonKey,
            icon: Icon(
              favoritesSelected ? Icons.bookmark : Icons.bookmark_border,
            ),
            color: favoritesSelected ? palette.accent : null,
            tooltip: favoritesSelected ? 'Показать все статьи' : 'Избранное',
            onPressed: _toggleFavoritesView,
          ),
          const ThemeToggle(),
          IconButton(
            icon: const Icon(Icons.add_outlined),
            tooltip: 'Новая статья',
            onPressed: () => _openEditor(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: wide
          ? null
          : Drawer(
              child: _CategorySidebar(
                repository: widget.repository,
                selectedCategory: _selectedCategory,
                onCategorySelected: _selectCategory,
              ),
            ),
      body: SafeArea(
        child: Row(
          children: <Widget>[
            if (wide)
              SizedBox(
                width: 240,
                child: _CategorySidebar(
                  repository: widget.repository,
                  selectedCategory: _selectedCategory,
                  onCategorySelected: _selectCategory,
                ),
              ),
            if (wide) const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: <Widget>[
                        Container(
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: palette.border),
                          ),
                          child: DropdownButton<String>(
                            value: _selectedCategory,
                            isDense: true,
                            underline: const SizedBox.shrink(),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                            ),
                            style: TextStyle(color: palette.text, fontSize: 13),
                            items: <DropdownMenuItem<String>>[
                              for (final category in categories)
                                DropdownMenuItem<String>(
                                  value: category,
                                  child: Text(category),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                _selectCategory(value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: onSearchChanged,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search, size: 18),
                              hintText: 'Поиск по заметкам',
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.close, size: 16),
                                      tooltip: 'Очистить поиск',
                                      onPressed: () {
                                        _searchController.clear();
                                        onSearchChanged('');
                                      },
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: palette.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _selectedCategory == ReferenceRepository.allCategories
                              ? 'Все заметки'
                              : _selectedCategory ==
                                    ReferenceRepository.favoritesCategory
                              ? 'Избранные заметки'
                              : _selectedCategory,
                          style: TextStyle(
                            color: palette.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${items.length}',
                          style: TextStyle(color: palette.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: items.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  favoritesSelected
                                      ? Icons.bookmark_border
                                      : Icons.search_off_outlined,
                                  size: 34,
                                  color: palette.muted,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  favoritesSelected
                                      ? 'В избранном пока пусто'
                                      : 'Ничего не найдено',
                                  style: TextStyle(
                                    color: palette.text,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  favoritesSelected
                                      ? 'Откройте статью и нажмите на закладку'
                                      : 'Измените запрос или категорию',
                                  style: TextStyle(
                                    color: palette.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 16),
                            itemCount: items.length,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 1, indent: 44),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return ListTile(
                                hoverColor: palette.surfaceHover,
                                leading: Icon(
                                  Icons.article_outlined,
                                  size: 18,
                                  color: palette.accentText,
                                ),
                                title: Text(
                                  item.title,
                                  style: TextStyle(
                                    color: palette.text,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${item.category} · ${item.description}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.muted,
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    IconButton(
                                      icon: Icon(
                                        item.isFavorite
                                            ? Icons.bookmark
                                            : Icons.bookmark_border,
                                        size: 18,
                                        color: item.isFavorite
                                            ? palette.accent
                                            : palette.muted,
                                      ),
                                      tooltip: item.isFavorite
                                          ? 'Убрать из избранного'
                                          : 'В избранное',
                                      onPressed: () {
                                        setState(() {
                                          widget.repository.toggleFavorite(
                                            item.id,
                                          );
                                        });
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                        color: palette.muted,
                                      ),
                                      tooltip: 'Редактировать',
                                      onPressed: () => _openEditor(item: item),
                                    ),
                                  ],
                                ),
                                onTap: () => _openItem(item),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySidebar extends StatelessWidget {
  const _CategorySidebar({
    required this.repository,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final ReferenceRepository repository;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final palette = ObsidianPalette.of(context);
    final categories = <String>[
      ReferenceRepository.allCategories,
      ReferenceRepository.favoritesCategory,
      ...repository.getCategories(),
    ];

    return Container(
      color: palette.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.diamond_outlined,
                  size: 18,
                  color: palette.accentText,
                ),
                const SizedBox(width: 10),
                Text(
                  'ЗАМЕТКИ',
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'КАТЕГОРИИ',
              style: TextStyle(
                color: palette.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: <Widget>[
                  for (final category in categories)
                    _CategoryTile(
                      category: category,
                      icon: category == ReferenceRepository.favoritesCategory
                          ? Icons.bookmark_outline
                          : null,
                      selectedIcon:
                          category == ReferenceRepository.favoritesCategory
                          ? Icons.bookmark
                          : null,
                      count: category == ReferenceRepository.allCategories
                          ? repository.getItems().length
                          : category == ReferenceRepository.favoritesCategory
                          ? repository.getFavorites().length
                          : repository.filter(category: category).length,
                      selected: category == selectedCategory,
                      onTap: () => onCategorySelected(category),
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Text(
              '${repository.getItems().length} заметок в хранилище',
              style: TextStyle(color: palette.muted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.count,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedIcon,
  });

  final String category;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? selectedIcon;

  @override
  Widget build(BuildContext context) {
    final palette = ObsidianPalette.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              selected
                  ? selectedIcon ?? Icons.folder_open_outlined
                  : icon ?? Icons.folder_outlined,
              size: 16,
              color: selected ? palette.accentText : palette.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                category,
                style: TextStyle(
                  color: selected ? palette.accentText : palette.text,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            Text(
              '$count',
              style: TextStyle(color: palette.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
