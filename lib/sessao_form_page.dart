import 'package:flutter/material.dart';
import 'sessao.dart';
import 'sessao_service.dart';

/// Formulário usado tanto para cadastro (sessao == null) quanto edição.
class SessaoFormPage extends StatefulWidget {
  final Sessao? sessao;
  const SessaoFormPage({super.key, this.sessao});

  @override
  State<SessaoFormPage> createState() => _SessaoFormPageState();
}

class _SessaoFormPageState extends State<SessaoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = SessaoService();
  late final TextEditingController _cliente;
  late final TextEditingController _tipo;
  late final TextEditingController _valor;
  bool _salvando = false;

  bool get _editando => widget.sessao != null;

  @override
  void initState() {
    super.initState();
    final s = widget.sessao;
    _cliente = TextEditingController(text: s?.cliente ?? '');
    _tipo = TextEditingController(text: s?.tipo ?? '');
    _valor = TextEditingController(text: s?.valor.toString() ?? '');
  }

  @override
  void dispose() {
    _cliente.dispose();
    _tipo.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    final sessao = Sessao(
      id: widget.sessao?.id, // preserva o id na edição
      cliente: _cliente.text.trim(),
      tipo: _tipo.text.trim(),
      valor: double.parse(_valor.text.trim().replaceAll(',', '.')),
    );
    try {
      if (_editando) {
        await _service.atualizar(sessao);
      } else {
        await _service.cadastrar(sessao);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red.shade700));
    }
  }

  String? _obrigatorio(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_editando ? 'Editar sessão' : 'Nova sessão')),
        body: Form(
          key: _formKey,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TextFormField(
              controller: _cliente,
              decoration: const InputDecoration(
                  labelText: 'Cliente', border: OutlineInputBorder()),
              textCapitalization: TextCapitalization.words,
              validator: _obrigatorio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tipo,
              decoration: const InputDecoration(
                  labelText: 'Tipo de sessão', border: OutlineInputBorder()),
              textCapitalization: TextCapitalization.sentences,
              validator: _obrigatorio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _valor,
              decoration: const InputDecoration(
                  labelText: 'Valor (R\$)', border: OutlineInputBorder()),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Campo obrigatório';
                final n = double.tryParse(v.trim().replaceAll(',', '.'));
                if (n == null) return 'Informe um número válido';
                if (n < 0) return 'O valor não pode ser negativo';
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(_editando ? 'Salvar alterações' : 'Cadastrar'),
            ),
          ]),
        ),
      );
}
