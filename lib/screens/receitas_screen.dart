import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../app_state.dart';
import '../models.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/tx_tile.dart';

class ReceitasScreen extends StatelessWidget {
  const ReceitasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final receitas = context.watch<AppState>().receitas;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receitas'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: kGreen.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text('${receitas.length} registros', style: const TextStyle(color: kGreen, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: receitas.isEmpty
          ? const Center(child: Text('Nenhuma receita ainda', style: TextStyle(color: kTextSec)))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: receitas.length,
              separatorBuilder: (_, __) => const Divider6(),
              itemBuilder: (ctx, i) {
                final r = receitas[i];
                return TxTile.receita(r, onDelete: () async {
                  await FirestoreService.deleteReceita(r.id);
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Receita removida')));
                });
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        backgroundColor: kGreen,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _ReceitaForm(),
    );
  }
}

class _ReceitaForm extends StatefulWidget {
  const _ReceitaForm();
  @override
  State<_ReceitaForm> createState() => _ReceitaFormState();
}

class _ReceitaFormState extends State<_ReceitaForm> {
  final _fonte = TextEditingController();
  final _valor = TextEditingController();
  String _cat  = kCategoriasReceita.first;
  DateTime _data = DateTime.now();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16, left: 20, right: 20, top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: Text('Nova Receita', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 16),
          TextField(controller: _fonte, decoration: const InputDecoration(hintText: 'Fonte (ex: Salário, Freela)')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _valor, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Valor (R\$)'))),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: _pickData,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), border: Border.all(color: Colors.white.withOpacity(0.1)), borderRadius: BorderRadius.circular(14)),
                child: Text(DateFormat('dd/MM/yyyy').format(_data), style: const TextStyle(fontSize: 14)),
              ),
            )),
          ]),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _cat, dropdownColor: kCard,
            decoration: const InputDecoration(hintText: 'Categoria'),
            items: kCategoriasReceita.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _cat = v!),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: kBorder), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: const Text('Cancelar'),
            )),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(
              onPressed: _loading ? null : _salvar,
              style: ElevatedButton.styleFrom(backgroundColor: kGreen),
              child: _loading ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white) : const Text('Salvar'),
            )),
          ]),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _pickData() async {
    final d = await showDatePicker(context: context, initialDate: _data, firstDate: DateTime(2020), lastDate: DateTime(2030));
    if (d != null) setState(() => _data = d);
  }

  Future<void> _salvar() async {
    final fonte = _fonte.text.trim();
    final valor = double.tryParse(_valor.text.replaceAll(',', '.')) ?? 0;
    if (fonte.isEmpty || valor <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha fonte e valor'))); return; }
    setState(() => _loading = true);
    final user = context.read<AppState>().currentUser;
    await FirestoreService.addReceita(Receita(
      id: const Uuid().v4(), fonte: fonte, valor: valor,
      data: DateFormat('yyyy-MM-dd').format(_data),
      categoria: _cat, adicionadoPor: user?.nome ?? '',
    ));
    if (mounted) Navigator.pop(context);
  }
}
