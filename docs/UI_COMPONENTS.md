# Field App UI Kit — Component Reference

> Read this **before building any screen**. Every screen of the field app
> (تطبيق العمل الميداني · 51 screens, 7 roles) is assembled from the parts
> below. If a screen needs something that is not here, add it to the kit
> and to this file first — never build a one-off copy inside a feature.

- Code: `lib/shared/ui/` — one import: `import '.../shared/ui/app_ui.dart';`
- Live preview: `AppUiGalleryScreen` (`lib/shared/ui/gallery/`)
- Built on the template: colors and sizes come from `core/theme`
  (`AppPalette`, `AppSpacing`, `AppRadius`, `AppTextStyles`), texts from
  `context.tr`. **No hard-coded colors, sizes or strings in components.**
- UI only: components receive data and callbacks; they never call an API,
  a repository or a cubit.

---

## 1. Tones — the color system (`tokens/app_tone.dart`)

A component never asks for "orange"; it asks for a **meaning**. `AppTone`
maps each meaning to colors for light and dark mode in one place.

| AppTone   | Color (light) | Meaning / used for |
|-----------|---------------|--------------------|
| `brand`   | HTS red       | main accent, selected pill, "خلسات" KPI |
| `neutral` | grey          | nothing to act on: draft |
| `dark`    | black         | strong label: role pill, KPI numbers |
| `success` | green         | done, paid, reconciled, sent |
| `warning` | amber         | waiting / attention soon: not synced, in review, assigned |
| `info`    | blue          | normal stage: warnings, legal affairs, not possible |
| `danger`  | red           | late, rejected, returned |

`tone.colors(context)` → `ToneColors(foreground, background, border)`.

`ToneLabel` = interface `{ AppTone tone; String label(tr); }`. Every status
enum implements it, so **one widget, `StatusPill`, shows any status**.

---

## 2. Status enums (`enums/`) — status → label → color

### ViolationStage — life cycle of a violation (محضر)

`ViolationStage` and `ViolationCategory` live in the **domain**
(`lib/shared/domain/enums/`): plain enums, no colors or texts. Their tone and
label live in the UI (`lib/shared/ui/enums/`): `ViolationStageLabel(stage)` /
`ViolationCategoryLabel(category)` (const) or `stage.toneLabel` →
`StatusPill(status: ...)`.

| Value | AR label | Tone |
|---|---|---|
| `draft` | مسودة | neutral |
| `notSynced` | لم تُزامن | warning |
| `returned` | مُعادة | danger |
| `inReview` | في المراجعة | warning |
| `firstWarning` | الإنذار الأول | info |
| `secondWarning` | الإنذار الثاني | info |
| `cutOff` | القطع ورفع العداد | warning |
| `legalAffairs` | الشئون القانونية | info |
| `reconciled` | تم التصالح | success |
| `removal` | الإزالة | success |

### TaskStatus — a field team's task
| Value | AR label | Tone |
|---|---|---|
| `assigned` | مسندة | warning |
| `unassigned` | بدون مسؤول | info |
| `delivered` | تم التسليم | success |
| `executed` | نُفذت | success |
| `cutOff` | تم القطع | success |
| `removed` | أُزيلت | success |
| `failed` | تعذّر | info |
| `overdue` | متأخرة | danger |

### SyncStatus — offline operations (screen: المزامنة)
| Value | AR label | Tone |
|---|---|---|
| `pending` | في الانتظار | warning |
| `rejected` | مرفوضة (+ reason as `detail`) | danger |
| `sent` | تم الإرسال | success |

### ViolationCategory
| Value | AR label | Tone |
|---|---|---|
| `encroachment` | تعدي | danger |
| `contractViolation` | مخالفة | info |

### DueState — time left (not an enum: carries days) · `DueState.fromDays(n)`
| n | Class | AR label | Tone |
|---|---|---|---|
| < 0 | `DueOverdue` | متأخرة يومين / 3 أيام | danger |
| 0 | `DueToday` | باقي اليوم | warning |
| 1–2 | `DueRemaining` | متبق يوم واحد / يومان | warning |
| ≥ 3 | `DueRemaining` | متبق 3 أيام / 12 يومًا | success |

### AppRole — the 7 users → label, header tag, bottom tabs
| Value | AR label | Tabs |
|---|---|---|
| `registrar` | مسجل المخالفات والخلسات | home · myViolations · sync · account |
| `reviewer` | مراجع ومعتمد المخالفات | home · violations · account |
| `warningDeliverer` | مسلم الإنذار الأول والثاني | home · violations · account |
| `cutOffTeam` | فريق القطع ورفع العداد | home · violations · account |
| `removalTeam` | فريق الإزالة | home · violations · account |
| `inspector` | القائم بالمعاينة | home · requests · account |
| `branchSupervisor` | مشرف الفرع | home · violations · account |

`role.screenTag(tr)` → "شاشة مسجل المخالفات والخلسات".

**Connected to the account:** the API's `UserData.role` (`UserRole`,
`features/auth/data/models/user_data.dart`) has the same 7 values + `unknown`.
`user.appRole` / `AppRole.fromUserRole(role)` gives the screens;
`unknown` → `null` (no field screens). `UserRole` = who the user is (data),
`AppRole` = what they see (UI).

