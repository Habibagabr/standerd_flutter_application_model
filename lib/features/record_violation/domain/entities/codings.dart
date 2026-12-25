import '../enums/violation_field.dart';
import 'coding_option.dart';

class Codings {
  const Codings(this.options, {this.updatedAt});

  final Map<ViolationField, List<CodingOption>> options;
  final DateTime? updatedAt;

  List<CodingOption> optionsFor(ViolationField field, {String? parentCode}) {
    final List<CodingOption> all = options[field] ?? const [];
    if (field.parent == null) return all;
    if (parentCode == null) return const [];
    return [
      for (final CodingOption option in all)
        if (option.parentCode == parentCode) option,
    ];
  }

  String? labelOf(ViolationField field, Object? code) {
    for (final CodingOption option in options[field] ?? const []) {
      if (option.code == code) return option.label;
    }
    return null;
  }

  static const List<CodingOption> _activities = [
    CodingOption(code: 'RESIDENTIAL', label: 'منزلي'),
    CodingOption(code: 'SERVICE', label: 'خدمي'),
    CodingOption(code: 'GOVERNMENT', label: 'حكومي'),
    CodingOption(code: 'COMMERCIAL', label: 'تجاري'),
    CodingOption(code: 'INDUSTRIAL', label: 'صناعي'),
    CodingOption(code: 'TOURISM', label: 'سياحي'),
  ];

  static const List<CodingOption> _diameters = [
    CodingOption(code: 'D-1/2', label: '1/2 بوصة'),
    CodingOption(code: 'D-3/4', label: '3/4 بوصة'),
    CodingOption(code: 'D-1', label: '1 بوصة'),
    CodingOption(code: 'D-1.5', label: '1.5 بوصة'),
    CodingOption(code: 'D-2', label: '2 بوصة'),
    CodingOption(code: 'D-3', label: '3 بوصة'),
    CodingOption(code: 'D-4', label: '4 بوصة'),
  ];

  static const List<CodingOption> _floors = [
    CodingOption(code: 'F-0', label: 'الأرضي'),
    CodingOption(code: 'F-1', label: 'الأول'),
    CodingOption(code: 'F-2', label: 'الثاني'),
    CodingOption(code: 'F-3', label: 'الثالث'),
    CodingOption(code: 'F-4', label: 'الرابع'),
    CodingOption(code: 'F-5', label: 'الخامس'),
  ];

