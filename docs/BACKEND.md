# SAKANY — طبقة البيانات والباك إند (Firestore)

آخر تحديث: ديسمبر 2026

## 0. المشروع الحالي (بتاع الفريق) — اقرأي ده الأول

مشروع Firebase بتاع الفريق موجود بالفعل ومربوط بالريبو:

| البند | القيمة |
|---|---|
| اسم المشروع | `sakany` |
| **project ID** | **`sakany-6c07e`** |
| project number | `175211214252` |
| تطبيق Android | `com.sakany.app` — appId `1:175211214252:android:61a06b93ce8f74f4927609` |
| تطبيق iOS | `com.sakany.app` — appId `1:175211214252:ios:5773b6bccbc42708927609` |

الملفات الموجودة في الريبو:
- `android/app/google-services.json` (Android)
- `lib/firebase_options.dart` (كل المنصات، بيتولّد بـ`flutterfire configure`)
- `firebase.json` (إعداد flutterfire)
- `firestore.rules` + `firestore.indexes.json` (الأمان والفهارس — لازم تترفع للمشروع، شوفي 4.7)
- `GoogleService-Info.plist` لسه مش في الريبو: اتنزّليه من Project settings → Your apps → تطبيق iOS، وحطيه في `ios/Runner/`.

> مشروع تاني باسم `sakany-51e90` اتعمل بالغلط على نفس الحساب ومش مستخدم في التطبيق. الأفضل مسحه من الـConsole (Project settings → General → Delete project) — المسح مش رجعي.

الملف ده بيشرح:
1. البنية الجديدة لطبقة البيانات في التطبيق.
2. شكل البيانات (Schema) في Firestore بالتفصيل.
3. خطوات إنشاء مشروع Firebase وربطه بالتطبيق من الأول.
4. إزاي ترفعي الـrules والـindexes.
5. إزاي تختبرى إن كل حاجة شغالة.

---

## 1. الوضع الحالي: التطبيق شغال ببيانات محلية

`lib/main.dart` بيعمل خطوتين:

```dart
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
await AppRepositories.init();
```

- الأولى بتربط مشروع الفريق (`sakany-6c07e`) باستخدام `lib/firebase_options.dart` — يعني Firebase شغال حتى قبل ما ملفات `google-services` تتظبط.
- التانية `AppRepositories.init()` بتختار مصدر البيانات:
  1. فيه مستخدم مسجّل في Firebase Auth → **Firestore**.
  2. مفيش مستخدم مسجّل (شاشات الأوث لسه مش مربوطة) أو Firebase فشل → **بيانات محلية (mock)** والتطبيق بيكمل عادي، ورسالة توضيحية بتطلع في الـdebug console.

وفي الحالتين الشاشات شغالة: نفس الـinterfaces، والـcubits (flutter_bloc) بتلف حوالين نفس الـrepositories.

كل الشاشات بتتعامل مع **واجهات (abstract)** مش مع Firestore مباشرة:

| الواجهة | الملف | تنفيذ Firestore | تنفيذ محلي |
|---|---|---|---|
| `TechnicianRepository` | `lib/data/repositories/technician_repository.dart` | `FirestoreTechnicianRepository` | `MockTechnicianRepository` |
| `BookingRepository` | `lib/data/repositories/booking_repository.dart` | `FirestoreBookingRepository` | `MockBookingRepository` |
| `DeliveryRepository` | `lib/data/repositories/delivery_repository.dart` | `FirestoreDeliveryRepository` | `MockDeliveryRepository` |
| `UserRepository` | `lib/data/repositories/user_repository.dart` | `FirestoreUserRepository` | `MockUserRepository` |

### طبقة الـcubits (شغل أميرة)

الـcubits في `lib/logic/cubits/` بتلف حوالين نفس الـrepositories، مش بتبني طبقة بيانات تانية:

