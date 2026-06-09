import 'package:flutter/material.dart';
import '../theme.dart';
import 'dashboard_screen.dart';
import 'despesas_screen.dart';
import 'receitas_screen.dart';
import 'contas_screen.dart';
import 'scanner_screen.dart';
import 'cartoes_screen.dart';
import 'metas_screen.dart';
import 'relatorios_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _mainScreens = [
    DashboardScreen(),
    DespesasScreen(),
    ScannerScreen(),
    ReceitasScreen(),
    ContasScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tab, children: _mainScreens),
      floatingActionButton: _tab != 2
          ? null
          : null, // scanner tem seu próprio FAB
      bottomNavigationBar: _buildNav(),
      drawer: _buildDrawer(context),
    );
  }

  Widget _buildNav() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xEE0A0C10),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.grid_view_rounded,   label: 'Início',   idx: 0, current: _tab, onTap: _setTab),
              _NavItem(icon: Icons.shopping_bag_outlined, label: 'Despesas', idx: 1, current: _tab, onTap: _setTab),
              _ScanButton(onTap: () => _setTab(2), active: _tab == 2),
              _NavItem(icon: Icons.trending_up_rounded, label: 'Receitas', idx: 3, current: _tab, onTap: _setTab),
              _NavItem(icon: Icons.receipt_long_outlined, label: 'Contas',  idx: 4, current: _tab, onTap: _setTab),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: kCard,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Menu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: kCyanLight)),
            ),
            const Divider(color: kBorder),
            _DrawerItem(icon: Icons.credit_card, label: 'Cartões', onTap: () { Navigator.pop(context); _push(context, const CartoesScreen()); }),
            _DrawerItem(icon: Icons.flag_outlined, label: 'Metas', onTap: () { Navigator.pop(context); _push(context, const MetasScreen()); }),
            _DrawerItem(icon: Icons.bar_chart_rounded, label: 'Relatórios', onTap: () { Navigator.pop(context); _push(context, const RelatoriosScreen()); }),
          ],
        ),
      ),
    );
  }

  void _setTab(int idx) => setState(() => _tab = idx);

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int idx;
  final int current;
  final ValueChanged<int> onTap;

  const _NavItem({required this.icon, required this.label, required this.idx, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = idx == current;
    return GestureDetector(
      onTap: () => onTap(idx),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? kCyan.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: active ? kCyanLight : kTextMuted),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, color: active ? kCyanLight : kTextMuted, fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool active;
  const _ScanButton({required this.onTap, required this.active});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48, height: 48,
            decoration: BoxDecoration(
              gradient: active ? kGradCyan : const LinearGradient(colors: [Color(0xFF1E2030), Color(0xFF1E2030)]),
              shape: BoxShape.circle,
              boxShadow: active ? [BoxShadow(color: kCyan.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 2))] : [],
            ),
            child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 2),
          Text('Scan', style: TextStyle(fontSize: 10, color: active ? kCyanLight : kTextMuted, fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _DrawerItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: kTextSec),
      title: Text(label),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
