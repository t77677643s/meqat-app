# دليل تفعيل Google Sign-In والمزامنة السحابية (Firebase) لتطبيق ميقات

تم دمج **Firebase Core** و**Firebase Authentication** و**Google Sign-In 7.2** و**Cloud Firestore** بالكامل داخل كود التطبيق، مع قواعد أمان `firestore.rules` جاهزة لعزل بيانات كل مستخدم عن الآخرين.

> **ملاحظة مهمة:** يعمل التطبيق حالياً بالكامل دون إنترنت في **وضع الزائر** (SQLite محلي دائم على الهاتف + نسخ احتياطي واستعادة JSON + تقارير PDF وExcel). لتفعيل تسجيل الدخول بحساب Google والمزامنة السحابية، أكمل الخطوات التالية:

## 1. إنشاء مشروع Firebase
1. افتح [Firebase Console](https://console.firebase.google.com).
2. أنشئ مشروعاً جديداً (مثلاً: `meqat-app`).
3. أضف تطبيق Android باستخدام اسم الحزمة (Package Name):
   ```
   com.meqat.meqat_app
   ```

## 2. إضافة بصمة SHA-1 (ضرورية لتسجيل الدخول بحساب Google)
شغّل هذا الأمر للحصول على SHA-1 لمفتاح التطوير (أو لمفتاح الإصدار الخاص بك):
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```
انسخ قيمة `SHA1` وأضفها داخل:
`Project Settings -> General -> Your apps -> Android app -> Add fingerprint`.

## 3. تحميل ملف `google-services.json`
1. حمّل ملف `google-services.json` من Firebase Console.
2. ضعه في المسار:
   ```
   android/app/google-services.json
   ```
3. أضف إضافة Google Services إلى `android/settings.gradle.kts` ضمن `plugins`:
   ```kotlin
   id("com.google.gms.google-services") version "4.4.2" apply false
   ```
4. وفعّلها في `android/app/build.gradle.kts` ضمن `plugins`:
   ```kotlin
   id("com.google.gms.google-services")
   ```

## 4. تفعيل المصادقة وقاعدة البيانات
1. من Firebase Console افتح **Authentication -> Sign-in method** وفعّل **Google**.
2. افتح **Firestore Database** وأنشئ قاعدة بيانات (Production mode).
3. انسخ محتوى الملف `firestore.rules` الموجود في جذر المشروع إلى تبويب **Rules** ثم اضغط **Publish**.

## 5. إعادة بناء ملف APK
```bash
flutter clean
flutter pub get
flutter build apk --release
```

بعد ذلك سيعمل زر **تسجيل الدخول بحساب Google** وزر **ربط حساب Google ونقل بيانات الزائر** والمزامنة السحابية التلقائية فورياً!