### AppNavTab
`home` الرئيسية · `myViolations` مخالفاتي · `violations` المخالفات ·
`requests` الطلبات · `sync` المزامنة · `account` حسابي (each with outline +
filled icon).

### Small UI enums (inside their component files)
| Enum | Values | In |
|---|---|---|
| `AppButtonVariant` | primary · secondary · dangerOutline · dashed · subtle | buttons.dart |
| `PillSize` | regular · small | pills.dart |
| `DecisionEmphasis` | filled · outlined · plain | action_cards.dart |
| `OptionTrailing` | none · chevron · radio | action_cards.dart |
| `TimelineStepState` | done · current · upcoming | checklists.dart |

---

## 3. Components

### Layout & navigation
| Component | File | Seen on (PDF screens) |
|---|---|---|
| `AppScaffold` / `.scrollable` | app_scaffold.dart | every screen: header → stepper → body → actions → nav |
| `AppScreenHeader` | headers.dart | every screen (role tag, title, subtitle, HTS logo, back) |
| `HtsLogoBox` | headers.dart | inside the header |
| `WizardProgressHeader` | headers.dart | recording steps 1–9 (6–15) |
| `AppBottomNavBar` | app_bottom_nav_bar.dart | tab screens of every role (badges supported) |
| `BottomActionBar` | buttons.dart | form screens: التالي/السابق, إلغاء, تم التسليم/تعذّر |

### Buttons
| Component | Variants / notes |
|---|---|
| `AppButton` | `primary` red filled · `secondary` dark outline · `dangerOutline` logout · `dashed` "+ إضافة سطر" · `subtle` small pill (تحديث، حذف، مسح) · `isLoading` |
| `DashedBorderPainter` | dashed rounded outline, reused by capture tile and signature box |

> ⚠️ A non-subtle `AppButton` is full width by default: inside a `Row`, wrap it
> in `Expanded` or pass `expanded: false`.

### Status & tags
| Component | Use |
|---|---|
| `StatusPill(status:, detail:)` | any `ToneLabel` (all enums above) |
| `TonePill(label:, tone:, size:)` | free-text tags: "يلزم اشتراك", "النوع 9", "إجباري للنوع 1" |
| `CountBubble` | number next to a section title |

### Cards & lists
| Component | Seen on |
|---|---|
| `KpiRow` / `KpiCard` / `KpiData` | مخالفاتي, reviewer home, tasks homes, supervisor |
| `SectionCard` (title, trailing, highlight) | every grouped block: حالة الجهاز, بيانات العمل, سطر 1… |
| `InfoRow` (label → value, divider) | details, review step, receipt, calculation breakdown |
| `SectionHeader` (title + count) | list sections: المسودات ②, في انتظار المزامنة ① |
| `NoticeBanner` (info/warning/danger/success, title+icon) | notes on most screens, "لا يوجد اتصال" |
| `ViolationSummaryTile` | one-line list items with status (مخالفاتي, sync, team lists) |
| `ViolationTaskCard` | task cards (warnings, cut-off, removal, review queue) |
| `HomeActionCard` (brand / dark) | registrar home: تعدي / مخالفة شروط تعاقد |
| `DecisionOptionCard` | "ماذا يريد المخالف أن يفعل؟" |
| `NumberedOptionTile` | users guide, stealth type (radio), violation type list (tag) |
| `ValueHeroCard` | violation value (black, big amount) |
| `ResultHeroCard` | تم التحصيل, سُجّلت المخالفة |
| `ProfileHeaderCard` | حسابي (all roles) |
| `PermissionList` | الصلاحيات |
| `ConfirmCheckTile` | "قبل الاعتماد تأكد من" |
| `StageTimeline` + `TimelineStep` | مسار المحضر (violation details) |

### Inputs
| Component | Use |
|---|---|
| `AppSearchBar` | list search + red button; `onTap` = read-only opener |
| `FilterTabs<T>` + `AppOption<T>` | horizontal filter pills with counts |
| `ChoicePills<T>` | نعم/لا, مياه/صرف, نقدي/InstaPay, طريقة التسليم |
| `LabeledField` | label + `*` + tag + helper around ANY field |
| `ExpandableStepTile` | استكمال الناقص (returned violation) |
| Template: `AppTextField`, `AppDropdown` | text, numbers, dates (suffix calendar), lists |

### Media
| Component | Use |
|---|---|
| `PhotoStrip` (`PhotoTile`s + `CaptureTile`) | الصور والمستندات, before/after photos |
| `DocumentRequirementRow` | required document: camera button or "تم" |
| `SignatureBox` | وقّع هنا + مسح / رفض التوقيع (drawing pad goes in `pad`) |
| `GeoLocationCard` | الموقع الجغرافي + accuracy + تحديث |

---

## 4. Rules for new screens
1. Start from `AppScaffold`; header from `AppScreenHeader` with
   `role.screenTag(tr)`.
2. A status shown on screen = a value of a status enum → `StatusPill`. A new
   status means a new enum value (label + tone), never a hand-colored box.
3. Strings: add to `app_en.arb` + `app_ar.arb`; numbers / money / dates via
   the template extensions (`toMoney`, `dateText`…).
4. Components stay logic-free; state lives in the screen's cubit.
