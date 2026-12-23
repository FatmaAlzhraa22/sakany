import 'package:firebase_auth/firebase_auth.dart';

/// عقد المصادقة: كل تعامل مع FirebaseAuth بيعدّي من هنا،
/// والشاشات والـcubits ما بيلمسوش FirebaseAuth مباشرة.
abstract class AuthRepository {
  /// المستخدم المسجّل دلوقتي، أو null لو مفيش حد مسجّل.
  User? get currentUser;

  /// بتبعت حدث كل ما حالة الدخول تتغير (دخول / خروج).
  Stream<User?> authStateChanges();

  Future<UserCredential> signIn({
    required String email,
    required String password,
  });

  Future<UserCredential> signUp({
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// بتبعت إيميل استعادة كلمة المرور.
  Future<void> sendPasswordReset(String email);

  /// بتمسح حساب Auth اللي لسه بيتعمل (لو حفظ بياناته في Firestore فشل).
  Future<void> deleteCurrentUser();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.delete();
  }
}