| Cubit | بيعتمد على |
|---|---|
| `UserCubit` | `UserRepository` |
| `RequestCubit` | `BookingRepository` (الحجوزات = `RequestModel`) |
| `ReviewCubit` | `TechnicianRepository` |
| `ApartmentCubit` | `ApartmentRepository` (شقق — شغل أميرة، مستقل) |
| `MessageCubit` | `MessageRepository` (رسائل — شغل أميرة، مستقل) |

أسماء الموديلات موحّدة: `RequestModel` (الحجز)، `UserModel` (المستخدم)، `ReviewModel` (التقييم) —
دول نفس الكلاسات اللي الشاشات بتستخدمها، مش نسخة تانية.

يعني عشان تربطي Firebase: مش بتلمسي أي شاشة — بس بتضيفي ملفات الإعداد، والتبديل بيحصل لوحده.

### الملفات

```
lib/data/
├── app_repositories.dart          ← نقطة التبديل بين Firestore والبيانات المحلية
├── models/
│   ├── app_user.dart              ← AppUser + UserRole
│   ├── technician.dart            ← Technician (الفني)
│   ├── service_category.dart      ← ServiceCategory (تصنيف الخدمة)
│   ├── booking.dart               ← Booking + BookingStatus
│   ├── delivery_request.dart      ← DeliveryRequest + DeliveryStatus
│   ├── review.dart                ← Review (تقييم)
│   └── firestore_utils.dart       ← تحويل قيم Firestore لأنواع Dart بأمان
├── repositories/                  ← الواجهات + تنفيذ Firestore
└── mock/
    ├── mock_data.dart             ← البيانات الوهمية (9 فنيين، حجوزات، توصيل، تقييمات)
    └── mock_repositories.dart     ← تنفيذ في الذاكرة بنفس شكل Firestore
```

كل موديل فيه:
- `fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc)`
- `fromMap(Map<String, dynamic> data, {String id})` — مفيدة للاختبارات
- `toFirestore() → Map<String, Object?>`
- `copyWith(...)`

---

## 2. شكل البيانات في Firestore (Schema)

كل التواريخ `Timestamp`، وكل الحالات متخزنة كنص بنفس اسم الـenum في Dart
(مثلاً `"pending"`, `"onTheWay"`).

### 2.1 `users/{uid}`

مستند لكل مستخدم، الـ`uid` هو نفسه `uid` بتاع Firebase Auth.

| الحقل | النوع | ملاحظات |
|---|---|---|
| `name` | string | اسم المستخدم |
| `email` | string | |
| `phone` | string | |
| `role` | string | `user` \| `technician` \| `admin` |
| `technicianId` | string? | لو المستخدم عنده بروفايل فني (FK لـ`technicians`) |
| `photoUrl` | string? | |
| `address` | string | عنوان الخدمة الافتراضي |
| `createdAt` | timestamp | |

```json
{
  "name": "طارق منصور",
  "email": "tarek@example.com",
  "phone": "01000000000",
  "role": "technician",
  "technicianId": "tech_tarek",
  "photoUrl": null,
  "address": "حي النخيل، شارع الأمير فيصل، عمارة 14، شقة 28",
  "createdAt": "2026-01-12T00:00:00Z"
}
```

### 2.2 `technicians/{technicianId}`

| الحقل | النوع | ملاحظات |
|---|---|---|
| `ownerId` | string | **uid** صاحب البروفايل — الـrules بتعتمد عليه |
| `name` | string | |
| `headline` | string | الوصف القصير ("يساعد في السباكة") |
| `bio` | string | النبذة المهنية |
| `tag` | string | "من الجيران" / "سريع الرد" ... |
| `categoryIds` | array<string> | `plumbing` \| `electricity` \| `carpentry` \| `delivery` |
| `skills` | array<string> | الخدمات اللي بيقدمها |
| `hourlyRate` | number | سعر الساعة |
| `rating` | number | متوسط التقييم (0-5) — بيتحدّث من الـbackend |
| `reviewsCount` | number | عدد التقييمات |
| `experienceYears` | number | سنين الخبرة |
| `completedJobs` | number | مهام مكتملة |
| `responseMinutes` | number | سرعة الرد بالدقايق |
| `photoUrl` | string? | رابط صورة (أو مسار asset) |
| `gallery` | array<string> | صور معرض الأعمال |
| `workingHours` | map<string,string> | `{"السبت": "8:00 ص - 6:00 م"}` |
| `area` | string | المنطقة |
| `isAvailableToday` | bool | متاح النهارده |
| `isFastResponder` | bool | بيرد بسرعة |
| `acceptsScheduled` | bool | بيقبل مواعيد محددة |
| `isVerified` | bool | موثّق |
| `createdAt` / `updatedAt` | timestamp | |

