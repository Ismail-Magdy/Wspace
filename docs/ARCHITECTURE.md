# وثيقة المعمارية (Architecture) : Wspace

## 1. ملخص

تطبيق Flutter للمستخدم، عربي RTL، معدّ للاعتماد على Firebase. الكود الحالي يهيئ Firebase، ويسجل الخدمات المشتركة، ويوفر طبقة core وأدوات واجهة وتوجيهًا بسيطًا. لا توجد حتى الآن وحدات ميزات مستخدم منفذة تحت `lib/features`، ولا يزال المسار الابتدائي يعرض Placeholder.

## 2. السياق وحدود النظام

```mermaid
flowchart LR
    User[مستخدم Wspace] --> App[تطبيق Wspace Flutter]
    App --> Auth[Firebase Authentication]
    App --> DB[Cloud Firestore]
    App --> Storage[Firebase Storage]
```

الرسم يوضح حدود تطبيق المستخدم والخدمات السحابية التي يعتمد عليها. إعدادات Firebase الحالية تحتاج مراجعة واعتمادًا قبل النشر.

## 3. التقنيات الموجودة

| المجال                      | الاختيار في المستودع                                                         |
| --------------------------- | ---------------------------------------------------------------------------- |
| تطبيق الواجهة               | Flutter / Dart                                                               |
| إدارة الحالة                | `flutter_bloc` متاح ضمن dependencies؛ لا توجد Cubits/Blocs لميزات مستخدم بعد |
| المصادقة والبيانات والملفات | Firebase Auth وCloud Firestore وFirebase Storage                             |
| حقن الاعتماديات             | GetIt                                                                        |
| تخزين محلي بسيط             | SharedPreferences                                                            |
| فحص الاتصال                 | internet_connection_checker_plus                                             |
| تصميم متجاوب                | flutter_screenutil                                                           |
| الصور وواجهات الأصول        | cached_network_image وflutter_svg وLottie ضمن dependencies                   |
| اللغة والتخطيط              | العربية واتجاه RTL مفروضان على مستوى MaterialApp                             |

## 4. البنية الموجودة فعليًا

```text
lib/
├── main.dart                 # تهيئة Flutter والاتجاه الرأسي وFirebase وDI
├── wspace_app.dart           # MaterialApp، RTL، الخط، ScreenUtil والتوجيه
├── firebase_options.dart     # خيارات Firebase حسب المنصة
└── core/
    ├── di/                   # تسجيل Firebase والخدمات المساعدة في GetIt
    ├── firebase/             # ثوابت المجموعات والنتائج والأخطاء
    ├── helpers/              # الشبكة، الجلسة، التخزين، ثوابت وامتدادات
    ├── routing/              # أسماء المسارات وموجه التطبيق
    ├── theming/              # الألوان والخطوط
    └── widgets/              # عناصر واجهة وحالات عامة
```

المجلد `lib/features` موجود لكنه لا يحتوي حاليًا ملفات ميزات. README يعرض بنية مستقبلية تحت `features/workspaces`؛ لا ينبغي اعتبارها دليلًا على وجود وحدة جاهزة.

## 5. دورة بدء التشغيل الحالية

1. `main()` يضمن تهيئة Flutter ويقيد الاتجاه إلى portrait.
2. يهيئ Firebase باستخدام `DefaultFirebaseOptions`.
3. يسجل `FirebaseAuth` و`FirebaseFirestore` و`FirebaseStorage` وSharedPreferences وأدوات الشبكة والـ logger وSessionHelper في GetIt.
4. يجهز `ScreenUtil` ثم يشغل `WspaceApp`.
5. `WspaceApp` ينشئ MaterialApp بالعربية RTL ويستخدم `AppRouter`.
6. نقطة البداية هي `basePlaceholderScreen`، ويعرض المسار الحالي عنصر Placeholder. المسارات غير المعروفة تفتح شاشة الخطأ الخاصة بالمسار.

## 6. اتجاه تقسيم الميزات

يوصى بتطبيق Clean Architecture على كل feature عند بدء تنفيذها، مع إبقاء التفاصيل قابلة للتعديل حسب حجم الميزة:

```text
lib/features/<feature>/
├── data/
│   ├── datasources/       # Firebase أو مصادر خارجية
│   ├── models/            # تحويلات البيانات وDTOs
│   └── repositories/     # تطبيق عقود المجال
├── domain/
│   ├── entities/          # مفاهيم مستقلة عن Firebase/Flutter
│   ├── repositories/     # عقود الوصول للبيانات
│   └── use_cases/         # عمليات المنتج
└── presentation/
    ├── cubit/             # حالة الواجهة وأحداثها
    ├── screens/
    └── widgets/
```

اتجاه الاعتماد المستهدف: `presentation -> domain <- data`. الواجهات لا تتعامل مباشرة مع Firestore؛ المستودع يطبق عقد domain ويعالج نماذج النقل. هذا اتجاه موصى به، وليس موجودًا بعد كتنفيذ كامل في المستودع.

## 7. خدمات وطبقات مشتركة موجودة

