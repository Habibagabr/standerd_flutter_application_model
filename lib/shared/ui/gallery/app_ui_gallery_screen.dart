import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_dropdown.dart';
import '../app_ui.dart';

/// Every component of the field UI kit on one screen, with sample data,
/// to check how they look (light / dark, Arabic / English) without
/// building the real screens. Not part of the app's flow.
///
/// Open it from anywhere while developing:
/// `Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppUiGalleryScreen()));`
class AppUiGalleryScreen extends StatefulWidget {
  const AppUiGalleryScreen({super.key});

  @override
  State<AppUiGalleryScreen> createState() => _AppUiGalleryScreenState();
}

class _AppUiGalleryScreenState extends State<AppUiGalleryScreen> {
  // Local demo state only: the real screens keep this in their cubit.
  AppRole _role = AppRole.registrar;
  AppNavTab _tab = AppNavTab.home;
  String _filter = 'all';
  String _service = 'water';
  bool? _installment = false;
  int _stealthType = 1;
  final Set<int> _checked = {0, 1};

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;

    return AppScaffold.scrollable(
      header: AppScreenHeader(
        roleTag: _role.screenTag(tr),
        title: 'معرض المكوّنات',
        subtitle: 'كل مكوّنات واجهة التطبيق الميداني',
        onBack: Navigator.of(context).canPop()
            ? () => Navigator.of(context).pop()
            : null,
      ),
      stepper: const WizardProgressHeader(
        current: 2,
        total: 9,
        stepTitle: 'الموقع',
      ),
      bottomActions: BottomActionBar(
        primaryLabel: tr.next,
        onPrimary: () {},
        secondaryLabel: 'السابق',
        onSecondary: () {},
      ),
      navBar: AppBottomNavBar(
        tabs: _role.tabs,
        current: _role.tabs.contains(_tab) ? _tab : _role.tabs.first,
        badges: const {AppNavTab.sync: 3},
        onSelected: (tab) => setState(() => _tab = tab),
      ),
      children: [
        // ── Role: changes the header tag and the bottom bar ──
        const SectionHeader('الدور (يغيّر الهيدر والشريط السفلي)'),
        AppDropdown<AppRole>(
          value: _role,
          searchable: false,
          items: [
            for (final AppRole role in AppRole.values)
              AppDropdownItem(value: role, label: role.label(tr)),
          ],
          onChanged: (role) => setState(() => _role = role ?? _role),
        ),

        // ── KPIs ──
        const SectionHeader('KPIs'),
        const KpiRow(
          items: [
            KpiData(value: '2', label: 'مسودات'),
            KpiData(value: '14', label: 'مخالفات', tone: AppTone.info),
            KpiData(value: '5', label: 'خلسات', tone: AppTone.brand),
            KpiData(value: '3', label: 'لم تزامن', tone: AppTone.danger),
          ],
        ),
        const KpiRow(
          items: [
            KpiData(value: '10', label: 'مهام اليوم'),
            KpiData(value: '2', label: 'متأخرة', tone: AppTone.danger),
            KpiData(value: '4', label: 'تم تنفيذها', tone: AppTone.success),
          ],
        ),

        // ── Status pills: every enum, every value ──
        const SectionHeader('حالات المخالفة · ViolationStage'),
        _pills([for (final s in ViolationStage.values) s.toneLabel]),
        const SectionHeader('حالات المهام · TaskStatus'),
        _pills(TaskStatus.values),
        const SectionHeader('المزامنة · SyncStatus'),
        _pills(SyncStatus.values),
        const SectionHeader('المدة · DueState'),
        _pills([for (final int d in [-2, -1, 0, 1, 3, 12]) DueState.fromDays(d)]),
        const SectionHeader('التصنيف · ViolationCategory'),
        _pills([for (final c in ViolationCategory.values) c.toneLabel]),

        // ── Search + filters ──
        const SectionHeader('البحث والفلاتر'),
        AppSearchBar(
          hint: 'ابحث في مخالفاتك برقم المخالفة أو اسم المخالف',
          onSearch: (_) {},
        ),
        FilterTabs<String>(
          selected: _filter,
          onChanged: (value) => setState(() => _filter = value),
          options: const [
            AppOption('all', 'الكل'),
            AppOption('waiting', 'في الانتظار', count: 6),
            AppOption('encroachment', 'تعدي'),
            AppOption('violations', 'مخالفات'),
            AppOption('drafts', 'مسودات'),
            AppOption('returned', 'مُعادة'),
          ],
        ),

        // ── Lists ──
        const SectionHeader('مُعادة من المراجعة', count: 1),
        const ViolationSummaryTile(
          number: '203399',
          title: 'وصلة خلسة مياه',
          subtitle: 'السبب: [السبب الذي كتبه المراجع] · أمس 14:05',
          status: ViolationStageLabel(ViolationStage.returned),
          highlight: AppTone.danger,
        ),
        const ViolationSummaryTile(
          title: 'رقم مؤقت T-0142 · تلاعب عداد',
          subtitle: 'أرسلت بدون إنترنت اليوم 09:40',
          status: ViolationStageLabel(ViolationStage.notSynced),
          highlight: AppTone.warning,
        ),
        const ViolationSummaryTile(
          number: '203431',
          title: 'رش مياه',
          status: ViolationStageLabel(ViolationStage.reconciled),
        ),
        const ViolationSummaryTile(
          title: 'قطع ورفع عداد · 203301',
          status: SyncStatus.rejected,
          statusDetail: 'دخلت التصالح من المكتب',
        ),
        ViolationTaskCard(
          title: 'مخالفة رقم 203412',
          description: '2- شروط تعاقد من نشاط لنشاط · الإنذار الأول',
          emphasis: '[اسم المخالف رباعي]',
          footer: 'المنطقة 12 · مربع 4 · شارع [اسم الشارع]',
          status: DueState.fromDays(-2),
          onTap: () {},
        ),
        const ViolationTaskCard(
          title: '203424',
          category: ViolationCategoryLabel(ViolationCategory.encroachment),
          description: 'وصلة خلسة مياه',
          footer: 'سجلها: [اسم المسجل] · أمس 16:40',
          status: TaskStatus.overdue,
        ),

        // ── Home action cards ──
        const SectionHeader('ماذا تريد أن تسجل؟'),
        HomeActionCard(
          icon: Icons.water_drop_outlined,
          title: 'تعدي',
          subtitle: 'خلسة مياه أو خلسة صرف صحي',
          onTap: () {},
        ),
        HomeActionCard(
          icon: Icons.description_outlined,
          title: 'مخالفة شروط تعاقد',
          subtitle: 'العداد والنشاط والتوصيلات والأدوار · 10 أنواع',
          tone: AppTone.dark,
          onTap: () {},
        ),

        // ── Numbered options ──
        const SectionHeader('خيارات مرقمة'),
        NumberedOptionTile(
          number: '1',
          circledNumber: true,
          title: 'مسجل المخالفات والخلسات',
          subtitle: 'يسجل تعديًا أو مخالفة، ويرى مخالفاته السابقة.',
          trailing: OptionTrailing.chevron,
          onTap: () {},
        ),
        for (final (int n, String title) in const [
          (1, 'خلسة مياه'),
          (9, 'خلسة صرف صحي'),
        ])
          NumberedOptionTile(
            number: '$n',
            title: title,
            subtitle: 'وصلة خلسة على الشبكة',
            trailing: OptionTrailing.radio,
            selected: _stealthType == n,
            onTap: () => setState(() => _stealthType = n),
          ),
        const NumberedOptionTile(
          number: '3',
          title: 'تلاعب عداد',
          tag: TonePill(
            label: 'يلزم اشتراك',
            tone: AppTone.danger,
            size: PillSize.small,
          ),
        ),

        // ── Form pieces ──
        const SectionHeader('الحقول'),
        LabeledField(
          label: 'الخدمة الفرعية',
          isRequired: true,
          child: ChoicePills<String>(
            selected: _service,
            onChanged: (v) => setState(() => _service = v),
            options: const [
              AppOption('water', 'مياه'),
              AppOption('sewage', 'صرف'),
              AppOption('industrial', 'صرف صناعي'),
            ],
          ),
        ),
        LabeledField(
          label: 'هل تم التقسيط؟',
          tag: const TonePill(
            label: 'إجباري للنوع 1',
            tone: AppTone.danger,
            size: PillSize.small,
          ),
          helper: 'مثال على سطر المساعدة تحت الحقل',
          child: ChoicePills<bool>(
            selected: _installment,
            onChanged: (v) => setState(() => _installment = v),
            options: const [AppOption(true, 'نعم'), AppOption(false, 'لا')],
          ),
        ),
        const ExpandableStepTile(
          title: '1. النوع',
          children: [Text('محتوى الخطوة')],
        ),

        // ── Cards ──
        SectionCard(
          title: 'حالة الجهاز',
          children: const [
            InfoRow(label: 'الاتصال', value: 'متصل'),
            InfoRow(label: 'آخر مزامنة للمهام', value: 'اليوم 08:40'),
          ],
        ),
        SectionCard(
          title: 'سطر 1',
          trailing: AppButton(
            label: 'حذف',
            variant: AppButtonVariant.subtle,
            onPressed: () {},
          ),
          children: const [
            InfoRow(label: 'نوع الإنشاء', value: 'ارضي اقل من 6 ادوار'),
          ],
        ),
        SectionCard(
          title: 'تفاصيل الحساب',
          gap: 0,
          children: const [
            InfoRow(label: 'الغرامة', value: '2,000.00', divider: true),
            InfoRow(
              label: 'ضريبة القيمة المضافة 14%',
              value: '308.00',
              divider: true,
            ),
          ],
        ),
        const NoticeBanner(
          message: 'كل قائمة تُصفّى حسب القائمة السابقة.',
        ),
        const NoticeBanner(
          tone: AppTone.warning,
          message: 'تسجيل تعدي: الرقم القومي للمخالف إجباري.',
        ),
        const NoticeBanner(
          tone: AppTone.warning,
          icon: Icons.wifi_off_rounded,
          title: 'لا يوجد اتصال بالإنترنت',
          message: 'حُفظت المخالفة على الجهاز برقم مؤقت T-0143.',
        ),
        const NoticeBanner(
          tone: AppTone.danger,
          message: 'مُعادة من «مراجعة المحاضر» لمرحلة «تسجيل المخالفة».',
        ),

        // ── Hero cards ──
        const ValueHeroCard(
          caption: 'قيمة المخالفة 203425 · رش مياه',
          value: '2,747.26 ج.م',
          footnote: 'حُسبت الآن من التكويد بمعادلة النظام',
        ),
        DecisionOptionCard(
          title: 'يدفع قيمة المخالفة الآن',
          subtitle: 'تحصيل في الموقع وإيصال سداد. يحتاج إلى إنترنت',
          emphasis: DecisionEmphasis.filled,
          onTap: () {},
        ),
        DecisionOptionCard(
          title: 'يبدأ طلب تصالح',
          subtitle: 'يُفتح الطلب في خدمة العملاء',
          onTap: () {},
        ),
        DecisionOptionCard(
          title: 'لن يدفع الآن',
          subtitle: 'تُسجل المخالفة بشكل عادي',
          emphasis: DecisionEmphasis.plain,
          onTap: () {},
        ),
        const ResultHeroCard(
          title: 'سُجّلت المخالفة',
          subtitle: 'رقم المخالفة',
          highlight: '203425',
        ),
        ProfileHeaderCard(
          name: 'محمد أحمد',
          roleLabel: _role.label(tr),
          details: 'الرقم الوظيفي [0000] · [الوظيفة]',
        ),
        SectionCard(
          title: 'الصلاحيات',
          children: const [
            PermissionList(
              items: ['تسجيل تعدي (خلسة مياه وصرف)', 'حفظ مسودة على الجهاز'],
            ),
          ],
        ),
        SectionCard(
          title: 'قبل الاعتماد تأكد من',
          gap: 0,
          children: [
            for (final (int i, String label) in const [
              (0, 'البيانات الإلزامية للنوع كاملة'),
              (1, 'الصور واضحة'),
              (2, 'القيمة التقديرية منطقية'),
            ])
              ConfirmCheckTile(
                label: label,
                value: _checked.contains(i),
                onChanged: (on) => setState(
                  () => on ? _checked.add(i) : _checked.remove(i),
                ),
              ),
          ],
        ),
        const SectionCard(
          title: 'مسار المحضر',
          children: [
            StageTimeline(
              steps: [
                TimelineStep('تسجيل المخالفة', TimelineStepState.done),
                TimelineStep('مراجعة المحاضر', TimelineStepState.done),
                TimelineStep('الإنذار الثاني', TimelineStepState.current),
                TimelineStep('الشئون القانونية', TimelineStepState.upcoming),
              ],
            ),
          ],
        ),

        // ── Media ──
        const SectionHeader('الصور والتوقيع والموقع'),
        PhotoStrip(
          photos: const [
            PhotoTile(caption: 'المحضر'),
            PhotoTile(caption: 'المخالفة'),
          ],
          onCapture: () {},
          note: 'من الكاميرا مباشرة، وعليها ختم التاريخ والوقت والإحداثيات',
        ),
        DocumentRequirementRow(
          label: 'صورة المحضر',
          isDone: false,
          onCapture: () {},
        ),
        const DocumentRequirementRow(label: 'صورة المخالفة', isDone: true),
        SignatureBox(onClear: () {}, onRefuse: () {}),
        GeoLocationCard(
          latitude: 26.5591,
          longitude: 31.6957,
          accuracyMeters: 8,
          onRefresh: () {},
        ),

        // ── Buttons ──
        const SectionHeader('الأزرار'),
        AppButton(label: 'تأكيد التحصيل', onPressed: () {}),
        AppButton(
          label: 'إلغاء',
          variant: AppButtonVariant.secondary,
          onPressed: () {},
        ),
        AppButton(
          label: 'إضافة سطر',
          icon: Icons.add_rounded,
          variant: AppButtonVariant.dashed,
          onPressed: () {},
        ),
        AppButton(
          label: tr.logout,
          variant: AppButtonVariant.dangerOutline,
          onPressed: () {},
        ),
        const AppButton(label: 'جاري الحفظ', isLoading: true, onPressed: null),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _pills(List<ToneLabel> statuses) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [for (final ToneLabel s in statuses) StatusPill(status: s)],
  );
}
