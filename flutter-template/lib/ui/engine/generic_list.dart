import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import '../../config/brand_config.dart';
import '../../schema/module_schema.dart';
import '../icons/app_icons.dart';
import '../motion/press_scale.dart';
import '../motion/skeleton.dart';
import '../motion/staggered.dart';
import 'generic_detail.dart';

/// محرك القوائم: ثلاث حالات مصممة (تحميل، فراغ، بيانات) من أي مخطط.
class GenericList extends StatelessWidget {
  const GenericList({super.key, required this.schema, required this.repository});

  final ModuleSchema schema;
  final ModuleRepository repository;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RowData>>(
      future: repository.load(schema),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const _Loading();
        final rows = snap.data ?? const <RowData>[];
        if (snap.hasError || rows.isEmpty) {
          return _Empty(text: snap.hasError ? 'تعذّر التحميل. حاول لاحقاً.' : schema.emptyHint);
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) => StaggeredEntrance(
            index: i,
            child: _RowCard(schema: schema, row: rows[i], index: i),
          ),
        );
      },
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({required this.schema, required this.row, required this.index});

  final ModuleSchema schema;
  final RowData row;
  final int index;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final title = '${row[schema.titleKey] ?? ''}';
    final sub = '${row[schema.subtitleKey] ?? ''}';
    final theme = Theme.of(context);
    return PressScale(
      semanticLabel: title,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => GenericDetail(schema: schema, row: row, heroTag: 'row-$index')),
      ),
      child: Ink(
        decoration: BoxDecoration(
          color: b.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: b.line),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Hero(
              tag: 'row-$index',
              child: CircleAvatar(
                radius: 22,
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
                child: Text(title.isEmpty ? '?' : title.characters.first,
                    style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium?.copyWith(color: b.ink)),
                  Text(sub, style: theme.textTheme.bodyMedium?.copyWith(color: b.mute)),
                ],
              ),
            ),
            if (row['amount'] != null)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text('${row['amount']} ${BrandConfig.currency}',
                    style: theme.textTheme.titleMedium?.copyWith(color: b.ink)),
              ),
            const SizedBox(width: 6),
            const AppIcon(AppIconData.chevron, size: 20),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (var i = 0; i < 5; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Skeleton(width: 44, height: 44, radius: 22),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Skeleton(width: 150, height: 14), SizedBox(height: 8), Skeleton(width: 100, height: 12)],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(AppIconData.list, size: 48, color: b.mute),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: b.mute)),
          ],
        ),
      ),
    );
  }
}
