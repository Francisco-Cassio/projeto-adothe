/// Validadores reutilizáveis de formulários de autenticação e agendamento.
class AppValidators {
  AppValidators._();

  static String? validarEmail(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) {
      return 'Informe seu e-mail';
    }
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(texto)) {
      return 'Informe um e-mail válido';
    }
    return null;
  }

  static String? validarSenha(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'Informe sua senha';
    }
    if (valor.length < 6) {
      return 'A senha deve ter no mínimo 6 caracteres';
    }
    return null;
  }

  static String? validarConfirmacaoSenha(String? valor, String senhaOriginal) {
    if (valor != senhaOriginal) {
      return 'As senhas não conferem';
    }
    return null;
  }

  static String? validarCampoObrigatorio(String? valor, String mensagem) {
    if (valor == null || valor.trim().isEmpty) {
      return mensagem;
    }
    return null;
  }
}