### 2.3 `serviceCategories/{categoryId}`

| الحقل | النوع |
|---|---|
| `name` | string |
| `description` | string |
| `icon` | string (`plumbing` / `electricity` / `carpentry` / `delivery`) |
| `sortOrder` | number |
| `isActive` | bool |

### 2.4 `bookings/{bookingId}`

| الحقل | النوع | ملاحظات |
|---|---|---|
| `userId` | string | uid صاحب الطلب |
| `userName` | string | |
| `technicianId` | string | FK لـ`technicians` |
| `technicianName` | string | مخزّن للعرض السريع |
| `technicianPhotoUrl` | string? | |
| `categoryId` | string | `plumbing` ... |
| `categoryName` | string | |
| `serviceType` | string | نوع المشكلة |
| `description` | string | وصف المشكلة |
| `address` | string | عنوان الخدمة |
| `timeSlot` | string | "10:00 ص" |
| `photos` | array<string> | |
| `estimatedPrice` | number | |
| `status` | string | `pending` \| `accepted` \| `onTheWay` \| `completed` \| `cancelled` |
| `scheduledDate` | timestamp | |
| `createdAt` / `updatedAt` | timestamp | |

### 2.5 `deliveryRequests/{deliveryId}`

| الحقل | النوع | ملاحظات |
|---|---|---|
| `userId` | string | صاحب الطلب |
| `requesterName` | string | |
| `technicianId` | string? | الفني المسؤول (اختياري) |
| `technicianName` | string | |
| `itemDescription` | string | |
| `itemCount` | number | |
| `pickupAddress` | string | |
| `dropoffAddress` | string | |
| `contactPhone` | string | |
| `notes` | string | |
| `fee` | number | أجرة التوصيل |
| `status` | string | `pending` \| `accepted` \| `pickedUp` \| `delivered` \| `cancelled` |
| `scheduledAt` | timestamp? | |
| `createdAt` / `updatedAt` | timestamp | |

### 2.6 `reviews/{reviewId}`

| الحقل | النوع | ملاحظات |
|---|---|---|
| `technicianId` | string | |
| `bookingId` | string? | لازم يكون حجز مكتمل بتاع نفس المستخدم (شرط في الـrules) |
| `userId` | string | |
| `userName` | string | |
| `rating` | number | 1-5 |
| `comment` | string | |
| `createdAt` | timestamp | |

---

## 3. الاستعلامات والـindexes

الاستعلامات المستخدمة في الكود، وكل واحد محتاج index مركّب
(موجود في `firestore.indexes.json`):

| الاستعلام | Index مطلوب |
|---|---|
| فنيين تصنيف معيّن مرتبين بالتقييم | `technicians`: `categoryIds` (CONTAINS) + `rating` (DESC) |
| حجوزات المستخدم | `bookings`: `userId` + `createdAt` (DESC) |
| حجوزات الفني | `bookings`: `technicianId` + `createdAt` (DESC) |
| طلبات التوصيل بتاعة المستخدم | `deliveryRequests`: `userId` + `createdAt` (DESC) |
| تقييمات الفني | `reviews`: `technicianId` + `createdAt` (DESC) |
| تصنيفات الخدمة المفعّلة | `serviceCategories`: `isActive` + `sortOrder` |

---

## 4. خطوات إنشاء مشروع Firebase (مرجع)

