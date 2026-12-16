import 'package:firebase_auth/firebase_auth.dart';

class FoxplayAccount {
  const FoxplayAccount({
    required this.uid,
    required this.email,
    this.displayName,
  });

  final String uid;
  final String? email;
  final String? displayName;
}

abstract interface class AuthRepository {
  bool get isConfigured;
  FoxplayAccount? get currentUser;
  Stream<FoxplayAccount?> authStateChanges();
  Future<FoxplayAccount> signIn(String email, String password);
  Future<FoxplayAccount> register(String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
  Future<void> deleteAccount();
}

class UnconfiguredAuthRepository implements AuthRepository {
  const UnconfiguredAuthRepository();

  @override
  bool get isConfigured => false;

  @override
  FoxplayAccount? get currentUser => null;

  @override
  Stream<FoxplayAccount?> authStateChanges() => const Stream.empty();

  @override
  Future<FoxplayAccount> signIn(String email, String password) =>
      throw FirebaseAuthException(code: 'not-configured');

  @override
  Future<FoxplayAccount> register(String email, String password) =>
      throw FirebaseAuthException(code: 'not-configured');

  @override
  Future<void> sendPasswordReset(String email) =>
      throw FirebaseAuthException(code: 'not-configured');

  @override
  Future<void> signOut() => throw FirebaseAuthException(code: 'not-configured');

  @override
  Future<void> deleteAccount() =>
      throw FirebaseAuthException(code: 'not-configured');
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this.isConfigured,
  });

  @override
  final bool isConfigured;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  @override
  FoxplayAccount? get currentUser => _toAccount(_auth.currentUser);

  @override
  Stream<FoxplayAccount?> authStateChanges() {
    if (!isConfigured) return const Stream.empty();
    return _auth.authStateChanges().map(_toAccount);
  }

  @override
  Future<FoxplayAccount> signIn(String email, String password) async {
    _ensureConfigured();
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final account = _toAccount(credential.user);
    if (account == null) throw FirebaseAuthException(code: 'missing-user');
    return account;
  }

  @override
  Future<FoxplayAccount> register(String email, String password) async {
    _ensureConfigured();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final account = _toAccount(credential.user);
    if (account == null) throw FirebaseAuthException(code: 'missing-user');
    return account;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _ensureConfigured();
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<void> signOut() async {
    _ensureConfigured();
    await _auth.signOut();
  }

  @override
  Future<void> deleteAccount() async {
    _ensureConfigured();
    final user = _auth.currentUser;
    if (user != null) await user.delete();
  }

  void _ensureConfigured() {
    if (!isConfigured) throw FirebaseAuthException(code: 'not-configured');
  }

  static FoxplayAccount? _toAccount(User? user) {
    if (user == null) return null;
    return FoxplayAccount(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }
}
