# CasaControl 🏠

App mobile Flutter para controle financeiro familiar com scanner de NFC-e e sincronização em tempo real entre dispositivos via Firebase.

## Funcionalidades

- **Dashboard** — saldo, receitas, despesas, contas pendentes, gastos por categoria
- **Despesas** — CRUD completo com busca e filtro por categoria
- **Receitas** — registro de entradas por fonte
- **Contas** — contas fixas com status pago/pendente + quem pagou e quando
- **Cartões** — gerenciamento de cartões de crédito com limite e fatura
- **Scanner NFC-e** — câmera QR Code + URL manual para parsear nota fiscal
- **Metas** — metas financeiras com progress bar e depósitos
- **Relatórios** — gráfico pizza por categoria, barras mensais, top despesas
- **Multi-dispositivo** — sincronização em tempo real (Firebase Firestore)
- **Moradores** — cada aparelho se identifica; "quem pagou" registrado nas contas

---

## Setup Firebase (obrigatório para multi-dispositivo)

1. Acesse [firebase.google.com](https://firebase.google.com) e crie um projeto (gratuito)
2. Habilite **Authentication → Método de login → Anônimo**
3. Habilite **Firestore Database** (modo teste)
4. Adicione um app Android com package `com.casacontrol.app`
5. Baixe `google-services.json` e coloque em `android/app/`
6. Configure as **Regras do Firestore**:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

7. Instale o FlutterFire CLI e gere `firebase_options.dart`:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

---

## Rodar localmente

```bash
# Pré-requisitos: Flutter SDK 3.22+
flutter pub get
flutter run
```

## Build APK manual

```bash
flutter build apk --release --split-per-abi
# APK em: build/app/outputs/apk/release/
```

---

## Build automático via GitHub Actions

O workflow `.github/workflows/build-apk.yml` gera o APK a cada push na `main`.

### Configurar Secrets no GitHub

Em **Settings → Secrets → Actions**, adicione:

| Secret | Onde encontrar |
|--------|---------------|
| `FIREBASE_API_KEY` | Firebase Console → Configurações do projeto → SDK |
| `FIREBASE_APP_ID` | Firebase Console → Configurações → App Android |
| `FIREBASE_PROJECT_ID` | Firebase Console → Configurações |
| `FIREBASE_SENDER_ID` | Firebase Console → Cloud Messaging |
| `FIREBASE_BUCKET` | Firebase Console → Storage |
| `GOOGLE_SERVICES_JSON` | Conteúdo completo do arquivo `google-services.json` |

Após o primeiro push bem-sucedido, o APK aparece em **Releases** no repositório.

---

## Estrutura

```
lib/
├── main.dart               # Entry point, inicialização Firebase
├── app_state.dart          # ChangeNotifier — estado global + listeners Firestore
├── firebase_options.dart   # Gerado pelo flutterfire configure
├── models.dart             # Todos os modelos de dados
├── theme.dart              # Design system (cores, gradientes, ThemeData)
├── services/
│   ├── firestore_service.dart   # CRUD Firestore (stream + futures)
│   └── nfce_service.dart        # Parser HTTP de notas fiscais eletrônicas
├── screens/
│   ├── home_screen.dart         # Shell com bottom nav + drawer
│   ├── setup_screen.dart        # Primeiro uso: nome + avatar
│   ├── dashboard_screen.dart    # Visão geral financeira
│   ├── despesas_screen.dart     # Lista + CRUD de despesas
│   ├── receitas_screen.dart     # Lista + CRUD de receitas
│   ├── contas_screen.dart       # Contas com pago/pendente
│   ├── cartoes_screen.dart      # Cartões de crédito
│   ├── scanner_screen.dart      # QR + URL → parse NFC-e
│   ├── metas_screen.dart        # Metas financeiras
│   └── relatorios_screen.dart   # Gráficos e análises
└── widgets/
    ├── glass_card.dart     # Card glassmorphism reutilizável
    ├── stat_card.dart      # Card de estatística
    └── tx_tile.dart        # Linha de transação
```