> **مش محتاجة تعملي ده تاني** — المشروع موجود (`sakany-6c07e`) وملفاته في الريبو.
> القسم ده مرجع لو احتجتوا تعيدوا الإنشاء من الأول، أو تعملوا مشروع تاني (نسخة تجريبية مثلًا).

> لازم حساب Google. الخطوات دي مرة واحدة بس، والنتيجة ملفات وإعدادات في الريبو.

### 4.1 إنشاء المشروع

1. افتحي <https://console.firebase.google.com>.
2. **Add project** → اسم المشروع: `sakany`.
3. Google Analytics: مش لازم (تقدري تقفليها).
4. **Create project** واستني لحد ما يخلص.

### 4.2 إضافة تطبيق Android

1. من صفحة المشروع → أيقونة **Android**.
2. **Android package name**: `com.sakany.app` (لازم يكون مطابق للي في `android/app/build.gradle.kts`).
3. App nickname: `sakany-android` (اختياري).
4. Debug signing certificate: مش لازم دلوقتي.
5. **Register app** → نزّلي `google-services.json`.
6. حطيه في: **`android/app/google-services.json`** (جوّه `app` مش جوّه `android`).

### 4.3 إضافة تطبيق iOS

1. من صفحة المشروع → أيقونة **iOS**.
2. **Bundle ID**: `com.sakany.app` (نفس القيمة اللي في Xcode بتاع `ios/Runner`).
3. **Register app** → نزّلي `GoogleService-Info.plist`.
4. حطيه في: **`ios/Runner/GoogleService-Info.plist`** (وبتأكدي إنه مضاف للـRunner target في Xcode).

### 4.4 تشغيل Firestore

1. من القايمة الجانبية → **Build → Firestore Database** → **Create database**.
2. **Production mode** (مش test mode — الـrules بتاعتنا في الريبو).
3. Location: **`me-central1` (Doha)** أو **`europe-west1` (Belgium)** — الأقرب لمصر. ⚠️ المكان **ما يتغيرش بعد الإنشاء**.

### 4.5 تشغيل تسجيل الدخول

1. **Build → Authentication → Get started**.
2. **Sign-in method → Email/Password → Enable**.
3. (اختياري) Google sign-in لو هتضيفي زر "الدخول بجوجل".

### 4.6 `flutterfire configure` (اتعمل بالفعل — مرجع)

بدل الخطوات اليدوية فوق، تقدري تعمليها بأمر واحد:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=sakany
```

الأمر بيسألك تختاري المنصات (Android / iOS)، وبيولّد:
- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

لو استخدمتي `flutterfire configure`، في `main.dart` اعملي:

```dart
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

بدل `await Firebase.initializeApp();` في `AppRepositories.init()`.

> ملاحظة: `AppRepositories.init()` حاليًا بتنادي `Firebase.initializeApp()` من غير options،
> وده شغال على Android/iOS لما ملفات `google-services` موجودة. لو استخدمتي
> `firebase_options.dart` عدّلي السطر ده في `lib/data/app_repositories.dart`.

### 4.7 رفع الـrules والـindexes

**بالـCLI (الأفضل):**

```bash
npm install -g firebase-tools
firebase login
firebase use --add          # اختاري مشروع sakany
firebase deploy --only firestore:rules,firestore:indexes
```

**من الـConsole (لو الـCLI مش متاح):**

- Rules: **Firestore Database → Rules** → الصقي محتوى `firestore.rules` → **Publish**.
- Indexes: **Firestore Database → Indexes** → **Create index** لكل صف في الجدول اللي فوق
  (نفس الحقول والترتيب اللي في `firestore.indexes.json`).

### 4.8 إدخال بيانات البداية

التصنيفات لازم تتضاف مرة واحدة (الشاشات بتقراها من `serviceCategories`):

| id | name | icon | sortOrder |
|---|---|---|---|
| `plumbing` | السباكة | `plumbing` | 1 |
| `electricity` | الكهرباء | `electricity` | 2 |
| `carpentry` | النجارة | `carpentry` | 3 |
| `delivery` | التوصيل | `delivery` | 4 |

