import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

/// فيه مستخدم مسجّل دخول (بيتحط بعد نجاح الدخول أو إنشاء الحساب).
class AuthSignedIn extends AuthState {
  final UserModel? user;

  AuthSignedIn([this.user]);
}

class AuthSignedOut extends AuthState {}

/// اتبعت إيميل استعادة كلمة المرور.
class AuthPasswordResetSent extends AuthState {
  final String email;

  AuthPasswordResetSent(this.email);
}

class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}

/// نوع الحساب اللي المستخدم بيختاره في شاشة إنشاء الحساب.
///
/// مهم: ده مش نفس [UserRole]. حقل الدور في Firestore ليه قيمتين بس
/// ('user' و 'technician') حسب firestore.rules، والفرق بين الطالب
/// وصاحب العقار بيتحدد في الشاشات اللي بتفتح، مش في حقل الدور.
enum SignupRole { student, owner, technician }

/// بيلف حوالين AuthRepository، وبيحفظ بيانات المستخدم في users/{uid}.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth, {UserRepository? users})
      : _users = users ?? FirestoreUserRepository(),
        super(AuthInitial()) {
    _subscription = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final AuthRepository _auth;

  /// مستخدمين Firestore. مش بناخد `AppRepositories.users` لأن ده بيبقى
  /// بيانات محلية لحد ما يكون فيه مستخدم مسجّل.
  final UserRepository _users;

  late final StreamSubscription<User?> _subscription;

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }

  /// بيتنادى مع كل تغيير في حالة الدخول جاي من Firebase.
  ///
  /// بنتجاهل الأحداث اللي بتيجي وسط عملية (تحميل)، لأن العملية نفسها
  /// هي اللي بتطلع الحالة النهائية. من غير كده، إنشاء الحساب بيودّي
  /// المستخدم للرئيسية قبل ما مستنده في users يتحفظ.
  void _onAuthChanged(User? user) {
    if (isClosed || state is AuthLoading) return;
    if (user == null) {
      emit(AuthSignedOut());
    } else {
      emit(AuthSignedIn());
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());

    try {
      final credential = await _auth.signIn(email: email, password: password);
      final user = await _profileFor(credential.user);
      if (!isClosed) emit(AuthSignedIn(user));
    } on FirebaseAuthException catch (e) {
      if (!isClosed) emit(AuthError(authMessageFor(e)));
    } catch (e) {
      if (!isClosed) emit(AuthError('حصلت مشكلة غير متوقعة. جرّبي تاني.'));
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
    required SignupRole role,
  }) async {
    emit(AuthLoading());

    UserCredential credential;
    try {
      credential = await _auth.signUp(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (!isClosed) emit(AuthError(authMessageFor(e)));
      return;
    } catch (e) {
      if (!isClosed) emit(AuthError('حصلت مشكلة غير متوقعة. جرّبي تاني.'));
      return;
    }

    final user = credential.user;
    if (user == null) {
      if (!isClosed) emit(AuthError('مقدرناش نعمل الحساب. جرّبي تاني.'));
      return;
    }

    // الفرق بين الطالب وصاحب العقار بيتحدد في الشاشات، مش في الدور:
    // الاتنين role = user، والفني بس role = technician.
    final profile = UserModel(
      id: user.uid,
      name: name,
      email: email,
      phone: phone,
      role: role == SignupRole.technician ? UserRole.technician : UserRole.user,
    );

    try {
      await _users.saveUser(profile);
      if (!isClosed) emit(AuthSignedIn(profile));
    } catch (error) {
      // حساب Auth اتعمل بس مستنده في users مااتحفظش. بنمسح حساب Auth
      // عشان مايفضلش مستخدم من غير بيانات، وبنطلع الخطأ للمستخدم.
      debugPrint('AuthCubit: فشل حفظ بيانات المستخدم ($error)');
      try {
        await _auth.deleteCurrentUser();
      } catch (deleteError) {
        debugPrint('AuthCubit: فشل مسح حساب Auth بعد الخطأ ($deleteError)');
      }
      if (!isClosed) {
        emit(AuthError(
          'الحساب اتعمل بس مقدرناش نحفظ بياناتك، فاتلغى. جرّبي تاني.',
        ));
      }
    }
  }

  Future<void> signOut() async {
    emit(AuthLoading());
    try {
      await _auth.signOut();
      if (!isClosed) emit(AuthSignedOut());
    } catch (e) {
      if (!isClosed) emit(AuthError('مقدرناش نخرج من الحساب. جرّبي تاني.'));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    emit(AuthLoading());

    try {
      await _auth.sendPasswordReset(email);
      if (!isClosed) emit(AuthPasswordResetSent(email));
    } on FirebaseAuthException catch (e) {
      if (!isClosed) emit(AuthError(authMessageFor(e)));
    } catch (e) {
      if (!isClosed) emit(AuthError('مقدرناش نبعت الإيميل. جرّبي تاني.'));
    }
  }

  /// بيجيب مستند المستخدم من Firestore بعد الدخول (لو موجود).
  Future<UserModel?> _profileFor(User? user) async {
    if (user == null) return null;
    try {
      return await _users.getUser(user.uid);
    } catch (error) {
      // البروفايل مش شرط لنجاح الدخول، فبنكمل من غيره.
      debugPrint('AuthCubit: مقدرناش نقرأ بيانات المستخدم ($error)');
      return null;
    }
  }
}

/// بيترجم أكواد Firebase Auth لرسائل عربية واضحة.
String authMessageFor(FirebaseAuthException error) {
  switch (error.code) {
    case 'wrong-password':
      return 'كلمة المرور غلط. جرّبي تاني.';
    case 'invalid-credential':
      return 'البريد الإلكتروني أو كلمة المرور غلط.';
    case 'user-not-found':
      return 'مفيش حساب بالبريد الإلكتروني ده.';
    case 'invalid-email':
      return 'البريد الإلكتروني مش صحيح.';
    case 'email-already-in-use':
      return 'البريد الإلكتروني ده عليه حساب بالفعل. جرّبي تسجّلي دخول.';
    case 'weak-password':
      return 'كلمة المرور ضعيفة. لازم 8 أحرف على الأقل.';
    case 'too-many-requests':
      return 'محاولات كتير في وقت قصير. استني شوية وجرّبي تاني.';
    case 'network-request-failed':
      return 'مفيش اتصال بالإنترنت. اتأكدي من الشبكة وجرّبي تاني.';
    case 'user-disabled':
      return 'الحساب ده متوقف.';
    case 'operation-not-allowed':
      return 'الدخول بالبريد الإلكتروني مش مفعّل في المشروع.';
    default:
      return error.message ?? 'حصلت مشكلة. جرّبي تاني.';
  }
}
