import 'package:material_ui/material_ui.dart';

import '../models/reference_item.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.item});

  final ReferenceItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(item.title, style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Chip(label: Text(item.category)),
            const SizedBox(height: 16),
            Text(item.description, style: textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
