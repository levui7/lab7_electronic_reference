import 'package:material_ui/material_ui.dart';

import '../models/reference_item.dart';
import '../repositories/reference_repository.dart';
import '../theme/obsidian_theme.dart';

class ArticleEditorScreen extends StatefulWidget {
  const ArticleEditorScreen({super.key, required this.repository, this.item});

  static const Key titleFieldKey = Key('article-editor-title');
  static const Key categoryFieldKey = Key('article-editor-category');
  static const Key descriptionFieldKey = Key('article-editor-description');
  static const Key saveButtonKey = Key('article-editor-save');

  final ReferenceRepository repository;
  final ReferenceItem? item;

  @override
  State<ArticleEditorScreen> createState() => _ArticleEditorScreenState();
}

class _ArticleEditorScreenState extends State<ArticleEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _titleError;
  String? _categoryError;
  String? _descriptionError;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.item?.title ?? '';
    _categoryController.text = widget.item?.category ?? '';
    _descriptionController.text = widget.item?.description ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _cancel() {
    Navigator.of(context).pop<void>();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final category = _categoryController.text.trim();
    final description = _descriptionController.text.trim();

    setState(() {
      _titleError = title.isEmpty ? 'Введите название статьи' : null;
      _categoryError = category.isEmpty ? 'Укажите категорию' : null;
      _descriptionError = description.isEmpty ? 'Добавьте текст статьи' : null;
    });

    if (_titleError != null ||
        _categoryError != null ||
        _descriptionError != null) {
      return;
    }

    final ReferenceItem item;
    if (_isEditing) {
      item = widget.item!.copyWith(
        title: title,
        category: category,
        description: description,
      );
      widget.repository.updateItem(item);
    } else {
      item = ReferenceItem(
        id: widget.repository.nextId(),
        title: title,
        category: category,
        description: description,
      );
      widget.repository.addItem(item);
    }

    await widget.repository.pendingSave;
    if (mounted) {
      Navigator.of(context).pop<ReferenceItem>(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ObsidianPalette.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редактирование статьи' : 'Новая статья'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Отмена',
            onPressed: _cancel,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Справочник / ${widget.item?.category ?? 'Новая статья'}',
                    style: TextStyle(color: palette.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _isEditing ? 'Редактировать заметку' : 'Создать заметку',
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Название, категория и текст доступны для изменения.',
                    style: TextStyle(color: palette.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    key: ArticleEditorScreen.titleFieldKey,
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'Название',
                      hintText: 'Например, Фотосинтез',
                      errorText: _titleError,
                      prefixIcon: const Icon(Icons.title_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: ArticleEditorScreen.categoryFieldKey,
                    controller: _categoryController,
                    decoration: InputDecoration(
                      labelText: 'Категория',
                      hintText: 'Например, Биология',
                      errorText: _categoryError,
                      prefixIcon: const Icon(Icons.label_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: ArticleEditorScreen.descriptionFieldKey,
                    controller: _descriptionController,
                    minLines: 6,
                    maxLines: 10,
                    decoration: InputDecoration(
                      labelText: 'Текст статьи',
                      hintText: 'Краткое описание или полный текст заметки',
                      errorText: _descriptionError,
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      FilledButton.icon(
                        key: ArticleEditorScreen.saveButtonKey,
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: const Text('Сохранить'),
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: _cancel,
                        child: const Text('Отмена'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
