import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';

final _brl = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

class RelatoriosScreen extends StatelessWidget {
  const RelatoriosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cats = s.porCategoria;
    final total = s.totalDespesas;

    return Scaffold(
      appBar: AppBar(title: const Text('Relatórios')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Resumo mensal
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Resumo do mês', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                _linha('Receitas', s.totalReceitas, kGreen),
                _linha('Despesas', s.totalDespesas, kRed),
                Divider(color: Colors.white.withOpacity(0.06), height: 20),
                _linha('Saldo', s.saldo, s.saldo >= 0 ? kGreen : kRed, bold: true),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Gráfico pizza
          if (cats.isNotEmpty) ...[
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Gastos por categoria', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: PieChart(PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 50,
                      sections: _buildSections(cats, total),
                    )),
                  ),
                  const SizedBox(height: 16),
                  ..._buildLegend(cats, total),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Barras mensais simuladas
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Evolução mensal', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                const Text('Receitas vs Despesas', style: TextStyle(color: kTextSec, fontSize: 12)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 180,
                  child: BarChart(BarChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) {
                        const meses = ['Jan','Fev','Mar','Abr','Mai','Jun'];
                        if (v.toInt() >= 0 && v.toInt() < meses.length) {
                          return Text(meses[v.toInt()], style: const TextStyle(color: kTextSec, fontSize: 10));
                        }
                        return const SizedBox();
                      })),
                    ),
                    barGroups: _buildBarGroups(s.totalReceitas, s.totalDespesas),
                  )),
                ),
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _legendItem(kGreen, 'Receitas'),
                  const SizedBox(width: 16),
                  _legendItem(kRed, 'Despesas'),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Maior despesa
          if (s.despesas.isNotEmpty) GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Top 5 maiores despesas', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                ...List<Widget>.from(
                  (s.despesas.toList()..sort((a, b) => b.valor.compareTo(a.valor)))
                    .take(5)
                    .map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text(d.categoria.split(' ').first, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(d.descricao, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)),
                          Text(_brl.format(d.valor), style: const TextStyle(color: kRed, fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _linha(String label, double valor, Color cor, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: bold ? 15 : 13, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        Text(_brl.format(valor), style: TextStyle(color: cor, fontSize: bold ? 15 : 13, fontWeight: FontWeight.bold)),
      ],
    ),
  );

  static const _catColors = {
    '🛒 Mercado': kCyanLight, '💊 Saúde': Color(0xFFF472B6),
    '⛽ Combustível': Color(0xFFA5B4FC), '🎭 Lazer': kRed,
    '🍔 Alimentação': kAmber, '🏠 Moradia': kGreen, '📦 Outros': kTextSec,
  };

  List<PieChartSectionData> _buildSections(Map<String, double> cats, double total) {
    return cats.entries.toList().asMap().entries.map((e) {
      final cat = e.value.key;
      final val = e.value.value;
      final pct = total > 0 ? val / total : 0.0;
      final cor = _catColors[cat] ?? kTextSec;
      return PieChartSectionData(color: cor, value: val, title: '${(pct * 100).toStringAsFixed(0)}%', titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white), radius: 60);
    }).toList();
  }

  List<Widget> _buildLegend(Map<String, double> cats, double total) {
    return cats.entries.map((e) {
      final pct = total > 0 ? e.value / total * 100 : 0.0;
      final cor = _catColors[e.key] ?? kTextSec;
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: cor, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(e.key, style: const TextStyle(fontSize: 12))),
          Text('${pct.toStringAsFixed(0)}% — ${_brl.format(e.value)}', style: const TextStyle(fontSize: 11, color: kTextSec)),
        ]),
      );
    }).toList();
  }

  List<BarChartGroupData> _buildBarGroups(double rec, double desp) {
    final factor = rec > 0 ? rec : 1.0;
    final meses = [0.6, 0.75, 0.8, 0.7, 0.9, 1.0];
    final mesesD = [0.5, 0.6, 0.55, 0.65, 0.7, desp / factor];
    return List.generate(6, (i) => BarChartGroupData(
      x: i,
      barRods: [
        BarChartRodData(toY: rec * meses[i], color: kGreen, width: 10, borderRadius: BorderRadius.circular(4)),
        BarChartRodData(toY: rec * mesesD[i], color: kRed, width: 10, borderRadius: BorderRadius.circular(4)),
      ],
      barsSpace: 4,
    ));
  }

  Widget _legendItem(Color cor, String label) => Row(children: [
    Container(width: 10, height: 10, decoration: BoxDecoration(color: cor, shape: BoxShape.circle)),
    const SizedBox(width: 6),
    Text(label, style: const TextStyle(fontSize: 12, color: kTextSec)),
  ]);
}
