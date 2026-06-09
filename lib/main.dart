import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'app_state.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/setup_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Orientação apenas portrait
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Barra de status transparente
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0A0C10),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Locale pt_BR para intl
  await initializeDateFormatting('pt_BR');

  // Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: const CasaControlApp(),
    ),
  );
}

class CasaControlApp extends StatelessWidget {
  const CasaControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CasaControl',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _Root(),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();

    if (s.loading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: kCyan, strokeWidth: 2),
              SizedBox(height: 16),
              Text('Conectando...', style: TextStyle(color: kTextSec, fontSize: 14)),
            ],
          ),
        ),
      );
    }

    if (s.setupNeeded) return const SetupScreen();
    return const HomeScreen();
  }
}
