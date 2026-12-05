import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthController extends ChangeNotifier {
  AuthController._();
  static final AuthController instance = AuthController._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _modoVisitante = false;

  User? get usuarioAtual => _auth.currentUser;
  bool get estaLogado => _auth.currentUser != null;
  bool get modoVisitante => _modoVisitante && _auth.currentUser == null;
  bool get podeAcessarApp => estaLogado || _modoVisitante;
  bool get podeAgendar => estaLogado;
  bool get suportaGooglePopup => _auth.supportsGooglePopup;
  String get uidUsuario => _auth.currentUser?.uid ?? '';
  String get emailUsuario => _auth.currentUser?.email ?? '';

  Stream<User?> get estadoAutenticacao => _auth.authStateChanges();

  void entrarComoVisitante() {
    _modoVisitante = true;
    notifyListeners();
  }

  Future<User?> entrar({
    required String email,
    required String senha,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
    _modoVisitante = false;
    notifyListeners();
    return cred.user;
  }

  Future<User?> cadastrar({
    required String email,
    required String senha,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
    _modoVisitante = false;
    notifyListeners();
    return cred.user;
  }

  Future<void> enviarRecuperacaoSenha(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<User?> entrarComGoogle([String? googleEmail]) async {
    final cred = _auth.supportsGooglePopup
        ? await _auth.signInWithGooglePopup()
        : await _auth.signInWithGoogleAccount(
            googleEmail: googleEmail ?? '',
          );
    _modoVisitante = false;
    notifyListeners();
    return cred.user;
  }

  Future<void> sair() async {
    _modoVisitante = false;
    await _auth.signOut();
    notifyListeners();
  }
}
