import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';
import 'services/firestore_service.dart';

class AppState extends ChangeNotifier {
  // ── Auth ──────────────────────────────────────────────────────────────────
  Morador? currentUser;
  bool loading = true;
  bool setupNeeded = false;

  // ── Dados ─────────────────────────────────────────────────────────────────
  List<Despesa>  despesas  = [];
  List<Receita>  receitas  = [];
  List<Conta>    contas    = [];
  List<Cartao>   cartoes   = [];
  List<Meta>     metas     = [];
  List<NotaFiscal> historico = [];
  List<Morador>  moradores = [];

  // ── Subscriptions ─────────────────────────────────────────────────────────
  final List<StreamSubscription> _subs = [];

  Future<void> init() async {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user == null) {
        await FirebaseAuth.instance.signInAnonymously();
        return;
      }
      final m = await FirestoreService.morador(user.uid);
      if (m == null) {
        loading = false;
        setupNeeded = true;
        notifyListeners();
      } else {
        currentUser = m;
        _attachListeners();
        loading = false;
        setupNeeded = false;
        notifyListeners();
      }
    });
  }

  Future<void> completarSetup(String nome, String avatar, String cor) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final m = Morador(uid: uid, nome: nome, avatar: avatar, cor: cor);
    await FirestoreService.salvarMorador(m);
    currentUser = m;
    _attachListeners();
    setupNeeded = false;
    notifyListeners();
  }

  void _attachListeners() {
    _subs.add(FirestoreService.moradores().listen((v)  { moradores = v; notifyListeners(); }));
    _subs.add(FirestoreService.despesas().listen((v)   { despesas = v;  notifyListeners(); }));
    _subs.add(FirestoreService.receitas().listen((v)   { receitas = v;  notifyListeners(); }));
    _subs.add(FirestoreService.contas().listen((v)     { contas = v;    notifyListeners(); }));
    _subs.add(FirestoreService.cartoes().listen((v)    { cartoes = v;   notifyListeners(); }));
    _subs.add(FirestoreService.metas().listen((v)      { metas = v;     notifyListeners(); }));
    _subs.add(FirestoreService.historico().listen((v)  { historico = v; notifyListeners(); }));
  }

  @override
  void dispose() {
    for (final s in _subs) { s.cancel(); }
    super.dispose();
  }

  // ── Helpers financeiros ───────────────────────────────────────────────────
  double get totalReceitas => receitas.fold(0, (s, r) => s + r.valor);
  double get totalDespesas => despesas.fold(0, (s, d) => s + d.valor);
  double get saldo => totalReceitas - totalDespesas;

  Map<String, double> get porCategoria {
    final map = <String, double>{};
    for (final d in despesas) {
      map[d.categoria] = (map[d.categoria] ?? 0) + d.valor;
    }
    return map;
  }

  List<Conta> get contasPendentes => contas.where((c) => !c.pago).toList();
  List<Conta> get contasPagas     => contas.where((c) =>  c.pago).toList();
}
