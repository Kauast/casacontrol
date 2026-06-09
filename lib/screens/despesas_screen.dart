import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../app_state.dart';
import '../models.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/tx_tile.dart';

final _brl = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

class DespesasScreen extends StatefulWidget {
  const DespesasScreen({super.key});
  @override
  State<DespesasScreen> createState() => _DespesasScreenState();
}

class _DespesasScreenState extends State<DespesasScreen> {
  final _search = TextEditingController();
  String _catFiltro = '';

  @override
  Widget build(BuildContext context) {
    final all = context.watch<AppState>().despesas;
    final q = _search.text.toLowerCase();
    final filtered = all.where((d) =>
      (_catFiltro.isEmpty || d.categoria == _catFiltro) &&
      (q.isEmpty || d.descricao.toLowerCase().contains(q))
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Despesas'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: kRed.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text('${all.length} registros', style: const TextStyle(color: kRed, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              radius: 14,
              child: Row(
                children: [
                  const Icon(Icons.search, color: kTextSec, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Buscar despesa...',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        filled: false,
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  DropdownButton<String>(
                    value: _catFiltro.isEmpty ? null : _catFiltro,
                    hint: const Text('Cat.', style: TextStyle(color: kTextSec, fontSize: 12)),
                    underline: const SizedBox(),
                    dropdownColor: kCard,
                    style: const TextStyle(color: kTextPrimary, fontSize: 12),
                    onChanged: (v) => setState(() => _catFiltro = v ?? ''),
                    items: [
                      const DropdownMenuItem(value: '', child: Text('Todas')),
                      ...kCategoriasDespesa.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Nenhuma despesa encontrada', style: TextStyle(color: kTextSec)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider6(),
                    itemBuilder: (_, i) {
                      final d = filtered[i];
                      return TxTile.despesa(d, onDelete: () => _deletar(context, d.id));
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        backgroundColor: kCyan,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _deletar(BuildContext ctx, String id) async {
    await FirestoreService.deleteDespesa(id);
    if (!ctx.mounted) return;
    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Despesa removida')));
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _DespesaForm(),
    );
  }
}

class _DespesaForm extends StatefulWidget {
  const _DespesaForm();
  @override
  State<_DespesaForm> createState() => _DespesaFormState();
}

class _DespesaFormState extends State<_DespesaForm> {
  final _desc  = TextEditingController();
  final _valor = TextEditingController();
  String _cat  = kCategoriasDespesa.first;
  DateTime _data = DateTime.now();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16, left: 20, right: 20, top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          const Text('Nova Despesa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          TextField(controller: _desc, decoration: const InputDecoration(hintText: 'Descrição')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _valor,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(hintText: 'Valor (R\$)'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: _pickData,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(DateFormat('dd/MM/yyyy').format(_data), style: const TextStyle(fontSize: 14)),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _cat,
            dropdownColor: kCard,
            decoration: const InputDecoration(hintText: 'Categoria'),
            items: kCategoriasDespesa.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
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
    final desc = _desc.text.trim();
    final valor = double.tryParse(_valor.text.replaceAll(',', '.')) ?? 0;
    if (desc.isEmpty || valor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha descrição e valor')));
      return;
    }
    setState(() => _loading = true);
    final user = context.read<AppState>().currentUser;
    await FirestoreService.addDespesa(Despesa(
      id: const Uuid().v4(),
      descricao: desc,
      valor: valor,
      data: DateFormat('yyyy-MM-dd').format(_data),
      categoria: _cat,
      adicionadoPor: user?.nome ?? '',
    ));
    if (mounted) Navigator.pop(context);
  }
}
