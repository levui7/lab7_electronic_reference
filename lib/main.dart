import 'package:material_ui/material_ui.dart';

import 'data/reference_data.dart';
import 'repositories/reference_repository.dart';
import 'screens/home_screen.dart';
import 'storage/notes_storage.dart';
import 'theme/obsidian_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = NotesStorage();
  final items = await storage.loadItems();
  final repository = ReferenceRepository(
    items,
    onItemsChanged: storage.saveItems,
  );

  runApp(ReferenceApp(repository: repository));
}

class ReferenceApp extends StatefulWidget {
  const ReferenceApp({super.key, this.repository});

  final ReferenceRepository? repository;

  @override
  State<ReferenceApp> createState() => _ReferenceAppState();
}

class _ReferenceAppState extends State<ReferenceApp> {
  final ThemeController _themeController = ThemeController();
  late final ReferenceRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ReferenceRepository(kReferenceItems);
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _themeController,
      builder: (context, mode, _) {
        return ThemeScope(
          controller: _themeController,
          child: MaterialApp(
            title: 'Электронный справочник',
            debugShowCheckedModeBanner: false,
            theme: ObsidianTheme.data(ObsidianPalette.light),
            darkTheme: ObsidianTheme.data(ObsidianPalette.dark),
            themeMode: mode,
            home: HomeScreen(repository: _repository),
          ),
        );
      },
    );
  }
}
