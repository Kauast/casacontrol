import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../models.dart';
import '../services/firestore_service.dart';
import '../services/nfce_service.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});
  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _urlCtrl = TextEditingController();
  final _cam = MobileScannerController();
  bool _scanning = false;
  bool _processando = false;
  bool _camAtiva = false;

  @override
  void dispose() {
    _cam.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final historico = context.watch<AppState>().historico;
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear NFC-e')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        children: [
          // Câmera / Scan zone
          GestureDetector(
            onTap: () => setState(() => _camAtiva = !_camAtiva),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: _camAtiva ? 280 : 160,
              decoration: BoxDecoration(
                border: Border.all(color: kCyan.withOpacity(0.5), width: 2),
                borderRadius: BorderRadius.circular(20),
                color: kCyan.withOpacity(0.04),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: _camAtiva
                    ? MobileScanner(
                        controller: _cam,
                        onDetect: (capture) {
                          final barcode = capture.barcodes.first;
                          final url = barcode.rawValue ?? '';
                          if (url.startsWith('http') && !_processando) {
                            _cam.stop();
                            setState(() => _camAtiva = false);
                            _urlCtrl.text = url;
                            _processarUrl(url);
                          }
                        },
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code_scanner, size: 48, color: kCyan.withOpacity(0.7)),
                          const SizedBox(height: 12),
                          const Text('Toque para ativar a câmera', style: TextStyle(color: kTextSec, fontSize: 14)),
                          const Text('e aponte para o QR Code da NFC-e', style: TextStyle(color: kTextMuted, fontSize: 12)),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // URL manual
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ou cole manualmente', style: TextStyle(fontSize: 12, color: kTextSec, fontWeight: FontWeight.w500, letterSpacing: 0.5)),
                const SizedBox(height: 10),
                TextField(
                  controller: _urlCtrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(hintText: 'URL do QR Code da NFC-e'),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _processando ? null : () => _processarUrl(_urlCtrl.text.trim()),
                    icon: _processando
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.upload, size: 18),
                    label: Text(_processando ? 'Processando...' : 'Processar nota'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Histórico
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Notas salvas', style: TextStyle(fontSize: 12, color: kTextSec, fontWeight: FontWeight.w500, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                if (historico.isEmpty)
                  const Text('Nenhuma nota escaneada', style: TextStyle(color: kTextMuted, fontSize: 13))
                else
                  ...historico.take(10).map((n) => _HistoricoTile(nota: n)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processarUrl(String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cole a URL da NFC-e')));
      return;
    }
    setState(() => _processando = true);
    try {
      final resultado = await NfceService.parsear(url);
      if (!mounted) return;
      await _showConfirmacao(resultado);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e'), backgroundColor: kRed));
    } finally {
      if (mounted) setState(() => _processando = false);
    }
  }

  Future<void> _showConfirmacao(ResultadoNFCe r) async {
    await showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _ConfirmacaoNota(resultado: r, onConfirmar: () async {
        final user = context.read<AppState>().currentUser;
        await FirestoreService.salvarNota(NotaFiscal(
          id: const Uuid().v4(),
          mercado: r.mercado,
          cnpj: r.cnpj,
          total: r.total,
          data: r.data,
          produtos: r.produtos.map((p) => '${p.nome} x${p.quantidade.toStringAsFixed(0)} — R\$ ${p.valorTotal.toStringAsFixed(2)}').toList(),
          adicionadoPor: user?.nome ?? '',
        ));
        if (!ctx.mounted) return;
        Navigator.pop(ctx);
        _urlCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nota fiscal salva! ✓'), backgroundColor: kGreen),
        );
      }),
    );
  }
}

class _HistoricoTile extends StatelessWidget {
  final NotaFiscal nota;
  const _HistoricoTile({required this.nota});

  @override
  Widget build(BuildContext context) {
    final p = nota.data.split('-');
    final data = p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : nota.data;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.06))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(nota.mercado, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13), overflow: TextOverflow.ellipsis)),
                Text('-R\$ ${nota.total.toStringAsFixed(2).replaceAll('.', ',')}', style: const TextStyle(color: kRed, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 2),
            Text('$data · ${nota.produtos.length} itens${nota.adicionadoPor.isNotEmpty ? ' · ${nota.adicionadoPor}' : ''}',
                style: const TextStyle(color: kTextSec, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _ConfirmacaoNota extends StatelessWidget {
  final ResultadoNFCe resultado;
  final VoidCallback onConfirmar;
  const _ConfirmacaoNota({required this.resultado, required this.onConfirmar});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false, initialChildSize: 0.7, maxChildSize: 0.95,
      builder: (_, ctrl) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                const Text('Nota Escaneada', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                const Text('Confirme os dados antes de salvar', style: TextStyle(color: kTextSec, fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: ctrl,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.07))),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(resultado.mercado, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(resultado.cnpj, style: const TextStyle(color: kTextSec, fontSize: 11)),
                      ]),
                      Divider(color: Colors.white.withOpacity(0.06)),
                      ...resultado.produtos.map((p) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text('• ${p.nome}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                            Text('R\$ ${p.valorTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: kTextSec)),
                          ],
                        ),
                      )),
                      Divider(color: Colors.white.withOpacity(0.06)),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('R\$ ${resultado.total.toStringAsFixed(2).replaceAll('.', ',')}', style: const TextStyle(color: kRed, fontWeight: FontWeight.bold, fontSize: 16)),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: kBorder), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Cancelar'),
              )),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton.icon(
                onPressed: onConfirmar,
                style: ElevatedButton.styleFrom(backgroundColor: kGreen),
                icon: const Icon(Icons.save, size: 16),
                label: const Text('Salvar compra'),
              )),
            ]),
          ),
        ],
      ),
    );
  }
}
