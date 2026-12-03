import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../utils/validators.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();
  final _confirmarSenhaCtrl = TextEditingController();
  final AuthController _authController = AuthController.instance;

  bool _modoCadastro = false;
  bool _ocultarSenha = true;
  bool _carregando = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    _confirmarSenhaCtrl.dispose();
    super.dispose();
  }

  void _mostrarAviso(String mensagem, {bool erro = true}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro ? Colors.redAccent : const Color(0xFF5B21B6),
      ),
    );
  }

  Future<void> _submeter() async {
    if (!_formKey.currentState!.validate() || _carregando) return;
    FocusScope.of(context).unfocus();

    setState(() => _carregando = true);
    try {
      final user = _modoCadastro
          ? await _authController.cadastrar(
              email: _emailCtrl.text,
              senha: _senhaCtrl.text,
            )
          : await _authController.entrar(
              email: _emailCtrl.text,
              senha: _senhaCtrl.text,
            );

      if (user != null && mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/home', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      _mostrarAviso(e.message ?? 'Erro na autenticação (${e.code}).');
    } catch (e) {
      _mostrarAviso('Não foi possível conectar ao Firebase Auth: $e');
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  Future<void> _abrirRecuperacaoSenha() async {
    FocusScope.of(context).unfocus();
    String emailInformado = _emailCtrl.text.trim();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Recuperar senha'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informe seu e-mail cadastrado para receber o link de redefinição de senha:',
              style: TextStyle(fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: emailInformado,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onChanged: (valor) => emailInformado = valor,
              onFieldSubmitted: (_) => Navigator.pop(ctx, true),
              decoration: const InputDecoration(
                labelText: 'E-mail',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enviar link'),
          ),
        ],
      ),
    );

    final email = emailInformado.trim();
    if (confirmar != true || !mounted) return;

    try {
      await _authController.enviarRecuperacaoSenha(email);
      if (!mounted) return;
      setState(() {
        _emailCtrl.text = email;
        _senhaCtrl.clear();
        _confirmarSenhaCtrl.clear();
      });
      _mostrarAviso(
        'Link enviado para $email! Após redefinir a senha no e-mail, digite a nova senha aqui.',
        erro: false,
      );
    } on FirebaseAuthException catch (e) {
      _mostrarAviso(e.message ?? 'Falha ao enviar recuperação.');
    }
  }

  Future<void> _abrirLoginGoogle() async {
    if (_carregando) return;
    FocusScope.of(context).unfocus();

    if (_authController.suportaGooglePopup) {
      setState(() => _carregando = true);
      try {
        final user = await _authController.entrarComGoogle();
        if (user != null && mounted) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/home', (route) => false);
        }
      } on FirebaseAuthException catch (e) {
        if (!mounted || e.code == 'popup-closed-by-user') return;
        _mostrarAviso(e.message ?? 'Falha ao autenticar com Google.');
      } finally {
        if (mounted) setState(() => _carregando = false);
      }
      return;
    }

    String emailInformado = _emailCtrl.text.contains('@gmail.com')
        ? _emailCtrl.text.trim()
        : '';

    final emailEscolhido = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFF4285F4),
              child: Text(
                'G',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(child: Text('Entrar com Google')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informe sua conta Google para autenticar no AdoTHE:',
              style: TextStyle(fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: emailInformado,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onChanged: (valor) => emailInformado = valor,
              onFieldSubmitted: (valor) => Navigator.pop(ctx, valor.trim()),
              decoration: const InputDecoration(
                labelText: 'Conta Google',
                hintText: 'seuemail@gmail.com',
                prefixIcon: Icon(Icons.account_circle_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, emailInformado.trim()),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );

    if (emailEscolhido == null || emailEscolhido.isEmpty || !mounted) return;

    setState(() => _carregando = true);
    try {
      final user = await _authController.entrarComGoogle(emailEscolhido);
      if (user != null && mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/home', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      _mostrarAviso(e.message ?? 'Falha ao autenticar com Google.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Semantics(
                        label: 'Logotipo do aplicativo AdoTHE',
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF5B21B6)
                                    .withValues(alpha: 0.25),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset(
                              'assets/icon/icon.png',
                              width: 88,
                              height: 88,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const CircleAvatar(
                                radius: 44,
                                backgroundColor: Color(0xFF5B21B6),
                                child: Icon(
                                  Icons.pets,
                                  size: 44,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'AdoTHE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3B0764),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Abrigos de Adoção em Teresina',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 22),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Entrar'),
                          icon: Icon(Icons.login, size: 16),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Criar Conta'),
                          icon: Icon(Icons.person_add_outlined, size: 16),
                        ),
                      ],
                      selected: {_modoCadastro},
                      onSelectionChanged: (selection) {
                        setState(() {
                          _modoCadastro = selection.first;
                          _confirmarSenhaCtrl.clear();
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        hintText: 'seuemail@exemplo.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: AppValidators.validarEmail,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _senhaCtrl,
                      obscureText: _ocultarSenha,
                      textInputAction: _modoCadastro
                          ? TextInputAction.next
                          : TextInputAction.done,
                      onFieldSubmitted:
                          _modoCadastro ? null : (_) => _submeter(),
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _ocultarSenha
                              ? 'Mostrar senha'
                              : 'Ocultar senha',
                          icon: Icon(
                            _ocultarSenha
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () {
                            setState(() => _ocultarSenha = !_ocultarSenha);
                          },
                        ),
                      ),
                      validator: AppValidators.validarSenha,
                    ),
                    if (!_modoCadastro)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _carregando ? null : _abrirRecuperacaoSenha,
                          child: const Text(
                            'Esqueci minha senha',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                      )
                    else ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmarSenhaCtrl,
                        obscureText: _ocultarSenha,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submeter(),
                        decoration: const InputDecoration(
                          labelText: 'Confirmar Senha',
                          prefixIcon: Icon(Icons.lock_reset_outlined),
                        ),
                        validator: (v) => AppValidators.validarConfirmacaoSenha(
                          v,
                          _senhaCtrl.text,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: _carregando ? null : _submeter,
                        icon: _carregando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                _modoCadastro ? Icons.person_add : Icons.login,
                              ),
                        label: Text(
                          _carregando
                              ? 'Autenticando...'
                              : (_modoCadastro
                                  ? 'Criar Conta e Entrar'
                                  : 'Entrar'),
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                        ),
                        onPressed: _carregando ? null : _abrirLoginGoogle,
                        icon: const CircleAvatar(
                          radius: 10,
                          backgroundColor: Color(0xFF4285F4),
                          child: Text(
                            'G',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        label: const Text(
                          'Continuar com Google',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: TextButton.icon(
                        onPressed: _carregando
                            ? null
                            : () {
                                _authController.entrarComoVisitante();
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  '/home',
                                  (route) => false,
                                );
                              },
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: const Text(
                          'Entrar sem login (Visitante)',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    Text(
                      'Visitantes podem visualizar os abrigos e animais, sem permissão para agendar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