كلهم بـ`isActive: true`.

الفنيين: ممكن تضيفي 3-4 فنيين من الـConsole بنفس الحقول اللي في القسم 2.2،
مع `ownerId` = uid مستخدم حقيقي (اعملي حساب من شاشة التسجيل الأول، وبعدها
حطي الـuid في `ownerId` عشان الفني يقدر يعدّل بروفايله).

---

## 5. إزاي تختبرى إن كل حاجة شغالة

### 5.1 قبل ربط Firebase (بيانات محلية)

```bash
flutter pub get
flutter analyze      # لازم يطلع 0 errors
flutter test
flutter run
```

المتوقع: التطبيق بيفتح عادي، شاشات السباكة/الكهرباء/النجارة بتعرض الفنيين،
"طلباتي" فيها 3 طلبات، "قسم التوصيل" فيه طلبين، وبروفايل الفني فيه تقييمات.

### 5.2 بعد الربط

1. `flutter run` وشوفي الـconsole: مفيش رسالة "Firebase مش متاح".
2. اعتبري أي رسالة `permission-denied` = rules أو تسجيل دخول ناقص.
3. اعتبري أي رسالة `The query requires an index` = index ناقص (الرسالة فيها لينك
   بيعمل الـindex بضغطة واحدة — اضغطي عليه).
4. اعتبري أي رسالة `failed-precondition` = ترتيب أو اسم collection غلط.

### 5.3 اختبار الـrules (مهم)

| التجربة | المتوقع |
|---|---|
| مستخدم A يقرأ `technicians` | ✅ مسموح |
| مستخدم A يعدّل بروفايل فني مش بتاعه | ❌ `permission-denied` |
| الفني يعدّل `rating` في بروفايله | ❌ `permission-denied` |
| الفني يعدّل `bio` / `hourlyRate` / `skills` | ✅ مسموح |
| مستخدم A يقرأ حجوزات مستخدم B | ❌ `permission-denied` |
| الفني يقرأ حجز عليه | ✅ مسموح |
| مستخدم يكتب تقييم على حجز مش بتاعه أو مش مكتمل | ❌ `permission-denied` |
| أي حد يكتب في `serviceCategories` من التطبيق | ❌ `permission-denied` |

### 5.4 اختبار الشاشات الجديدة

- **تعديل بروفايل الفني**: افتحي بروفايل الفني اللي `technicianId` بتاعه = صاحب
  الحساب (في الوضع المحلي: طارق منصور) → أيقونة القلم في الـAppBar → عدّلي
  النبذة/الخدمات/السعر/المواعيد → حفظ → البيانات بتظهر فورًا في البروفايل.
- **قسم التوصيل**: "طلباتي" → كارت "قسم التوصيل" → قايمة الطلبات والفلاتر →
  اضغطي على طلب → التفاصيل والحالة، وإلغاء لو لسه قيد الانتظار.

---

## 6. اللي لسه ناقص (مش ضمن المطلوب الحالي)

- **رفع الصور**: محتاج Firebase Storage. دلوقتي الصورة بتتخزن كرابط (URL) في
  `photoUrl`، وشاشة التعديل بتقبل رابط.
- **الشات/الرسائل**: شاشة الرسائل بتعرض المحادثات من الحجوزات (آخر طلب وحالته).
  الرسائل نفسها محتاجة `conversations` + `messages` collections وrules ليها.
- **تسجيل الدخول**: شاشات الأوث لسه static (شغل فريق تاني). أول ما تتوصل
  بـ`FirebaseAuth`، `AppRepositories.init()` هيلقط المستخدم تلقائيًا وينتقل
  على Firestore.
- **دوال الـbackend** (Cloud Functions): تحديث `rating` و`reviewsCount` على
  الفني بعد كل تقييم، وإشعارات تغيير حالة الطلب.
- **قسم التوصيل — إنشاء طلب من التطبيق**: الموديل والـrepository فيهم
  `createDelivery` جاهزة، بس مفيش شاشة "طلب توصيل جديد" في المطلوب الحالي.
