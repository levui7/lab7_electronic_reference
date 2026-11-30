import 'package:material_ui/material_ui.dart';

import '../models/reference_item.dart';
import '../repositories/reference_repository.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final ReferenceRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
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

  List<ReferenceItem> get _items =>
      widget.repository.filter(category: _selectedCategory, query: _query);

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final categories = <String>[
      ReferenceRepository.allCategories,
      ...widget.repository.getCategories(),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Электронный справочник')),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: <Widget>[
                  DropdownButton<String>(
                    value: _selectedCategory,
                    items: <DropdownMenuItem<String>>[
                      for (final category in categories)
                        DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _selectedCategory = value;
                      });
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: onSearchChanged,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Поиск по справочнику',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('Ничего не найдено'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          child: ListTile(
                            title: Text(item.title),
                            subtitle: Text(
                              '${item.category}\n${item.description}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => DetailScreen(item: item),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