- **DI:** تسجيل lazy لخدمات Firebase وLogger وNetworkInfo وSharedPrefHelper وSessionHelper.
- **الجلسة:** SessionHelper يقرأ المستخدم الحالي وحالة Auth ويوفر حفظ علامة إكمال onboarding محليًا.
- **التخزين:** SharedPrefHelper يلف عمليات قراءة وكتابة الأنواع الأساسية في SharedPreferences.
- **الشبكة:** NetworkInfo يوفر فحص الاتصال وتدفق تغير حالته.
- **نتائج الأخطاء:** AppResult وFailure وأنواع فرعية؛ FirebaseErrorHandler يحول أخطاء شائعة إلى رسائل عربية.
- **ثوابت البيانات:** أسماء collections المقصودة تشمل users وspaces وrooms وbookings وoffers وnotifications وfavorites وpromo_codes وpoints_transactions. هذه أسماء فقط؛ لا يوجد schema أو repositories حاليًا.

## 8. تكامل Firebase

- يتصل العميل بـ Firebase Auth وFirestore وStorage حسب الإعدادات الموجودة.
- ثوابت Storage تشير لمسارات صور المستخدمين والمساحات والغرف.
- يحتاج التطبيق إلى عقد بيانات واضح: أسماء الحقول، المعرفات، الطوابع الزمنية، حالات المساحات والحجز، قواعد التوافر، ومسارات الصور.
- صلاحيات القراءة والكتابة يجب أن تفرض عبر Firebase Security Rules أو خدمات موثوقة على الخادم، لا عبر إخفاء عناصر الواجهة في العميل.
- قواعد Firestore الموجودة في `firestore.rules` تمنع كل عمليات القراءة والكتابة. يجب إعداد قواعد فعلية واختبارها قبل استخدام البيانات أو النشر.
- يجب اعتماد Firebase project وإعداداته لكل منصة قبل النشر.

## 9. الأمان والبيانات

- قاعدة الحد الأدنى من الصلاحيات لكل collection وعمليات القراءة/الإنشاء/التعديل/الحذف.
- تحقق من ملكية المستخدم للحساب والحجز قبل قراءة أو تعديل بياناته.
- منع العميل من تعديل البيانات المرجعية الحساسة مثل الأسعار وحالة الإتاحة وأرصدة النقاط إلا عبر عمليات موثوقة ومصرح بها.
- تنفيذ التحقق الحساس من التوافر والحجز والكوبونات على backend موثوق مع معالجة التزامن.
- عدم تسجيل كلمات مرور أو بيانات اعتماد أو معلومات شخصية حساسة في السجلات.
- مراجعة إعدادات Firebase والملفات الخاصة بكل منصة قبل الإطلاق. وجود ملف إعداد عميل لا يغني عن قواعد أمان صحيحة.

## 10. التعامل مع الحالات العرضية

تتوفر عناصر عامة لحالات الخطأ وعدم الاتصال وحقول الإدخال والأزرار ورسائل التأكيد. وتوجد أدوات لفحص الاتصال وتحويل أخطاء Firebase. لا توجد حاليًا استراتيجية feature مكتملة لإعادة المحاولة أو التخزين المؤقت أو skeletons؛ تحدد عند تنفيذ كل feature.

## 11. قرارات معمارية مفتوحة

1. اعتماد مخطط Firestore وعقود البيانات التي يحتاجها تطبيق المستخدم.
2. تحديد نموذج الصلاحيات والعمليات الموثوقة على backend.
3. تقرير استخدام Cloud Functions أو خدمة موثوقة للتحقق من الحجز والتوافر والنقاط.
4. تحديد فهرسة Firestore والاستعلامات المطلوبة للتصفح والتصفية.
5. اعتماد سياسة الصور وأحجامها وتخزينها وإصداراتها.
6. تحديد تسجيل الأخطاء والتحليلات ومراقبة الأعطال.
7. اعتماد المنصات المستهدفة وخط بناء/إصدار كل منصة.

## 12. خريطة الأدلة والحالة

| الوصف                                   | الحالة        | موضع مرجعي                                                                      |
| --------------------------------------- | ------------- | ------------------------------------------------------------------------------- |
| تهيئة Firebase وDI وRTL وScreenUtil     | موجود         | `lib/main.dart`, `lib/wspace_app.dart`, `lib/core/di/dependency_injection.dart` |
| التوجيه والمسار الابتدائي               | هيكل أولي     | `lib/core/routing/` و`lib/core/widgets/base_placeholder_screen.dart`            |
| خدمات مشتركة ومساعدات أخطاء             | موجودة جزئيًا | `lib/core/helpers/`, `lib/core/firebase/`                                       |
| ميزات discovery والحجز والمفضلة         | غير منفذة     | لا توجد ملفات feature حاليًا                                                    |
| مخطط Firestore وسياسات الوصول الإنتاجية | غير مكتملة    | ثوابت مجموعات فقط؛ `firestore.rules` تمنع الوصول                                |

## 13. مراجع المستودع

- [README الرئيسي](../README.md)
- [قواعد Firestore الحالية](../firestore.rules)
- [إعداد الاعتماديات](../pubspec.yaml)
- [بدء التطبيق](../lib/main.dart)
- [تكوين التطبيق والتوجيه](../lib/wspace_app.dart)
