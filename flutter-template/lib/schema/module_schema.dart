/// وحدة = مخطط صغير. محرك واحد عام يرسم القوائم والتفاصيل منه.
enum FieldType { text, number, money, date }

class FieldDef {
  const FieldDef(this.key, this.label, {this.type = FieldType.text});

  final String key;
  final String label;
  final FieldType type;
}

class ModuleSchema {
  const ModuleSchema({
    required this.id,
    required this.title,
    required this.emptyHint,
    required this.fields,
    required this.titleKey,
    required this.subtitleKey,
  });

  final String id;
  final String title;
  final String emptyHint;
  final List<FieldDef> fields;
  final String titleKey;
  final String subtitleKey;
}

typedef RowData = Map<String, Object?>;

/// مصدر البيانات: بدّله بتنفيذ حقيقي (قاعدة محلية) دون لمس الواجهات.
abstract class ModuleRepository {
  Future<List<RowData>> load(ModuleSchema schema);
}

/// بيانات من عالم المنتج؛ تُستبدل عند ربط المصدر الحقيقي.
class SampleRepository implements ModuleRepository {
  const SampleRepository();

  @override
  Future<List<RowData>> load(ModuleSchema schema) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return const [
      {'name': 'محمد أبو سالم', 'note': 'دفعة أسبوعية', 'amount': 450, 'date': '2026-12-20'},
      {'name': 'ليلى النجار', 'note': 'طلب جديد', 'amount': 1200, 'date': '2026-12-19'},
      {'name': 'يوسف العبادلة', 'note': 'متابعة', 'amount': 85, 'date': '2026-12-18'},
      {'name': 'هدى الأغا', 'note': 'تسليم', 'amount': 640, 'date': '2026-12-17'},
    ];
  }
}

const ModuleSchema itemsSchema = ModuleSchema(
  id: 'items',
  title: 'العناصر',
  emptyHint: 'لا توجد عناصر بعد. أضف أول عنصر.',
  titleKey: 'name',
  subtitleKey: 'note',
  fields: [
    FieldDef('name', 'الاسم'),
    FieldDef('note', 'ملاحظة'),
    FieldDef('amount', 'المبلغ', type: FieldType.money),
    FieldDef('date', 'التاريخ', type: FieldType.date),
  ],
);
