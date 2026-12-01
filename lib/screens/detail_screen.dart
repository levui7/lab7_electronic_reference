import 'package:material_ui/material_ui.dart';

import '../models/reference_item.dart';
import '../repositories/reference_repository.dart';
import '../theme/obsidian_theme.dart';
import '../theme/theme_controller.dart';
import 'editor_screen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.item, required this.repository});

  static const Key favoriteButtonKey = Key('detail-favorite-button');

  final ReferenceItem item;
  final ReferenceRepository repository;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late ReferenceItem _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  void _toggleFavorite() {
    setState(() {
      _item = widget.repository.toggleFavorite(_item.id);
    });
  }

  Future<void> _openEditor() async {
    final saved = await Navigator.of(context).push<ReferenceItem>(
      MaterialPageRoute<ReferenceItem>(
        builder: (_) =>
            ArticleEditorScreen(repository: widget.repository, item: _item),
      ),
    );
    if (saved != null && context.mounted) {
      setState(() {
        _item = saved;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ObsidianPalette.of(context);
    final tag = '#${_item.category.toLowerCase().replaceAll(' ', '-')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(_item.title),
        actions: <Widget>[
          const ThemeToggle(),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Редактировать',
            onPressed: _openEditor,
          ),
          IconButton(
            key: DetailScreen.favoriteButtonKey,
            icon: Icon(
              _item.isFavorite ? Icons.bookmark : Icons.bookmark_border,
            ),
            color: _item.isFavorite ? palette.accent : null,
            tooltip: _item.isFavorite
                ? 'Убрать из избранного'
                : 'Добавить в избранное',
            onPressed: _toggleFavorite,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Справочник / ${_item.category}',
                    style: TextStyle(color: palette.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _item.title,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accentSoft,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: palette.border),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            color: palette.accentText,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Заметка №${_item.id}',
                        style: TextStyle(color: palette.muted, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Divider(height: 1),
                  const SizedBox(height: 28),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(6),
                        bottomRight: Radius.circular(6),
                      ),
                      border: Border(
                        left: BorderSide(color: palette.accent, width: 3),
                      ),
                    ),
                    child: Text(
                      _item.description,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 17,
                        height: 1.7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text(
                    'О ЗАМЕТКЕ',
                    style: TextStyle(
                      color: palette.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _MetaRow(label: 'Категория', value: _item.category),
                  const SizedBox(height: 8),
                  _MetaRow(label: 'Идентификатор', value: '${_item.id}'),
                  const SizedBox(height: 8),
                  _MetaRow(label: 'Хранилище', value: 'Локальное'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = ObsidianPalette.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: TextStyle(color: palette.muted, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: palette.text, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
