import 'package:flutter/material.dart';
import '../theme.dart';
import '../models.dart';

class TxTile extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final double valor;
  final bool isExpense;
  final String emoji;
  final Color iconBg;
  final VoidCallback? onDelete;

  const TxTile({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.valor,
    required this.isExpense,
    required this.emoji,
    required this.iconBg,
    this.onDelete,
  });

  factory TxTile.despesa(Despesa d, {VoidCallback? onDelete}) {
    final c = _catColor(d.categoria);
    return TxTile(
      titulo: d.descricao,
      subtitulo: '${_fmtData(d.data)} · ${d.categoria.replaceAll(RegExp(r'^\S+\s'), '')}${d.adicionadoPor.isNotEmpty ? ' · ${d.adicionadoPor}' : ''}',
      valor: d.valor,
      isExpense: true,
      emoji: d.categoria.split(' ').first,
      iconBg: c,
      onDelete: onDelete,
    );
  }

  factory TxTile.receita(Receita r, {VoidCallback? onDelete}) {
    return TxTile(
      titulo: r.fonte,
      subtitulo: '${_fmtData(r.data)} · ${r.categoria.replaceAll(RegExp(r'^\S+\s'), '')}${r.adicionadoPor.isNotEmpty ? ' · ${r.adicionadoPor}' : ''}',
      valor: r.valor,
      isExpense: false,
      emoji: r.categoria.split(' ').first,
      iconBg: kGreen.withOpacity(0.15),
      onDelete: onDelete,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(subtitulo, style: const TextStyle(fontSize: 11, color: kTextSec), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isExpense ? '-' : '+'}${_fmt(valor)}',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isExpense ? kRed : kGreen),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onDelete,
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(color: kRed.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.delete_outline, size: 14, color: kRed),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static Color _catColor(String cat) {
    const map = {
      '🛒 Mercado':    Color(0x1F06B6D4),
      '💊 Saúde':      Color(0x1FEC4899),
      '⛽ Combustível': Color(0x1F6366F1),
      '🎭 Lazer':      Color(0x1FF43F5E),
      '🍔 Alimentação': Color(0x1FF59E0B),
      '🏠 Moradia':    Color(0x1F10B981),
      '📦 Outros':     Color(0x1F9CA3AF),
    };
    return map[cat] ?? const Color(0x1F9CA3AF);
  }

  static String _fmt(double v) =>
      'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

  static String _fmtData(String iso) {
    if (iso.length < 10) return iso;
    final p = iso.split('-');
    return '${p[2]}/${p[1]}/${p[0]}';
  }
}

class Divider6 extends StatelessWidget {
  const Divider6({super.key});
  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: Colors.white.withOpacity(0.05));
}
