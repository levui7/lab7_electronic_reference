import 'package:material_ui/material_ui.dart';

import 'data/reference_data.dart';
import 'repositories/reference_repository.dart';
import 'screens/home_screen.dart';
import 'theme/obsidian_theme.dart';
import 'theme/theme_controller.dart';

void main() {
  runApp(const ReferenceApp());
}

class ReferenceApp extends StatefulWidget {
  const ReferenceApp({super.key});

  @override
  State<ReferenceApp> createState() => _ReferenceAppState();
}

class _ReferenceAppState extends State<ReferenceApp> {
  final ThemeController _themeController = ThemeController();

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
            home: HomeScreen(repository: ReferenceRepository(kReferenceItems)),
          ),
        );
      },
    );
  }
}
