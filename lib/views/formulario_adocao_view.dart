import 'package:flutter/material.dart';
import '../controllers/abrigo_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/abrigo_model.dart';
import '../utils/validators.dart';
import 'auth_guard_dialog.dart';
import 'widgets/adocao_widgets.dart';

class FormularioAdocaoView extends StatefulWidget {
  final AbrigoAdocao abrigo;
  final AnimalAdocao? animalSelecionado;
  final String tipoInicial;

  const FormularioAdocaoView({
    super.key,
    required this.abrigo,
    this.animalSelecionado,
    this.tipoInicial = 'Adoção',
  });

  @override
  State<FormularioAdocaoView> createState() => _FormularioAdocaoViewState();
}

class _FormularioAdocaoViewState extends State<FormularioAdocaoView> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _ruaCtrl = TextEditingController();
  final _bairroCtrl = TextEditingController();
  final _numeroCtrl = TextEditingController();
  final _dataCtrl = TextEditingController();
  final _horaCtrl = TextEditingController(text: '10:00');
  final _obsCtrl = TextEditingController();
  final AbrigoController _controller = AbrigoController.instance;

  late String _tipoAgendamento;
  AnimalAdocao? _animalEscolhido;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _tipoAgendamento = widget.tipoInicial;
    _animalEscolhido = widget.animalSelecionado;
    _dataCtrl.text = _formatarData(DateTime.now().add(const Duration(days: 1)));

    if (_tipoAgendamento == 'Doação' &&
        widget.abrigo.necessidadesDoacao.isNotEmpty) {
      _obsCtrl.text = 'Doação: ${widget.abrigo.necessidadesDoacao.first}';
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _telefoneCtrl.dispose();
    _ruaCtrl.dispose();
    _bairroCtrl.dispose();
    _numeroCtrl.dispose();
    _dataCtrl.dispose();
    _horaCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }

  DateTime _interpretarDataInicial() {
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final match =
        RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(_dataCtrl.text.trim());
    if (match != null) {
      final dia = int.parse(match.group(1)!);
      final mes = int.parse(match.group(2)!);
      final ano = int.parse(match.group(3)!);
      final parsed = DateTime(ano, mes, dia);
      if (parsed.year == ano &&
          parsed.month == mes &&
          parsed.day == dia &&
          !parsed.isBefore(hoje)) {
        return parsed;
      }
    }
    return hoje.add(const Duration(days: 1));
  }

  Future<void> _selecionarDataCalendario() async {
    FocusScope.of(context).unfocus();
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final inicial = _interpretarDataInicial();

    final escolhida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: hoje,
      lastDate: hoje.add(const Duration(days: 180)),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Selecione a data da visita',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          datePickerTheme: DatePickerThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        child: Transform.scale(
          scale: 0.92,
          child: child,
        ),
      ),
    );

    if (escolhida != null && mounted) {
      setState(() {
        _dataCtrl.text = _formatarData(escolhida);
      });
    }
  }

  Future<void> _selecionarHorario() async {
    FocusScope.of(context).unfocus();
    int horaInicial = 10;
    int minutoInicial = 0;
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(_horaCtrl.text.trim());
    if (match != null) {
      final h = int.parse(match.group(1)!);
      final m = int.parse(match.group(2)!);
      if (h <= 23 && m <= 59) {
        horaInicial = h;
        minutoInicial = m;
      }
    }

    final escolhido = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: horaInicial, minute: minutoInicial),
      helpText: 'Selecione o horário',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );

    if (escolhido != null && mounted) {
      final h = escolhido.hour.toString().padLeft(2, '0');
      final m = escolhido.minute.toString().padLeft(2, '0');
      setState(() {
        _horaCtrl.text = '$h:$m';
      });
    }
  }

  Future<void> _enviar() async {
    if (!AuthController.instance.podeAgendar) {
      await mostrarDialogoLoginNecessario(context);
      return;
    }
    if (!_formKey.currentState!.validate() || _salvando) return;

    final enderecoFormatado =
        '${_ruaCtrl.text.trim()}, nº ${_numeroCtrl.text.trim()} - ${_bairroCtrl.text.trim()}';
    final dataHoraFormatada =
        '${_dataCtrl.text.trim()} às ${_horaCtrl.text.trim()}';

    setState(() => _salvando = true);
    await _controller.registrarSolicitacaoAdocao(
      nomeAdotante: _nomeCtrl.text,
      telefone: _telefoneCtrl.text,
      bairroMoradia: enderecoFormatado,
      abrigo: widget.abrigo,
      dataVisita: dataHoraFormatada,
      tipoAgendamento: _tipoAgendamento,
      observacoes: _obsCtrl.text,
      animal: _tipoAgendamento == 'Adoção' ? _animalEscolhido : null,
    );
    if (!mounted) return;
    setState(() => _salvando = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_tipoAgendamento registrada com sucesso!'),
        backgroundColor: Colors.deepPurple.shade700,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Agendamento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                tileColor: Colors.deepPurple.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: const Icon(Icons.pets, color: Colors.deepPurple),
                title: Text(
                  widget.abrigo.nome,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle:
                    Text('${widget.abrigo.endereco} (${widget.abrigo.zona})'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Adoção',
                      label: Text('Adoção'),
                      icon: Icon(Icons.pets, size: 16),
                    ),
                    ButtonSegment(
                      value: 'Doação',
                      label: Text('Doação'),
                      icon: Icon(Icons.volunteer_activism, size: 16),
                    ),
                    ButtonSegment(
                      value: 'Visita',
                      label: Text('Visita'),
                      icon: Icon(Icons.calendar_today, size: 16),
                    ),
                  ],
                  selected: {_tipoAgendamento},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _tipoAgendamento = selection.first;
                      if (_tipoAgendamento != 'Adoção') {
                        _animalEscolhido = null;
                      }
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (_tipoAgendamento == 'Adoção') ...[
                if (_animalEscolhido != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        PetFotoAvatar(
                          animal: _animalEscolhido!,
                          size: 56,
                          borderRadius: 10,
                          iconSize: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_animalEscolhido!.nome} (${_animalEscolhido!.especie})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5,
                                ),
                              ),
                              Text(
                                '${_animalEscolhido!.raca} • ${_animalEscolhido!.idade} • ${_animalEscolhido!.sexo}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                DropdownButtonFormField<AnimalAdocao?>(
                  initialValue: _animalEscolhido,
                  decoration: const InputDecoration(
                    labelText: 'Animal de interesse',
                    prefixIcon: Icon(Icons.favorite_outline),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Conhecer os animais no abrigo'),
                    ),
                    ...widget.abrigo.animaisDisponiveis.map(
                      (a) => DropdownMenuItem(
                        value: a,
                        child: Text('${a.nome} (${a.especie} - ${a.idade})'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _animalEscolhido = v),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _nomeCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Seu Nome',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    AppValidators.validarCampoObrigatorio(v, 'Informe seu nome'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _telefoneCtrl,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                inputFormatters: [TelefoneBrInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'Telefone / WhatsApp',
                  prefixIcon: Icon(Icons.phone_outlined),
                  hintText: '(86) 99999-0000',
                ),
                validator: (v) => AppValidators.validarCampoObrigatorio(
                  v,
                  'Informe seu telefone',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Seu Endereço em Teresina',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurple.shade800,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ruaCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Rua / Avenida',
                  prefixIcon: Icon(Icons.home_outlined),
                  hintText: 'Ex: Av. Frei Serafim',
                ),
                validator: (v) => AppValidators.validarCampoObrigatorio(
                  v,
                  'Informe a rua ou avenida',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _bairroCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Bairro',
                        prefixIcon: Icon(Icons.location_on_outlined),
                        hintText: 'Ex: Ininga, Fátima',
                      ),
                      validator: (v) => AppValidators.validarCampoObrigatorio(
                        v,
                        'Informe o bairro',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _numeroCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nº',
                        hintText: 'Ex: 1240',
                      ),
                      validator: (v) => AppValidators.validarCampoObrigatorio(
                        v,
                        'Informe o nº',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Data e Horário da Visita',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurple.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _dataCtrl,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [DataBrInputFormatter()],
                      decoration: InputDecoration(
                        labelText: 'Data',
                        hintText: 'DD/MM/AAAA',
                        prefixIcon: const Icon(Icons.event),
                        suffixIcon: IconButton(
                          tooltip: 'Abrir calendário',
                          icon: const Icon(
                            Icons.calendar_month,
                            color: Color(0xFF5B21B6),
                          ),
                          onPressed: _selecionarDataCalendario,
                        ),
                      ),
                      validator: AppValidators.validarDataBr,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _horaCtrl,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [HoraInputFormatter()],
                      decoration: InputDecoration(
                        labelText: 'Horário',
                        hintText: 'HH:MM',
                        suffixIcon: IconButton(
                          tooltip: 'Escolher horário',
                          icon: const Icon(
                            Icons.access_time,
                            color: Color(0xFF5B21B6),
                          ),
                          onPressed: _selecionarHorario,
                        ),
                      ),
                      validator: AppValidators.validarHora,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _obsCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: _tipoAgendamento == 'Doação'
                      ? 'Itens que deseja doar'
                      : 'Observações (opcional)',
                  prefixIcon: const Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _salvando ? null : _enviar,
                  icon: _salvando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    _salvando ? 'Registrando...' : 'Confirmar Agendamento',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
