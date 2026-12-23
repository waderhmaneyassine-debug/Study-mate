# StudyMate — مشروع Flutter أولي

هذا المشروع هو **نسخة أولية قابلة للتطوير** لتطبيق Android ثنائي اللغة (العربية/الفرنسية).
يتضمن الصفحة الرئيسية، فضاء الدروس، فضاء الأدلة، البحث، تصنيف أنواع الموارد، وفتح روابط الملفات.

> ملاحظة: هذا ليس ملف APK جاهزاً. تحتاج إلى إعداد Flutter وFirebase وبناء التطبيق على حاسوبك.

## 1) المتطلبات

- حاسوب Windows أو macOS أو Linux
- Flutter SDK
- Android Studio (يتضمن Android SDK)
- هاتف Android مع تفعيل Developer options وUSB debugging، أو محاكي Android

المواقع الرسمية:
- Flutter: https://docs.flutter.dev/get-started/install
- Android Studio: https://developer.android.com/studio
- Firebase: https://firebase.google.com/

## 2) تشغيل النسخة التجريبية دون Firebase

من مجلد المشروع أولاً أنشئ ملفات منصة Android الأساسية:

```bash
flutter create . --platforms=android
flutter pub get
flutter run
```

إذا لم يتم إعداد Firebase، سيحاول التطبيق عرض موارد تجريبية محلية. بعض إصدارات Firebase قد تتطلب إعداد Android قبل نجاح التشغيل؛ إذا ظهر خطأ Firebase، أكمل إعداد Firebase أدناه.

## 3) ربط Firebase بمشروع StudyMate

1. افتح https://console.firebase.google.com/ واختر مشروع StudyMate.
2. أنشئ أو افتح Realtime Database.
3. من الحاسوب ثبّت FlutterFire CLI حسب تعليمات Firebase الرسمية:
   https://firebase.google.com/docs/flutter/setup
4. من مجلد المشروع شغّل:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

5. اختر مشروع Firebase الصحيح ومنصة Android. ستنشأ `lib/firebase_options.dart`.
6. افتح `lib/main.dart` وعدّل تهيئة Firebase من:

```dart
await Firebase.initializeApp();
```

إلى:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

وأضف في أعلى الملف:

```dart
import 'firebase_options.dart';
```

7. اتبع تعليمات FlutterFire لإضافة إعداد Android الخاص بـ Firebase. لا تضع مفاتيح الإدارة أو بيانات حساب الخدمة داخل التطبيق.

## 4) قواعد قاعدة البيانات

يوجد ملف `database.rules.json` كمثال لقواعد القراءة العامة والكتابة الممنوعة من التطبيق.
راجع القواعد قبل النشر. لا تستخدم Test mode أو قواعد تسمح للجميع بالكتابة.

لأنك ستضيف المحتوى من Firebase Console في البداية، يستطيع مدير المشروع إضافة البيانات من لوحة Firebase، بينما تطبيق الطلاب يقرأ الموارد فقط.

## 5) شكل بيانات الموارد

انسخ البنية الموجودة في `sample_resources.json` إلى Realtime Database، ثم استبدل الروابط التجريبية بروابط الملفات الفعلية.

كل مورد يحتوي على:
- `type`: PDF أو RESUME أو PRESENTATION أو EXAM أو GUIDE
- `title_ar` و`title_fr`
- `description_ar` و`description_fr`
- `institution`, `field`, `semester`, `module`
- `language`
- `file_url`

يفضل أن يكون لكل ملف رابط تنزيل/عرض مباشر يمكن فتحه من الهاتف. لا تعتمد على رابط صفحة معاينة Drive إذا لم يفتح الملف كما ينبغي.

## 6) بناء ملف Android APK

بعد نجاح الإعداد والتشغيل:

```bash
flutter build apk --release
```

ستجد الملف غالباً في:

`build/app/outputs/flutter-apk/app-release.apk`

لنشر التطبيق على Google Play، ستحتاج لاحقاً إلى إعداد حساب المطور، سياسة الخصوصية، واختبار التطبيق وفق متطلبات Google Play الحالية.

## 7) حدود النسخة الحالية

- لا توجد لوحة إدارة داخل التطبيق بعد؛ تتم إضافة الموارد من Firebase Console.
- لا يوجد تسجيل دخول للطلاب.
- لا يوجد تنزيل داخلي أو حفظ مفضلة أو تتبع تقدم في هذه النسخة.
- روابط الموارد تفتح عبر تطبيق خارجي مناسب.
- يجب اختبار قواعد الأمان، الروابط، عرض العربية، والأداء قبل إطلاق عام.

## 8) الهيكل الحالي

- `lib/main.dart`: واجهات التطبيق والمنطق الأساسي.
- `database.rules.json`: مثال لقواعد Realtime Database.
- `sample_resources.json`: مثال لبيانات الموارد.
