import 'package:material_ui/material_ui.dart';

import 'data/reference_data.dart';
import 'repositories/reference_repository.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ReferenceApp());
}

class ReferenceApp extends StatelessWidget {
  const ReferenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Электронный справочник',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: HomeScreen(repository: ReferenceRepository(kReferenceItems)),
    );
  }
}
