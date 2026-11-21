import 'package:flutter/services.dart';

/// Validadores e formatadores reutilizáveis de autenticação e agendamento.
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

  static String? validarDataBr(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) {
      return 'Informe a data';
    }
    final regex = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
    final match = regex.firstMatch(texto);
    if (match == null) {
      return 'Use DD/MM/AAAA';
    }

    final dia = int.parse(match.group(1)!);
    final mes = int.parse(match.group(2)!);
    final ano = int.parse(match.group(3)!);

    if (mes < 1 || mes > 12 || dia < 1 || dia > 31) {
      return 'Data inválida';
    }

    final data = DateTime(ano, mes, dia);
    if (data.year != ano || data.month != mes || data.day != dia) {
      return 'Data inexistente';
    }

    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    if (data.isBefore(hoje)) {
      return 'Escolha hoje ou futura';
    }
    return null;
  }

  static String? validarHora(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) {
      return 'Informe a hora';
    }
    final regex = RegExp(r'^(\d{2}):(\d{2})$');
    final match = regex.firstMatch(texto);
    if (match == null) {
      return 'Use HH:MM';
    }

    final hora = int.parse(match.group(1)!);
    final minuto = int.parse(match.group(2)!);
    if (hora > 23 || minuto > 59) {
      return 'Horário inválido';
    }
    return null;
  }
}

/// Formata dígitos digitados automaticamente para o padrão `DD/MM/AAAA`.
class DataBrInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limitado = digitos.length > 8 ? digitos.substring(0, 8) : digitos;

    final buffer = StringBuffer();
    for (int i = 0; i < limitado.length; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(limitado[i]);
    }

    final formatado = buffer.toString();
    return TextEditingValue(
      text: formatado,
      selection: TextSelection.collapsed(offset: formatado.length),
    );
  }
}

/// Formata dígitos digitados automaticamente para o padrão `HH:MM`.
class HoraInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limitado = digitos.length > 4 ? digitos.substring(0, 4) : digitos;

    final buffer = StringBuffer();
    for (int i = 0; i < limitado.length; i++) {
      if (i == 2) buffer.write(':');
      buffer.write(limitado[i]);
    }

    final formatado = buffer.toString();
    return TextEditingValue(
      text: formatado,
      selection: TextSelection.collapsed(offset: formatado.length),
    );
  }
}

/// Formata dígitos digitados automaticamente para telefone brasileiro `(DD) 99999-0000`.
class TelefoneBrInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limitado = digitos.length > 11 ? digitos.substring(0, 11) : digitos;

    final buffer = StringBuffer();
    for (int i = 0; i < limitado.length; i++) {
      if (i == 0) buffer.write('(');
      if (i == 2) buffer.write(') ');
      if (limitado.length > 10 && i == 7) {
        buffer.write('-');
      } else if (limitado.length <= 10 && i == 6) {
        buffer.write('-');
      }
      buffer.write(limitado[i]);
    }

    final formatado = buffer.toString();
    return TextEditingValue(
      text: formatado,
      selection: TextSelection.collapsed(offset: formatado.length),
    );
  }
}