  static const Codings dummy = Codings({
    ViolationField.subService: [
      CodingOption(code: 'WATER', label: 'مياه'),
      CodingOption(code: 'SEWAGE', label: 'صرف'),
      CodingOption(code: 'INDUSTRIAL_SEWAGE', label: 'صرف صناعي'),
    ],
    ViolationField.waterConnectionDiameter: _diameters,
    ViolationField.sector: [CodingOption(code: 'S-1', label: 'قطاع سوهاج')],
    ViolationField.branch: [
      CodingOption(code: 'B-SOHAG', label: 'سوهاج', parentCode: 'S-1'),
      CodingOption(code: 'B-AKHMIM', label: 'أخميم', parentCode: 'S-1'),
      CodingOption(code: 'B-TAHTA', label: 'طهطا', parentCode: 'S-1'),
      CodingOption(code: 'B-GIRGA', label: 'جرجا', parentCode: 'S-1'),
    ],
    ViolationField.group: [
      CodingOption(code: 'G-1', label: 'المجموعة 1'),
      CodingOption(code: 'G-2', label: 'المجموعة 2'),
      CodingOption(code: 'G-3', label: 'المجموعة 3'),
      CodingOption(code: 'G-4', label: 'المجموعة 4'),
      CodingOption(code: 'G-5', label: 'المجموعة 5'),
      CodingOption(code: 'G-6', label: 'المجموعة 6'),
    ],
    ViolationField.area: [
      CodingOption(code: 'A-02', label: 'المنطقة 2', parentCode: 'G-1'),
      CodingOption(code: 'A-03', label: 'المنطقة 3', parentCode: 'G-1'),
      CodingOption(code: 'A-05', label: 'المنطقة 5', parentCode: 'G-2'),
      CodingOption(code: 'A-07', label: 'المنطقة 7', parentCode: 'G-2'),
      CodingOption(code: 'A-11', label: 'المنطقة 11', parentCode: 'G-3'),
      CodingOption(code: 'A-12', label: 'المنطقة 12', parentCode: 'G-3'),
      CodingOption(code: 'A-15', label: 'المنطقة 15', parentCode: 'G-4'),
      CodingOption(code: 'A-08', label: 'المنطقة 8', parentCode: 'G-5'),
      CodingOption(code: 'A-20', label: 'المنطقة 20', parentCode: 'G-6'),
    ],
    ViolationField.residentialBlock: [
      CodingOption(code: 'BL-1', label: 'مربع 1', parentCode: 'A-12'),
      CodingOption(code: 'BL-2', label: 'مربع 2', parentCode: 'A-12'),
      CodingOption(code: 'BL-3', label: 'مربع 3', parentCode: 'A-11'),
      CodingOption(code: 'BL-4', label: 'مربع 4', parentCode: 'A-11'),
    ],
    ViolationField.street: [
      CodingOption(code: 'ST-STATION', label: 'شارع المحطة', parentCode: 'BL-1'),
      CodingOption(
        code: 'ST-REPUBLIC',
        label: 'شارع الجمهورية',
        parentCode: 'BL-2',
      ),
      CodingOption(code: 'ST-NILE', label: 'شارع النيل', parentCode: 'BL-3'),
    ],
    ViolationField.building: [
      CodingOption(code: 'BD-14', label: 'مبنى 14', parentCode: 'ST-STATION'),
      CodingOption(code: 'BD-15', label: 'مبنى 15', parentCode: 'ST-STATION'),
      CodingOption(code: 'BD-7', label: 'مبنى 7', parentCode: 'ST-NILE'),
    ],
    ViolationField.customerType: [
      CodingOption(code: 'RESIDENTIAL', label: 'أهالي'),
      CodingOption(code: 'BIG_SUBSCRIBER', label: 'كبار مشتركين'),
      CodingOption(code: 'GOVERNMENT', label: 'حكومي'),
    ],
    ViolationField.meterStatus: [
      CodingOption(code: 'OK', label: 'سليم'),
      CodingOption(code: 'BROKEN', label: 'معطل'),
      CodingOption(code: 'NO_METER', label: 'بدون عداد'),
      CodingOption(code: 'CLOSED', label: 'مغلق'),
      CodingOption(code: 'TAMPERED', label: 'متلاعب بالعداد وله محضر'),
    ],
    ViolationField.identityType: [
      CodingOption(code: 'NATIONAL_ID', label: 'بطاقة رقم قومي'),
      CodingOption(code: 'BIRTH_CERTIFICATE', label: 'شهادة ميلاد'),
      CodingOption(code: 'PASSPORT', label: 'جواز سفر'),
    ],
    ViolationField.mainActivity: _activities,
    ViolationField.subActivity: [
      CodingOption(code: 'APARTMENT', label: 'شقة', parentCode: 'RESIDENTIAL'),
      CodingOption(code: 'HOUSE', label: 'منزل مستقل', parentCode: 'RESIDENTIAL'),
      CodingOption(code: 'SHOP', label: 'محل', parentCode: 'COMMERCIAL'),
      CodingOption(code: 'WORKSHOP', label: 'ورشة', parentCode: 'COMMERCIAL'),
      CodingOption(code: 'FACTORY', label: 'مصنع', parentCode: 'INDUSTRIAL'),
      CodingOption(code: 'SCHOOL', label: 'مدرسة', parentCode: 'GOVERNMENT'),
    ],
    ViolationField.toActivity: _activities,
    ViolationField.consumptionType: [
      CodingOption(code: 'HIGH', label: 'كثيف الاستهلاك'),
      CodingOption(code: 'LOW', label: 'قليل الاستهلاك'),
    ],
    ViolationField.connectionDiameter: _diameters,
    ViolationField.mainLineDiameter: _diameters,
    ViolationField.toDiameter: _diameters,
    ViolationField.modificationStatus: [
      CodingOption(
        code: 'MAIN_LINE',
        label: 'تعديل بالدخول مرة أخرى على الخط الرئيسي',
      ),
      CodingOption(
        code: 'CONNECTION_ONLY',
        label: 'تعديل في الوصلة بدون الدخول على الخط الرئيسي',
      ),
      CodingOption(
        code: 'DIAMETER_FIX',
        label: 'تصحيح في القطر المحرر بمحضر المخالفة القديم',
      ),
    ],
    ViolationField.violatingFloor: _floors,
    ViolationField.fromFloor: _floors,
    ViolationField.toFloor: _floors,
    ViolationField.consumptionDeductionReason: [
      CodingOption(code: 'RED_BRICK', label: 'طوب أحمر'),
      CodingOption(code: 'ZERO_ELECTRICITY', label: 'شهادة كهرباء صفرية'),
      CodingOption(code: 'ELECTRICITY_DATE', label: 'تاريخ دخول الكهرباء'),
      CodingOption(code: 'METER_UNIT', label: 'وجود وحدة قياس (عداد)'),
    ],
    ViolationField.sewageServiceStatus: [
      CodingOption(code: 'SERVED', label: 'مخدوم'),
      CodingOption(code: 'NOT_SERVED', label: 'غير مخدوم'),
    ],
    ViolationField.noCutReason: [
      CodingOption(
        code: 'CITIZEN_OBJECTION',
        label: 'اعتراض المواطن أو المخالف والتعدي على اللجنة',
      ),
      CodingOption(
        code: 'SHARED_BATTERY',
        label: 'الوصلة داخل الشقة وبطارية العمارة واحدة',
      ),
    ],
    ViolationField.editor: [
      CodingOption(code: 'E-01', label: 'أحمد سامي · مأمور ضبط قضائي'),
      CodingOption(code: 'E-02', label: 'محمود رجب · مأمور ضبط قضائي'),
    ],
    ViolationField.payerCategory: [
      CodingOption(code: 'DECENT_LIFE', label: 'حياة كريمة'),
      CodingOption(code: 'ASSOCIATIONS', label: 'الجمعيات'),
      CodingOption(code: 'REVOLVING_LOAN', label: 'قرض دوار'),
      CodingOption(code: 'DECENT_HOUSING', label: 'سكن كريم'),
      CodingOption(code: 'ORMAN', label: 'جمعية الأورمان'),
      CodingOption(code: 'ROTARY', label: 'نادي روتاري'),
      CodingOption(code: 'OTHER', label: 'أخرى'),
    ],
    ViolationField.payer: [
      CodingOption(
        code: 'P-01',
        label: 'مؤسسة حياة كريمة · سوهاج',
        parentCode: 'DECENT_LIFE',
      ),
      CodingOption(
        code: 'P-02',
        label: 'جمعية الأورمان · فرع سوهاج',
        parentCode: 'ORMAN',
      ),
      CodingOption(code: 'P-03', label: 'جهة أخرى', parentCode: 'OTHER'),
    ],
  });
}
