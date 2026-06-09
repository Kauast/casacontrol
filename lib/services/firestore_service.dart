import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models.dart';

class FirestoreService {
  static final _db   = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static String get _uid => _auth.currentUser!.uid;

  // ── Moradores ─────────────────────────────────────────────────────────────
  static Stream<List<Morador>> moradores() =>
      _db.collection('moradores').snapshots().map(
        (s) => s.docs.map(Morador.fromDoc).toList(),
      );

  static Future<Morador?> morador(String uid) async {
    final doc = await _db.collection('moradores').doc(uid).get();
    return doc.exists ? Morador.fromDoc(doc) : null;
  }

  static Future<void> salvarMorador(Morador m) =>
      _db.collection('moradores').doc(m.uid).set(m.toMap());

  // ── Despesas ──────────────────────────────────────────────────────────────
  static Stream<List<Despesa>> despesas() =>
      _db.collection('despesas').orderBy('criadoEm', descending: true).snapshots().map(
        (s) => s.docs.map(Despesa.fromDoc).toList(),
      );

  static Future<void> addDespesa(Despesa d) =>
      _db.collection('despesas').add(d.toMap());

  static Future<void> deleteDespesa(String id) =>
      _db.collection('despesas').doc(id).delete();

  // ── Receitas ──────────────────────────────────────────────────────────────
  static Stream<List<Receita>> receitas() =>
      _db.collection('receitas').orderBy('criadoEm', descending: true).snapshots().map(
        (s) => s.docs.map(Receita.fromDoc).toList(),
      );

  static Future<void> addReceita(Receita r) =>
      _db.collection('receitas').add(r.toMap());

  static Future<void> deleteReceita(String id) =>
      _db.collection('receitas').doc(id).delete();

  // ── Contas ────────────────────────────────────────────────────────────────
  static Stream<List<Conta>> contas() =>
      _db.collection('contas').orderBy('criadoEm', descending: false).snapshots().map(
        (s) => s.docs.map(Conta.fromDoc).toList(),
      );

  static Future<void> addConta(Conta c) =>
      _db.collection('contas').add(c.toMap());

  static Future<void> pagarConta(String id, String pagoPor) =>
      _db.collection('contas').doc(id).update({
        'pago': true,
        'pagoPor': pagoPor,
        'pagoEm': FieldValue.serverTimestamp(),
      });

  static Future<void> despagarConta(String id) =>
      _db.collection('contas').doc(id).update({
        'pago': false, 'pagoPor': null, 'pagoEm': null,
      });

  static Future<void> deleteConta(String id) =>
      _db.collection('contas').doc(id).delete();

  // ── Cartões ───────────────────────────────────────────────────────────────
  static Stream<List<Cartao>> cartoes() =>
      _db.collection('cartoes').snapshots().map(
        (s) => s.docs.map(Cartao.fromDoc).toList(),
      );

  static Future<void> addCartao(Cartao c) =>
      _db.collection('cartoes').add(c.toMap());

  static Future<void> deleteCartao(String id) =>
      _db.collection('cartoes').doc(id).delete();

  // ── Metas ─────────────────────────────────────────────────────────────────
  static Stream<List<Meta>> metas() =>
      _db.collection('metas').snapshots().map(
        (s) => s.docs.map(Meta.fromDoc).toList(),
      );

  static Future<void> addMeta(Meta m) =>
      _db.collection('metas').add(m.toMap());

  static Future<void> atualizarMeta(String id, double novoAtual) =>
      _db.collection('metas').doc(id).update({'atual': novoAtual});

  static Future<void> deleteMeta(String id) =>
      _db.collection('metas').doc(id).delete();

  // ── Histórico NFC-e ───────────────────────────────────────────────────────
  static Stream<List<NotaFiscal>> historico() =>
      _db.collection('historico').orderBy('criadoEm', descending: true).snapshots().map(
        (s) => s.docs.map(NotaFiscal.fromDoc).toList(),
      );

  static Future<void> salvarNota(NotaFiscal n) async {
    await _db.collection('historico').add(n.toMap());
    await _db.collection('despesas').add({
      'descricao': n.mercado,
      'valor': n.total,
      'data': n.data,
      'categoria': '🛒 Mercado',
      'adicionadoPor': n.adicionadoPor,
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }
}
