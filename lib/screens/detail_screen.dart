import 'package:material_ui/material_ui.dart';

import '../models/reference_item.dart';
import '../theme/obsidian_theme.dart';
import '../theme/theme_controller.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.item});

  final ReferenceItem item;

  @override
  Widget build(BuildContext context) {
    final palette = ObsidianPalette.of(context);
    final tag = '#${item.category.toLowerCase().replaceAll(' ', '-')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: <Widget>[
          const ThemeToggle(),
          const Icon(Icons.bookmark_border, size: 19),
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
                    'Справочник / ${item.category}',
                    style: TextStyle(color: palette.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    item.title,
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
                        'Заметка №${item.id}',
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
                      item.description,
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
                  _MetaRow(label: 'Категория', value: item.category),
                  const SizedBox(height: 8),
                  _MetaRow(label: 'Идентификатор', value: '${item.id}'),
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
