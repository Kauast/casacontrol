import 'package:http/http.dart' as http;

class ProdutoNFCe {
  final String nome;
  final double quantidade;
  final String unidade;
  final double valorUnitario;
  final double valorTotal;

  ProdutoNFCe({
    required this.nome,
    required this.quantidade,
    required this.unidade,
    required this.valorUnitario,
    required this.valorTotal,
  });
}

class ResultadoNFCe {
  final String mercado;
  final String cnpj;
  final double total;
  final String data;
  final List<ProdutoNFCe> produtos;

  ResultadoNFCe({
    required this.mercado,
    required this.cnpj,
    required this.total,
    required this.data,
    required this.produtos,
  });
}

class NfceService {
  /// Faz request direto à URL da NFC-e (app nativo não tem CORS).
  /// Parseia o HTML retornado pelo portal SEFAZ de cada estado.
  static Future<ResultadoNFCe> parsear(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'Mozilla/5.0 CasaControl/1.0'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Erro HTTP ${response.statusCode}');
      }

      final html = response.body;
      return _parseHtml(html, url);
    } catch (e) {
      throw Exception('Falha ao ler a nota: $e');
    }
  }

  static ResultadoNFCe _parseHtml(String html, String url) {
    // ── Mercado ──────────────────────────────────────────────────────────────
    String mercado = _extrair(html, RegExp(r'<span[^>]*class="[^"]*NomEmit[^"]*"[^>]*>([^<]+)<', caseSensitive: false))
        ?? _extrair(html, RegExp(r'<div[^>]*id="conteudo"[^>]*>.*?<p[^>]*>(.*?)</p>', dotAll: true))
        ?? 'Supermercado';

    // ── CNPJ ─────────────────────────────────────────────────────────────────
    String cnpj = _extrair(html, RegExp(r'(\d{2}\.\d{3}\.\d{3}/\d{4}-\d{2})')) ?? '';

    // ── Data ─────────────────────────────────────────────────────────────────
    String data = DateTime.now().toIso8601String().substring(0, 10);
    final dataMatch = RegExp(r'(\d{2}/\d{2}/\d{4})').firstMatch(html);
    if (dataMatch != null) {
      final parts = dataMatch.group(1)!.split('/');
      data = '${parts[2]}-${parts[1]}-${parts[0]}';
    }

    // ── Total ─────────────────────────────────────────────────────────────────
    double total = 0;
    final totalMatch = RegExp(r'(?:Total|TOTAL|Valor Total)[^\d]*(\d+[.,]\d{2})').firstMatch(html);
    if (totalMatch != null) {
      total = _parseMoeda(totalMatch.group(1)!);
    }

    // ── Produtos ─────────────────────────────────────────────────────────────
    final produtos = <ProdutoNFCe>[];
    final regProduto = RegExp(
      r'<span[^>]*class="[^"]*txtTit[^"]*"[^>]*>(.*?)</span>.*?'
      r'Qtd(?:e)?[^>]*>([^<]+)<.*?'
      r'UN[^>]*>([^<]+)<.*?'
      r'Vl\s*Unit[^>]*>([^<]+)<.*?'
      r'Vl\s*Tot[^>]*>([^<]+)<',
      dotAll: true, caseSensitive: false,
    );
    for (final m in regProduto.allMatches(html)) {
      produtos.add(ProdutoNFCe(
        nome: _limpar(m.group(1) ?? ''),
        quantidade: _parseMoeda(m.group(2) ?? '1'),
        unidade: _limpar(m.group(3) ?? 'UN'),
        valorUnitario: _parseMoeda(m.group(4) ?? '0'),
        valorTotal: _parseMoeda(m.group(5) ?? '0'),
      ));
    }

    // Fallback: se não parseou produtos, cria um item genérico
    if (produtos.isEmpty && total > 0) {
      produtos.add(ProdutoNFCe(
        nome: 'Compra em $mercado',
        quantidade: 1,
        unidade: 'UN',
        valorUnitario: total,
        valorTotal: total,
      ));
    }

    return ResultadoNFCe(
      mercado: mercado.trim(),
      cnpj: cnpj,
      total: total,
      data: data,
      produtos: produtos,
    );
  }

  static String? _extrair(String html, RegExp pattern) {
    final m = pattern.firstMatch(html);
    return m != null ? _limpar(m.group(1) ?? '') : null;
  }

  static String _limpar(String s) =>
      s.replaceAll(RegExp(r'<[^>]+>'), '').replaceAll(RegExp(r'\s+'), ' ').trim();

  static double _parseMoeda(String s) =>
      double.tryParse(s.trim().replaceAll('.', '').replaceAll(',', '.')) ?? 0;
}
