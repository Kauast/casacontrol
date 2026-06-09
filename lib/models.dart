import 'package:cloud_firestore/cloud_firestore.dart';

// ── Morador ──────────────────────────────────────────────────────────────────
class Morador {
  final String uid;
  final String nome;
  final String avatar;
  final String cor;

  Morador({required this.uid, required this.nome, required this.avatar, required this.cor});

  factory Morador.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Morador(uid: doc.id, nome: d['nome'] ?? '', avatar: d['avatar'] ?? '🏠', cor: d['cor'] ?? '#06b6d4');
  }

  Map<String, dynamic> toMap() => {'nome': nome, 'avatar': avatar, 'cor': cor};
}

// ── Despesa ───────────────────────────────────────────────────────────────────
class Despesa {
  final String id;
  final String descricao;
  final double valor;
  final String data;
  final String categoria;
  final String adicionadoPor;

  Despesa({required this.id, required this.descricao, required this.valor, required this.data, required this.categoria, required this.adicionadoPor});

  factory Despesa.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Despesa(
      id: doc.id,
      descricao: d['descricao'] ?? '',
      valor: (d['valor'] ?? 0).toDouble(),
      data: d['data'] ?? '',
      categoria: d['categoria'] ?? '📦 Outros',
      adicionadoPor: d['adicionadoPor'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'descricao': descricao, 'valor': valor, 'data': data,
    'categoria': categoria, 'adicionadoPor': adicionadoPor,
    'criadoEm': FieldValue.serverTimestamp(),
  };
}

// ── Receita ───────────────────────────────────────────────────────────────────
class Receita {
  final String id;
  final String fonte;
  final double valor;
  final String data;
  final String categoria;
  final String adicionadoPor;

  Receita({required this.id, required this.fonte, required this.valor, required this.data, required this.categoria, required this.adicionadoPor});

  factory Receita.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Receita(
      id: doc.id,
      fonte: d['fonte'] ?? '',
      valor: (d['valor'] ?? 0).toDouble(),
      data: d['data'] ?? '',
      categoria: d['categoria'] ?? '📦 Outros',
      adicionadoPor: d['adicionadoPor'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'fonte': fonte, 'valor': valor, 'data': data,
    'categoria': categoria, 'adicionadoPor': adicionadoPor,
    'criadoEm': FieldValue.serverTimestamp(),
  };
}

// ── Conta ─────────────────────────────────────────────────────────────────────
class Conta {
  final String id;
  final String nome;
  final double valor;
  final String? vence;
  final bool pago;
  final String? pagoPor;
  final String? pagoEm;

  Conta({required this.id, required this.nome, required this.valor, this.vence, required this.pago, this.pagoPor, this.pagoEm});

  int? get diasRestantes {
    if (vence == null) return null;
    final hoje = DateTime.now();
    final v = DateTime.tryParse(vence!);
    if (v == null) return null;
    return v.difference(DateTime(hoje.year, hoje.month, hoje.day)).inDays;
  }

  factory Conta.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    String? pagoEmStr;
    if (d['pagoEm'] is Timestamp) {
      pagoEmStr = (d['pagoEm'] as Timestamp).toDate().toIso8601String().substring(0, 10);
    } else if (d['pagoEm'] is String) {
      pagoEmStr = d['pagoEm'];
    }
    return Conta(
      id: doc.id,
      nome: d['nome'] ?? '',
      valor: (d['valor'] ?? 0).toDouble(),
      vence: d['vence'],
      pago: d['pago'] ?? false,
      pagoPor: d['pagoPor'],
      pagoEm: pagoEmStr,
    );
  }

  Map<String, dynamic> toMap() => {
    'nome': nome, 'valor': valor, 'vence': vence,
    'pago': pago, 'pagoPor': pagoPor, 'pagoEm': pagoEm,
    'criadoEm': FieldValue.serverTimestamp(),
  };
}

// ── Cartão ────────────────────────────────────────────────────────────────────
class Cartao {
  final String id;
  final String banco;
  final String ultimos4;
  final double limite;
  final double faturaAtual;
  final int diaVencimento;

  Cartao({required this.id, required this.banco, required this.ultimos4, required this.limite, required this.faturaAtual, required this.diaVencimento});

  factory Cartao.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Cartao(
      id: doc.id,
      banco: d['banco'] ?? '',
      ultimos4: d['ultimos4'] ?? '0000',
      limite: (d['limite'] ?? 0).toDouble(),
      faturaAtual: (d['faturaAtual'] ?? 0).toDouble(),
      diaVencimento: d['diaVencimento'] ?? 10,
    );
  }

  Map<String, dynamic> toMap() => {
    'banco': banco, 'ultimos4': ultimos4, 'limite': limite,
    'faturaAtual': faturaAtual, 'diaVencimento': diaVencimento,
  };
}

// ── Meta ──────────────────────────────────────────────────────────────────────
class Meta {
  final String id;
  final String titulo;
  final String emoji;
  final double meta;
  final double atual;

  Meta({required this.id, required this.titulo, required this.emoji, required this.meta, required this.atual});

  double get progresso => meta > 0 ? (atual / meta).clamp(0.0, 1.0) : 0;

  factory Meta.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Meta(
      id: doc.id,
      titulo: d['titulo'] ?? '',
      emoji: d['emoji'] ?? '🎯',
      meta: (d['meta'] ?? 0).toDouble(),
      atual: (d['atual'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {'titulo': titulo, 'emoji': emoji, 'meta': meta, 'atual': atual};
}

// ── Nota Fiscal ───────────────────────────────────────────────────────────────
class NotaFiscal {
  final String id;
  final String mercado;
  final String cnpj;
  final double total;
  final String data;
  final List<String> produtos;
  final String adicionadoPor;

  NotaFiscal({required this.id, required this.mercado, required this.cnpj, required this.total, required this.data, required this.produtos, required this.adicionadoPor});

  factory NotaFiscal.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return NotaFiscal(
      id: doc.id,
      mercado: d['mercado'] ?? '',
      cnpj: d['cnpj'] ?? '',
      total: (d['total'] ?? 0).toDouble(),
      data: d['data'] ?? '',
      produtos: List<String>.from(d['produtos'] ?? []),
      adicionadoPor: d['adicionadoPor'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'mercado': mercado, 'cnpj': cnpj, 'total': total,
    'data': data, 'produtos': produtos, 'adicionadoPor': adicionadoPor,
    'criadoEm': FieldValue.serverTimestamp(),
  };
}

// ── Categorias ────────────────────────────────────────────────────────────────
const kCategoriasDespesa = [
  '🛒 Mercado', '💊 Saúde', '⛽ Combustível', '🎭 Lazer',
  '🍔 Alimentação', '🏠 Moradia', '📦 Outros',
];

const kCategoriasReceita = [
  '💼 Salário', '💻 Freela', '📈 Investimento', '🎁 Presente', '📦 Outros',
];

const kBancos = ['Nubank', 'Itaú', 'Bradesco', 'Santander', 'Inter', 'C6 Bank', 'BTG', 'Outro'];
