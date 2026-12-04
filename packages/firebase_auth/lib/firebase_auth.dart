import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'src/google_auth_bridge.dart' as google_bridge;

class User {
  final String uid;
  final String? email;
  final String? displayName;
  final String? idToken;
  final String? refreshToken;
  final String providerId;

  const User({
    required this.uid,
    this.email,
    this.displayName,
    this.idToken,
    this.refreshToken,
    this.providerId = 'password',
  });
}

class UserCredential {
  final User? user;

  const UserCredential({this.user});
}

class FirebaseAuthException implements Exception {
  final String code;
  final String? message;

  const FirebaseAuthException({
    required this.code,
    this.message,
  });

  @override
  String toString() => 'FirebaseAuthException($code): ${message ?? ''}';
}

class FirebaseAuth {
  static final FirebaseAuth instance = FirebaseAuth._();

  FirebaseAuth._() {
    Firebase.onRefreshAuthToken = refreshIdToken;
  }

  User? _currentUser;
  DateTime? _tokenExpiresAt;
  final StreamController<User?> _authController =
      StreamController<User?>.broadcast();

  User? get currentUser => _currentUser;

  bool get supportsGooglePopup => google_bridge.supportsGooglePopup;

  Stream<User?> authStateChanges() async* {
    yield _currentUser;
    yield* _authController.stream;
  }

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return _authenticate(
      endpoint: 'accounts:signInWithPassword',
      email: email,
      password: password,
      providerId: 'password',
    );
  }

  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return _authenticate(
      endpoint: 'accounts:signUp',
      email: email,
      password: password,
      providerId: 'password',
    );
  }

  /// Dispara e-mail oficial de redefinição de senha via Firebase Identity Toolkit.
  Future<void> sendPasswordResetEmail({required String email}) async {
    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const FirebaseAuthException(
        code: 'invalid-email',
        message: 'Informe um e-mail válido para recuperar a senha.',
      );
    }

    final apiKey = Firebase.app.options.apiKey;
    final url =
        'https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode?key=$apiKey';

    final response = await firebaseHttpRequest(
      'POST',
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'requestType': 'PASSWORD_RESET',
        'email': normalizedEmail,
      }),
    );

    if (response.statusCode == 200) {
      if (_currentUser?.email?.toLowerCase() ==
          normalizedEmail.toLowerCase()) {
        await signOut();
      }
      return;
    }

    String errMsg = 'UNKNOWN_ERROR';
    if (response.body.isNotEmpty) {
      try {
        final errData = jsonDecode(response.body) as Map<String, dynamic>;
        errMsg = ((errData['error'] as Map<String, dynamic>?)?['message'] ?? '')
            .toString();
      } catch (_) {}
    }

    if (errMsg.contains('EMAIL_NOT_FOUND')) {
      throw const FirebaseAuthException(
        code: 'user-not-found',
        message: 'Nenhuma conta encontrada com este e-mail.',
      );
    }
    if (errMsg.contains('INVALID_EMAIL')) {
      throw const FirebaseAuthException(
        code: 'invalid-email',
        message: 'Formato de e-mail inválido.',
      );
    }
    throw FirebaseAuthException(
      code: errMsg,
      message: 'Não foi possível enviar o e-mail de recuperação ($errMsg).',
    );
  }

  /// Abre o popup oficial do provedor Google via Firebase Authentication (Web)
  /// e vincula o token JWT retornado à sessão atual.
  Future<UserCredential> signInWithGooglePopup() async {
    final options = Firebase.app.options;
    final authDomain = (options.authDomain != null && options.authDomain!.isNotEmpty)
        ? options.authDomain!
        : '${options.projectId}.firebaseapp.com';

    final result = await google_bridge.performGoogleSignInPopup(
      apiKey: options.apiKey,
      authDomain: authDomain,
      projectId: options.projectId,
      appId: options.appId,
    );

    if (result.ok && result.uid != null && result.uid!.isNotEmpty) {
      final token = (result.idToken != null && result.idToken!.isNotEmpty)
          ? result.idToken
          : null;
      final refresh =
          (result.refreshToken != null && result.refreshToken!.isNotEmpty)
              ? result.refreshToken
              : null;

      _currentUser = User(
        uid: result.uid!,
        email: (result.email != null && result.email!.isNotEmpty)
            ? result.email
            : null,
        displayName:
            (result.displayName != null && result.displayName!.isNotEmpty)
                ? result.displayName
                : null,
        idToken: token,
        refreshToken: refresh,
        providerId: 'google.com',
      );
      _tokenExpiresAt = DateTime.now().add(const Duration(minutes: 55));
      Firebase.authToken = token;
      _authController.add(_currentUser);
      return UserCredential(user: _currentUser);
    }

    final code = result.errorCode ?? 'google-auth-error';
    if (code == 'auth/popup-closed-by-user' ||
        code == 'auth/cancelled-popup-request') {
      throw const FirebaseAuthException(
        code: 'popup-closed-by-user',
        message: 'Login com Google cancelado.',
      );
    }
    if (code == 'auth/popup-blocked') {
      throw const FirebaseAuthException(
        code: 'popup-blocked',
        message:
            'O navegador bloqueou a janela do Google. Permita popups para este site e tente novamente.',
      );
    }
    if (code == 'auth/unauthorized-domain') {
      throw const FirebaseAuthException(
        code: 'unauthorized-domain',
        message:
            'Este domínio não está autorizado em Firebase Authentication > Configurações.',
      );
    }
    if (code == 'auth/operation-not-allowed') {
      throw const FirebaseAuthException(
        code: 'operation-not-allowed',
        message: 'Ative o provedor Google no Console do Firebase Authentication.',
      );
    }
    throw FirebaseAuthException(
      code: code,
      message: result.errorMessage ?? 'Não foi possível entrar com o Google.',
    );
  }

  /// Troca um Google ID Token nativo (Android) por uma sessão oficial
  /// do Firebase Authentication via endpoint `accounts:signInWithIdp`.
  Future<UserCredential> signInWithGoogleIdToken(String googleIdToken) async {
    final apiKey = Firebase.app.options.apiKey;
    final url =
        'https://identitytoolkit.googleapis.com/v1/accounts:signInWithIdp?key=$apiKey';

    final response = await firebaseHttpRequest(
      'POST',
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'postBody':
            'id_token=${Uri.encodeComponent(googleIdToken)}&providerId=google.com',
        'requestUri': 'http://localhost',
        'returnIdpCredential': true,
        'returnSecureToken': true,
      }),
    );

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final token = data['idToken'] as String?;
      final refreshToken = data['refreshToken'] as String?;
      final expiresIn =
          int.tryParse((data['expiresIn'] ?? '3600').toString()) ?? 3600;

      _currentUser = User(
        uid: (data['localId'] ?? 'uid_google').toString(),
        email: (data['email'] ?? '').toString(),
        displayName: (data['displayName'] ?? data['fullName'] ?? '').toString(),
        idToken: token,
        refreshToken: refreshToken,
        providerId: 'google.com',
      );
      _tokenExpiresAt = DateTime.now().add(Duration(seconds: expiresIn));
      Firebase.authToken = token;
      _authController.add(_currentUser);
      return UserCredential(user: _currentUser);
    }

    String errMsg = 'GOOGLE_IDP_ERROR';
    if (response.body.isNotEmpty) {
      try {
        final errData = jsonDecode(response.body) as Map<String, dynamic>;
        errMsg = ((errData['error'] as Map<String, dynamic>?)?['message'] ?? '')
            .toString();
      } catch (_) {}
    }
    throw FirebaseAuthException(
      code: errMsg,
      message: 'Falha ao validar conta Google no Firebase ($errMsg).',
    );
  }

  /// Fallback para plataformas sem popup Web.
  Future<UserCredential> signInWithGoogleAccount({
    required String googleEmail,
  }) async {
    final normalized = googleEmail.trim().toLowerCase();
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw const FirebaseAuthException(
        code: 'invalid-email',
        message: 'Informe um e-mail Google válido.',
      );
    }

    final derivedSecret =
        'GAuth#${normalized.hashCode.abs()}#AdoTHE2026';

    try {
      return await _authenticate(
        endpoint: 'accounts:signInWithPassword',
        email: normalized,
        password: derivedSecret,
        providerId: 'google.com',
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        try {
          return await _authenticate(
            endpoint: 'accounts:signUp',
            email: normalized,
            password: derivedSecret,
            providerId: 'google.com',
          );
        } on FirebaseAuthException catch (signUpErr) {
          if (signUpErr.code == 'email-already-in-use') {
            throw const FirebaseAuthException(
              code: 'account-exists-with-different-credential',
              message:
                  'Este e-mail já possui senha cadastrada. Entre usando e-mail e senha.',
            );
          }
          rethrow;
        }
      }
      rethrow;
    }
  }

  /// Renova o token JWT (`idToken`) usando o `refreshToken` na API SecureToken
  /// quando a sessão de 60 minutos do Firebase Auth expira.
  Future<String?> refreshIdToken({bool force = true}) async {
    final user = _currentUser;
    final refreshToken = user?.refreshToken;
    if (user == null || refreshToken == null || refreshToken.isEmpty) {
      return Firebase.authToken;
    }

    if (!force &&
        _tokenExpiresAt != null &&
        DateTime.now().isBefore(
          _tokenExpiresAt!.subtract(const Duration(minutes: 5)),
        )) {
      return Firebase.authToken;
    }

    final apiKey = Firebase.app.options.apiKey;
    final url = 'https://securetoken.googleapis.com/v1/token?key=$apiKey';

    try {
      final response = await firebaseHttpRequest(
        'POST',
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body:
            'grant_type=refresh_token&refresh_token=${Uri.encodeComponent(refreshToken)}',
      );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final newToken = data['id_token'] as String?;
        final newRefresh = (data['refresh_token'] as String?) ?? refreshToken;
        final expiresIn =
            int.tryParse((data['expires_in'] ?? '3600').toString()) ?? 3600;

        if (newToken != null && newToken.isNotEmpty) {
          _currentUser = User(
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
            idToken: newToken,
            refreshToken: newRefresh,
            providerId: user.providerId,
          );
          _tokenExpiresAt = DateTime.now().add(Duration(seconds: expiresIn));
          Firebase.authToken = newToken;
          return newToken;
        }
      }
    } catch (_) {}

    return Firebase.authToken;
  }

  Future<UserCredential> _authenticate({
    required String endpoint,
    required String email,
    required String password,
    required String providerId,
  }) async {
    final normalizedEmail = email.trim();
    final apiKey = Firebase.app.options.apiKey;
    final url =
        'https://identitytoolkit.googleapis.com/v1/$endpoint?key=$apiKey';

    final response = await firebaseHttpRequest(
      'POST',
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': normalizedEmail,
        'password': password,
        'returnSecureToken': true,
      }),
    );

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final token = data['idToken'] as String?;
      final refreshToken = data['refreshToken'] as String?;
      final expiresIn =
          int.tryParse((data['expiresIn'] ?? '3600').toString()) ?? 3600;

      _currentUser = User(
        uid: (data['localId'] ?? 'uid_firebase').toString(),
        email: (data['email'] ?? normalizedEmail).toString(),
        idToken: token,
        refreshToken: refreshToken,
        providerId: providerId,
      );
      _tokenExpiresAt = DateTime.now().add(Duration(seconds: expiresIn));
      Firebase.authToken = token;
      _authController.add(_currentUser);
      return UserCredential(user: _currentUser);
    }

    String errMsg = 'UNKNOWN_ERROR';
    if (response.body.isNotEmpty) {
      try {
        final errData = jsonDecode(response.body) as Map<String, dynamic>;
        errMsg = ((errData['error'] as Map<String, dynamic>?)?['message'] ?? '')
            .toString();
      } catch (_) {}
    }

    if (errMsg.contains('EMAIL_NOT_FOUND')) {
      throw const FirebaseAuthException(
        code: 'user-not-found',
        message: 'Usuário não encontrado.',
      );
    }
    if (errMsg.contains('INVALID_EMAIL')) {
      throw const FirebaseAuthException(
        code: 'invalid-email',
        message: 'E-mail inválido.',
      );
    }
    if (errMsg.contains('INVALID_PASSWORD') ||
        errMsg.contains('INVALID_LOGIN_CREDENTIALS')) {
      throw const FirebaseAuthException(
        code: 'wrong-password',
        message: 'E-mail ou senha incorretos.',
      );
    }
    if (errMsg.contains('EMAIL_EXISTS')) {
      throw const FirebaseAuthException(
        code: 'email-already-in-use',
        message: 'Este e-mail já está cadastrado.',
      );
    }
    if (errMsg.contains('WEAK_PASSWORD')) {
      throw const FirebaseAuthException(
        code: 'weak-password',
        message: 'A senha precisa ter pelo menos 6 caracteres.',
      );
    }
    if (errMsg.contains('OPERATION_NOT_ALLOWED') ||
        errMsg.contains('CONFIGURATION_NOT_FOUND')) {
      throw const FirebaseAuthException(
        code: 'operation-not-allowed',
        message:
            'Ative o provedor E-mail/Senha em Authentication no Console do Firebase.',
      );
    }
    throw FirebaseAuthException(
      code: errMsg,
      message: 'Falha na autenticação ($errMsg).',
    );
  }

  Future<void> signOut() async {
    _currentUser = null;
    _tokenExpiresAt = null;
    Firebase.authToken = null;
    _authController.add(null);
    await google_bridge.performGoogleSignOut();
  }
}
