import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import '../../schema/module_schema.dart';
import '../icons/app_icons.dart';
import '../motion/staggered.dart';

/// تفاصيل صف: تنتقل من البطاقة بعنصر مشترك (Hero) وتعرض حقول المخطط بالترتيب.
class GenericDetail extends StatelessWidget {
  const GenericDetail({super.key, required this.schema, required this.row, required this.heroTag});

  final ModuleSchema schema;
  final RowData row;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final theme = Theme.of(context);
    final title = '${row[schema.titleKey] ?? ''}';
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'رجوع',
          icon: const AppIcon(AppIconData.back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Hero(
              tag: heroTag,
              child: CircleAvatar(
                radius: 36,
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
                child: Text(title.isEmpty ? '?' : title.characters.first,
                    style: theme.textTheme.headlineMedium?.copyWith(color: theme.colorScheme.primary)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < schema.fields.length; i++)
            StaggeredEntrance(
              index: i,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: b.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: b.line),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(schema.fields[i].label, style: theme.textTheme.bodyMedium?.copyWith(color: b.mute)),
                    Directionality(
                      textDirection: schema.fields[i].type == FieldType.text ? Directionality.of(context) : TextDirection.ltr,
                      child: Text('${row[schema.fields[i].key] ?? '-'}', style: theme.textTheme.titleMedium?.copyWith(color: b.ink)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
