import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../app_state.dart';
import '../models.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';

const _emojis = ['🎯','🛡️','✈️','🚗','🏠','📱','🎓','💍','🌴','💰','🎸','⚽'];

class MetasScreen extends StatelessWidget {
  const MetasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final metas = context.watch<AppState>().metas;
    return Scaffold(
      appBar: AppBar(title: const Text('Metas')),
      body: metas.isEmpty
          ? const Center(child: Text('Nenhuma meta definida', style: TextStyle(color: kTextSec)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: metas.map((m) => _MetaCard(meta: m)).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        backgroundColor: kAmber,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _MetaForm(),
    );
  }
}

class _MetaCard extends StatelessWidget {
  final Meta meta;
  const _MetaCard({required this.meta});

  @override
  Widget build(BuildContext context) {
    final pct = (meta.progresso * 100).toStringAsFixed(0);
    final gradients = [kGradCyan, kGradGreen, kGradAmber, kGradPurple];
    final grad = gradients[(meta.titulo.length) % gradients.length];

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  Text(meta.emoji, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text(meta.titulo, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                ]),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(20)),
                  child: Text('$pct%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('Meta: R\$ ${meta.meta.toStringAsFixed(2).replaceAll('.', ',')}', style: const TextStyle(color: kTextSec, fontSize: 12)),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                height: 8,
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(6)),
                child: FractionallySizedBox(
                  widthFactor: meta.progresso,
                  alignment: Alignment.centerLeft,
                  child: Container(decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(6))),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('R\$ ${meta.atual.toStringAsFixed(2).replaceAll('.', ',')} economizados', style: const TextStyle(color: kTextSec, fontSize: 12)),
                Row(children: [
                  TextButton(
                    onPressed: () => _depositar(context),
                    child: const Text('+ Depósito', style: TextStyle(color: kCyanLight, fontSize: 12)),
                  ),
                  TextButton(
                    onPressed: () => FirestoreService.deleteMeta(meta.id),
                    child: const Text('Remover', style: TextStyle(color: kRed, fontSize: 12)),
                  ),
                ]),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _depositar(BuildContext context) async {
    final ctrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kCard,
        title: const Text('Adicionar depósito'),
        content: TextField(controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Valor (R\$)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar')),
        ],
      ),
    );
    if (confirm != true) return;
    final valor = double.tryParse(ctrl.text.replaceAll(',', '.')) ?? 0;
    if (valor > 0) await FirestoreService.atualizarMeta(meta.id, meta.atual + valor);
  }
}

class _MetaForm extends StatefulWidget {
  const _MetaForm();
  @override
  State<_MetaForm> createState() => _MetaFormState();
}

class _MetaFormState extends State<_MetaForm> {
  final _titulo = TextEditingController();
  final _meta   = TextEditingController();
  final _atual  = TextEditingController(text: '0');
  int _emojiIdx = 0;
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
          const Align(alignment: Alignment.centerLeft, child: Text('Nova Meta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _emojis.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => setState(() => _emojiIdx = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _emojiIdx == i ? kAmber.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                    border: Border.all(color: _emojiIdx == i ? kAmber : Colors.transparent, width: 2),
                  ),
                  child: Center(child: Text(_emojis[i], style: const TextStyle(fontSize: 22))),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(controller: _titulo, decoration: const InputDecoration(hintText: 'Título da meta (ex: Viagem Disney)')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _meta, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Valor da meta (R\$)'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _atual, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Já tenho (R\$)'))),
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
              style: ElevatedButton.styleFrom(backgroundColor: kAmber),
              child: _loading ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white) : const Text('Criar meta'),
            )),
          ]),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _salvar() async {
    final titulo = _titulo.text.trim();
    final meta   = double.tryParse(_meta.text.replaceAll(',', '.')) ?? 0;
    final atual  = double.tryParse(_atual.text.replaceAll(',', '.')) ?? 0;
    if (titulo.isEmpty || meta <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha título e valor'))); return; }
    setState(() => _loading = true);
    await FirestoreService.addMeta(Meta(id: const Uuid().v4(), titulo: titulo, emoji: _emojis[_emojiIdx], meta: meta, atual: atual));
    if (mounted) Navigator.pop(context);
  }
}
