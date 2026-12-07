import 'package:flutter/material.dart';
import 'sessao.dart';
import 'sessao_service.dart';
import 'sessao_form_page.dart';

class SessoesPage extends StatefulWidget {
  const SessoesPage({super.key});

  @override
  State<SessoesPage> createState() => _SessoesPageState();
}

class _SessoesPageState extends State<SessoesPage> {
  final _service = SessaoService();
  List<Sessao> _sessoes = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final lista = await _service.listar();
      if (!mounted) return;
      setState(() => _sessoes = lista);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erro = e.toString());
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _msg(String texto, {bool erro = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(texto),
        backgroundColor: erro ? Colors.red.shade700 : null,
      ));
  }

  Future<void> _abrirForm([Sessao? sessao]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => SessaoFormPage(sessao: sessao)),
    );
    if (ok == true) {
      _msg(sessao == null ? 'Sessão cadastrada.' : 'Sessão atualizada.');
      _carregar();
    }
  }

  Future<void> _excluir(Sessao s) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir sessão'),
        content: Text('Deseja realmente excluir a sessão de "${s.cliente}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await _service.excluir(s.id!);
      _msg('Sessão excluída.');
      _carregar();
    } catch (e) {
      _msg(e.toString(), erro: true);
    }
  }

  Widget _corpo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(_erro!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
                onPressed: _carregar,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente')),
          ]),
        ),
      );
    }
    if (_sessoes.isEmpty) {
      return const Center(child: Text('Nenhuma sessão cadastrada.'));
    }
    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        itemCount: _sessoes.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final s = _sessoes[i];
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.camera_alt)),
            title: Text(s.cliente),
            subtitle: Text('${s.tipo} • R\$ ${s.valor.toStringAsFixed(2)}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  tooltip: 'Editar',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _abrirForm(s)),
              IconButton(
                  tooltip: 'Excluir',
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _excluir(s)),
            ]),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Sessões do Estúdio'),
          actions: [
            IconButton(
                tooltip: 'Atualizar',
                onPressed: _carregar,
                icon: const Icon(Icons.refresh)),
          ],
        ),
        body: _corpo(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _abrirForm(),
          icon: const Icon(Icons.add),
          label: const Text('Nova sessão'),
        ),
      );
}
