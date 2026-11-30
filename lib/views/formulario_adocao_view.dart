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
  final _bairroCtrl = TextEditingController();
  final _dataCtrl = TextEditingController(text: 'Sábado às 10:00');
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
    if (_tipoAgendamento == 'Doação' &&
        widget.abrigo.necessidadesDoacao.isNotEmpty) {
      _obsCtrl.text = 'Doação: ${widget.abrigo.necessidadesDoacao.first}';
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _telefoneCtrl.dispose();
    _bairroCtrl.dispose();
    _dataCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!AuthController.instance.podeAgendar) {
      await mostrarDialogoLoginNecessario(context);
      return;
    }
    if (!_formKey.currentState!.validate() || _salvando) return;

    setState(() => _salvando = true);
    await _controller.registrarSolicitacaoAdocao(
      nomeAdotante: _nomeCtrl.text,
      telefone: _telefoneCtrl.text,
      bairroMoradia: _bairroCtrl.text,
      abrigo: widget.abrigo,
      dataVisita: _dataCtrl.text,
      tipoAgendamento: _tipoAgendamento,
      observacoes: _obsCtrl.text,
      animal: _tipoAgendamento == 'Adoção' ? _animalEscolhido : null,
    );
    if (!mounted) return;
    setState(() => _salvando = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_tipoAgendamento registrada com sucesso!'),
        backgroundColor: Colors.teal.shade700,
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
                tileColor: Colors.teal.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: const Icon(Icons.pets, color: Colors.teal),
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _bairroCtrl,
                decoration: const InputDecoration(
                  labelText: 'Seu Bairro em Teresina',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  hintText: 'Ex: Fátima, Ininga, Dirceu, Centro',
                ),
                validator: (v) => AppValidators.validarCampoObrigatorio(
                  v,
                  'Informe seu bairro',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dataCtrl,
                decoration: const InputDecoration(
                  labelText: 'Data e Horário Preferencial',
                  prefixIcon: Icon(Icons.event),
                  hintText: 'Ex: Sábado às 10:00',
                ),
                validator: (v) => AppValidators.validarCampoObrigatorio(
                  v,
                  'Informe data e horário',
                ),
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
