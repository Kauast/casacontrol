import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/tx_tile.dart';

final _brl = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
String _fmt(double v) => _brl.format(v);
String _fmtData(String iso) {
  if (iso.length < 10) return iso;
  final p = iso.split('-');
  return '${p[2]}/${p[1]}/${p[0]}';
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final now = DateTime.now();
    final mes = DateFormat('MMMM yyyy', 'pt_BR').format(now);

    return Scaffold(
      body: Stack(
        children: [
          Positioned(top: -60, left: -60, child: _orb(kCyan)),
          Positioned(bottom: 200, right: -40, child: _orb(kPurple)),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: false, floating: true, expandedHeight: 80,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  title: Row(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Olá, ${s.currentUser?.nome ?? 'família'} 👋',
                              style: const TextStyle(color: kTextSec, fontSize: 11, fontWeight: FontWeight.normal)),
                          ShaderMask(
                            shaderCallback: (r) => kGradCyan.createShader(r),
                            child: const Text('CasaControl', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ],
                      ),
                      const Spacer(),
                      _MoradoresDots(moradores: s.moradores),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Saldo
                    BigStatCard(label: 'Saldo atual', value: _fmt(s.saldo), sub: mes, accentColor: kCyan),
                    const SizedBox(height: 12),

                    // Stats 2 colunas
                    Row(children: [
                      Expanded(child: StatCard(label: 'Receitas', value: _fmt(s.totalReceitas), valueColor: kGreen, accentColor: kGreen, sub: 'este mês')),
                      const SizedBox(width: 12),
                      Expanded(child: StatCard(label: 'Despesas', value: _fmt(s.totalDespesas), valueColor: kRed, accentColor: kRed, sub: 'este mês')),
                    ]),
                    const SizedBox(height: 16),

                    // Contas pendentes
                    _ContasPendentes(pendentes: s.contasPendentes),
                    const SizedBox(height: 16),

                    // Gastos por categoria
                    _CategoriasBars(data: s.porCategoria, total: s.totalDespesas),
                    const SizedBox(height: 16),

                    // Últimos lançamentos
                    _UltimosLancamentos(despesas: s.despesas, receitas: s.receitas),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _orb(Color color) => Container(
    width: 200, height: 200,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.08)),
  );
}

class _MoradoresDots extends StatelessWidget {
  final List<Morador> moradores;
  const _MoradoresDots({required this.moradores});

  @override
  Widget build(BuildContext context) {
    final visible = moradores.take(4).toList();
    return GestureDetector(
      onTap: () => _showMoradores(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: visible.asMap().entries.map((e) {
          return Transform.translate(
            offset: Offset(-e.key * 8.0, 0),
            child: Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kCard,
                border: Border.all(color: kBorder, width: 1.5),
              ),
              child: Center(child: Text(e.value.avatar, style: const TextStyle(fontSize: 14))),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showMoradores(BuildContext context) {
    showModalBottomSheet(
      context: context, backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Moradores', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            ...moradores.map((m) => ListTile(
              leading: Text(m.avatar, style: const TextStyle(fontSize: 24)),
              title: Text(m.nome),
              subtitle: const Text('Morador'),
              contentPadding: EdgeInsets.zero,
            )),
          ],
        ),
      ),
    );
  }
}

class _ContasPendentes extends StatelessWidget {
  final List<Conta> pendentes;
  const _ContasPendentes({required this.pendentes});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('📅 Contas', style: TextStyle(fontWeight: FontWeight.w600)),
              GestureDetector(
                onTap: () => DefaultTabController.of(context),
                child: const Text('Ver todas', style: TextStyle(color: kCyanLight, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (pendentes.isEmpty)
            const Text('✅ Todas as contas em dia!', style: TextStyle(color: kGreen, fontSize: 13))
          else
            ...pendentes.take(3).map((c) => _contaRow(c)),
        ],
      ),
    );
  }

  Widget _contaRow(Conta c) {
    final dias = c.diasRestantes;
    Color cor;
    String label;
    if (dias == null) { cor = kAmber; label = 'Sem data'; }
    else if (dias < 0) { cor = kRed; label = 'Atrasada ${dias.abs()}d'; }
    else if (dias == 0) { cor = kAmber; label = 'Vence hoje'; }
    else if (dias <= 3) { cor = const Color(0xFFF97316); label = '${dias}d restantes'; }
    else { cor = kAmber; label = '${dias}d restantes'; }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(c.nome, style: const TextStyle(fontSize: 13))),
          Text(_fmt(c.valor), style: TextStyle(color: cor, fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: cor.withOpacity(0.7), fontSize: 10)),
        ],
      ),
    );
  }
}

class _CategoriasBars extends StatelessWidget {
  final Map<String, double> data;
  final double total;
  const _CategoriasBars({required this.data, required this.total});

  @override
  Widget build(BuildContext context) {
    final sorted = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxV = data.values.fold(0.0, (a, b) => b > a ? b : a);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Gastos por categoria', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          if (sorted.isEmpty)
            const Text('Nenhuma despesa ainda', style: TextStyle(color: kTextSec, fontSize: 13))
          else
            ...sorted.map((e) {
              final pct = total > 0 ? e.value / total : 0.0;
              const catColors = {
                '🛒 Mercado':    kCyanLight, '💊 Saúde':      Color(0xFFF472B6),
                '⛽ Combustível': Color(0xFFA5B4FC), '🎭 Lazer': kRed,
                '🍔 Alimentação': kAmber,    '🏠 Moradia':    kGreen,
                '📦 Outros':     kTextSec,
              };
              final cor = catColors[e.key] ?? kTextSec;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key, style: const TextStyle(fontSize: 12)),
                        Text('${_fmt(e.value)} (${(pct * 100).toStringAsFixed(0)}%)',
                            style: const TextStyle(fontSize: 11, color: kTextSec)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: maxV > 0 ? e.value / maxV : 0,
                        backgroundColor: Colors.white.withOpacity(0.06),
                        valueColor: AlwaysStoppedAnimation(cor),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _UltimosLancamentos extends StatelessWidget {
  final List<Despesa> despesas;
  final List<Receita> receitas;
  const _UltimosLancamentos({required this.despesas, required this.receitas});

  @override
  Widget build(BuildContext context) {
    final all = <Map<String, dynamic>>[
      ...despesas.take(10).map((d) => {'tipo': 'D', 'data': d.data, 'titulo': d.descricao, 'valor': d.valor, 'cat': d.categoria, 'por': d.adicionadoPor}),
      ...receitas.take(10).map((r) => {'tipo': 'R', 'data': r.data, 'titulo': r.fonte,    'valor': r.valor, 'cat': r.categoria, 'por': r.adicionadoPor}),
    ]..sort((a, b) => (b['data'] as String).compareTo(a['data'] as String));
    final visible = all.take(5).toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Últimos lançamentos', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (visible.isEmpty)
            const Text('Sem lançamentos', style: TextStyle(color: kTextSec, fontSize: 13))
          else
            ...visible.map((tx) {
              final isExp = tx['tipo'] == 'D';
              return TxTile(
                titulo: tx['titulo'],
                subtitulo: '${_fmtData(tx['data'])}${(tx['por'] as String).isNotEmpty ? ' · ${tx['por']}' : ''}',
                valor: tx['valor'],
                isExpense: isExp,
                emoji: isExp ? '💸' : '💰',
                iconBg: (isExp ? kRed : kGreen).withOpacity(0.12),
              );
            }),
        ],
      ),
    );
  }
}
