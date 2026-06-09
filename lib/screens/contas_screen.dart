import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../app_state.dart';
import '../models.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';

class ContasScreen extends StatelessWidget {
  const ContasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contas'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: kRed.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text('${s.contasPendentes.length} pendentes', style: const TextStyle(color: kRed, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        children: [
          const _SectionLabel('⚠️ A pagar'),
          const SizedBox(height: 8),
          if (s.contasPendentes.isEmpty)
            const _EmptyMsg('✅ Nenhuma conta pendente!', kGreen)
          else
            ...s.contasPendentes.map((c) => _BillCard(conta: c)),
          const SizedBox(height: 16),
          const _SectionLabel('✅ Pagas'),
          const SizedBox(height: 8),
          if (s.contasPagas.isEmpty)
            const _EmptyMsg('Nenhuma conta paga ainda', kTextSec)
          else
            ...s.contasPagas.map((c) => _BillCard(conta: c)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        backgroundColor: kPurple,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _ContaForm(),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 12, color: kTextSec, fontWeight: FontWeight.w600, letterSpacing: 0.5));
}

class _EmptyMsg extends StatelessWidget {
  final String text;
  final Color color;
  const _EmptyMsg(this.text, this.color);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(text, style: TextStyle(color: color, fontSize: 13)),
  );
}

class _BillCard extends StatelessWidget {
  final Conta conta;
  const _BillCard({required this.conta});

  @override
  Widget build(BuildContext context) {
    final dias = conta.diasRestantes;
    Color cor;
    String status;

    if (conta.pago) {
      cor = kGreen;
      status = 'Pago por ${conta.pagoPor ?? '—'}${conta.pagoEm != null ? ' em ${_fmtData(conta.pagoEm!)}' : ''}';
    } else if (dias == null) {
      cor = kAmber; status = 'Sem data de vencimento';
    } else if (dias < 0) {
      cor = kRed; status = 'Atrasada ${dias.abs()} dia${dias.abs() != 1 ? 's' : ''}';
    } else if (dias == 0) {
      cor = const Color(0xFFF97316); status = 'Vence hoje!';
    } else if (dias <= 3) {
      cor = const Color(0xFFF97316); status = 'Vence em $dias dia${dias != 1 ? 's' : ''}';
    } else {
      cor = kAmber; status = 'Vence em ${conta.vence != null ? _fmtData(conta.vence!) : '—'}';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        borderColor: cor.withOpacity(0.25),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(conta.nome, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(status, style: TextStyle(color: cor.withOpacity(0.8), fontSize: 12)),
                    ],
                  ),
                ),
                Text(_fmt(conta.valor), style: TextStyle(color: cor, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (!conta.pago)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pagar(context),
                      style: ElevatedButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 10)),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Marcar como pago', style: TextStyle(fontSize: 13)),
                    ),
                  )
                else
                  TextButton(
                    onPressed: () => FirestoreService.despagarConta(conta.id),
                    child: const Text('Desfazer', style: TextStyle(color: kTextSec, fontSize: 12)),
                  ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => FirestoreService.deleteConta(conta.id),
                  child: const Text('Remover', style: TextStyle(color: kRed, fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pagar(BuildContext context) async {
    final nome = context.read<AppState>().currentUser?.nome ?? '—';
    await FirestoreService.pagarConta(conta.id, nome);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Conta paga por $nome ✓'), backgroundColor: kGreen),
    );
  }

  static String _fmt(double v) => 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';
  static String _fmtData(String iso) {
    if (iso.length < 10) return iso;
    final p = iso.split('-');
    return '${p[2]}/${p[1]}/${p[0]}';
  }
}

class _ContaForm extends StatefulWidget {
  const _ContaForm();
  @override
  State<_ContaForm> createState() => _ContaFormState();
}

class _ContaFormState extends State<_ContaForm> {
  final _nome  = TextEditingController();
  final _valor = TextEditingController();
  DateTime? _vence;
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
          const Align(alignment: Alignment.centerLeft, child: Text('Nova Conta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 16),
          TextField(controller: _nome, decoration: const InputDecoration(hintText: 'Nome da conta (ex: Energia, Água)')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _valor, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Valor (R\$)'))),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: _pickData,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), border: Border.all(color: Colors.white.withOpacity(0.1)), borderRadius: BorderRadius.circular(14)),
                child: Text(_vence != null ? DateFormat('dd/MM/yyyy').format(_vence!) : 'Vencimento', style: TextStyle(fontSize: 14, color: _vence == null ? kTextMuted : kTextPrimary)),
              ),
            )),
          ]),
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
              style: ElevatedButton.styleFrom(backgroundColor: kPurple),
              child: _loading ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white) : const Text('Adicionar'),
            )),
          ]),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _pickData() async {
    final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
    if (d != null) setState(() => _vence = d);
  }

  Future<void> _salvar() async {
    final nome = _nome.text.trim();
    final valor = double.tryParse(_valor.text.replaceAll(',', '.')) ?? 0;
    if (nome.isEmpty || valor <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha nome e valor'))); return; }
    setState(() => _loading = true);
    await FirestoreService.addConta(Conta(
      id: const Uuid().v4(), nome: nome, valor: valor,
      vence: _vence != null ? DateFormat('yyyy-MM-dd').format(_vence!) : null,
      pago: false,
    ));
    if (mounted) Navigator.pop(context);
  }
}
