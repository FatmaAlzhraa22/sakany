import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'mock/mock_data.dart';
import 'mock/mock_repositories.dart';
import 'models/user_model.dart';
import 'repositories/booking_repository.dart';
import 'repositories/delivery_repository.dart';
import 'repositories/technician_repository.dart';
import 'repositories/user_repository.dart';

/// الباك إند اللي التطبيق شغال عليه دلوقتي.
enum BackendMode {
  /// بيانات محلية في الذاكرة (قبل ربط Firebase).
  mock,

  /// Firestore + Firebase Auth.
  firebase,
}

/// نقطة واحدة بتجمع كل الـrepositories + المستخدم الحالي.
///
/// التطبيق بيدعو [init] في main:
/// - لو Firebase اتربط (google-services.json / GoogleService-Info.plist موجودين)
///   وفيه مستخدم مسجّل → Firestore.
/// - غير كده → بيانات محلية، والتطبيق بيفضل شغال عادي.
class AppRepositories {
  AppRepositories({
    required this.mode,
    required this.currentUser,
    required this.users,
    required this.technicians,
    required this.bookings,
    required this.deliveries,
  });

  final BackendMode mode;
  final UserModel currentUser;
  final UserRepository users;
  final TechnicianRepository technicians;
  final BookingRepository bookings;
  final DeliveryRepository deliveries;

  static AppRepositories? _instance;

  /// نسخة التطبيق الشغالة. لازم [init] تكون اتنادت الأول.
  static AppRepositories get instance {
    final instance = _instance;
    if (instance == null) {
      throw StateError(
        'AppRepositories.init() لم يتم استدعاؤه. ناديه في main قبل runApp.',
      );
    }
    return instance;
  }

  static bool get isReady => _instance != null;

  bool get isMock => mode == BackendMode.mock;

  /// يجهّز الـrepositories: Firestore لو متاح، وإلا بيانات محلية.
  static Future<AppRepositories> init({bool preferFirebase = true}) async {
    final existing = _instance;
    if (existing != null) return existing;
    if (!preferFirebase) return mock();

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        debugPrint(
          'AppRepositories: Firebase متاح بس مفيش مستخدم مسجّل، '
          'التطبيق شغال على بيانات محلية لحد ما تسجيل الدخول يتربط.',
        );
        return mock();
      }

      final users = FirestoreUserRepository();
      var profile = await users.getUser(authUser.uid);
      if (profile == null) {
        profile = UserModel(
          id: authUser.uid,
          name: authUser.displayName ?? 'مستخدم سكني',
          email: authUser.email ?? '',
          phone: authUser.phoneNumber ?? '',
          photoUrl: authUser.photoURL,
          createdAt: DateTime.now(),
        );
        await users.saveUser(profile);
      }

      return _instance = AppRepositories(
        mode: BackendMode.firebase,
        currentUser: profile,
        users: users,
        technicians: FirestoreTechnicianRepository(),
        bookings: FirestoreBookingRepository(),
        deliveries: FirestoreDeliveryRepository(),
      );
    } catch (error) {
      debugPrint(
        'AppRepositories: Firebase مش متاح ($error) — '
        'التطبيق شغال على بيانات محلية. راجع docs/BACKEND.md للربط.',
      );
      return mock();
    }
  }

  /// يعيد بناء الـrepositories على أساس المستخدم الحالي.
  /// بيتنادى بعد تسجيل الدخول أو الخروج، عشان التطبيق مايفضلش على
  /// البيانات المحلية اللي اتبنت وقت التشغيل وهو مش مسجّل.
  static Future<AppRepositories> refresh() async {
    _instance = null;
    return init();
  }

  /// وضع البيانات المحلية (بيانات جاهزة للتجربة قبل الربط).
  static AppRepositories mock() {
    return _instance = AppRepositories(
      mode: BackendMode.mock,
      currentUser: MockData.currentUser,
      users: MockUserRepository(),
      technicians: MockTechnicianRepository(),
      bookings: MockBookingRepository(),
      deliveries: MockDeliveryRepository(),
    );
  }

  /// للاختبارات: يستبدل النسخة الشغالة.
  @visibleForTesting
  static void overrideForTesting(AppRepositories repositories) {
    _instance = repositories;
  }
}
