import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../app_state.dart';
import '../models.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';

class CartoesScreen extends StatelessWidget {
  const CartoesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartoes = context.watch<AppState>().cartoes;
    return Scaffold(
      appBar: AppBar(title: const Text('Cartões')),
      body: cartoes.isEmpty
          ? const Center(child: Text('Nenhum cartão cadastrado', style: TextStyle(color: kTextSec)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: cartoes.map((c) => _CartaoCard(cartao: c)).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        backgroundColor: const Color(0xFF4F46E5),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _CartaoForm(),
    );
  }
}

class _CartaoCard extends StatelessWidget {
  final Cartao cartao;
  const _CartaoCard({required this.cartao});

  @override
  Widget build(BuildContext context) {
    final uso = cartao.limite > 0 ? cartao.faturaAtual / cartao.limite : 0.0;
    final corBar = uso > 0.8 ? kRed : uso > 0.5 ? kAmber : kGreen;
    final diasVenc = _diasParaVencimento(cartao.diaVencimento);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1E2030), Color(0xFF0F1117)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('💳 ${cartao.banco}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: kCyan.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                  child: Text('Limite: R\$ ${cartao.limite.toStringAsFixed(0)}', style: const TextStyle(color: kCyanLight, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('•••• •••• •••• ${cartao.ultimos4}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w300, letterSpacing: 4, color: Colors.white70)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Fatura atual', style: TextStyle(color: kTextSec, fontSize: 11)),
                    Text('R\$ ${cartao.faturaAtual.toStringAsFixed(2).replaceAll('.', ',')}',
                        style: TextStyle(color: uso > 0.8 ? kRed : kTextPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Vencimento', style: TextStyle(color: kTextSec, fontSize: 11)),
                    Text('Dia ${cartao.diaVencimento} (${diasVenc}d)', style: const TextStyle(color: kAmber, fontWeight: FontWeight.w600, fontSize: 14)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: uso.clamp(0.0, 1.0),
                backgroundColor: Colors.white.withOpacity(0.06),
                valueColor: AlwaysStoppedAnimation(corBar),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 6),
            Text('${(uso * 100).toStringAsFixed(0)}% do limite utilizado', style: const TextStyle(color: kTextMuted, fontSize: 11)),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => FirestoreService.deleteCartao(cartao.id),
                icon: const Icon(Icons.delete_outline, size: 14, color: kRed),
                label: const Text('Remover', style: TextStyle(color: kRed, fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _diasParaVencimento(int dia) {
    final hoje = DateTime.now();
    var venc = DateTime(hoje.year, hoje.month, dia);
    if (venc.isBefore(hoje)) venc = DateTime(hoje.year, hoje.month + 1, dia);
    return venc.difference(DateTime(hoje.year, hoje.month, hoje.day)).inDays;
  }
}

class _CartaoForm extends StatefulWidget {
  const _CartaoForm();
  @override
  State<_CartaoForm> createState() => _CartaoFormState();
}

class _CartaoFormState extends State<_CartaoForm> {
  String _banco = kBancos.first;
  final _ultimos4 = TextEditingController();
  final _limite   = TextEditingController();
  final _fatura   = TextEditingController();
  final _diaVenc  = TextEditingController(text: '10');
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
          const Align(alignment: Alignment.centerLeft, child: Text('Novo Cartão', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _banco, dropdownColor: kCard,
            decoration: const InputDecoration(hintText: 'Banco'),
            items: kBancos.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
            onChanged: (v) => setState(() => _banco = v!),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _ultimos4, keyboardType: TextInputType.number, maxLength: 4, decoration: const InputDecoration(hintText: 'Últimos 4 dígitos', counterText: ''))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _diaVenc, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Dia vencimento'))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _limite, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Limite (R\$)'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _fatura, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Fatura atual (R\$)'))),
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
              child: _loading ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white) : const Text('Salvar'),
            )),
          ]),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _salvar() async {
    final limite  = double.tryParse(_limite.text.replaceAll(',', '.')) ?? 0;
    final fatura  = double.tryParse(_fatura.text.replaceAll(',', '.')) ?? 0;
    final diaVenc = int.tryParse(_diaVenc.text) ?? 10;
    final ult4    = _ultimos4.text.trim();
    if (ult4.length != 4 || limite <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha os dados corretamente')));
      return;
    }
    setState(() => _loading = true);
    await FirestoreService.addCartao(Cartao(id: const Uuid().v4(), banco: _banco, ultimos4: ult4, limite: limite, faturaAtual: fatura, diaVencimento: diaVenc));
    if (mounted) Navigator.pop(context);
  }
}
