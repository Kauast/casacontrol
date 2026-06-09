import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';

const _avatares = ['👨','👩','👦','👧','🧑','👴','👵','🧔','👱','🧕','🧒','👶'];
const _cores = ['#06b6d4','#10b981','#f59e0b','#ef4444','#8b5cf6','#ec4899','#3b82f6','#14b8a6'];

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _ctrl = TextEditingController();
  int _avatarIdx = 0;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Orbs
          Positioned(top: -60, left: -60, child: _orb(kCyan)),
          Positioned(bottom: -60, right: -40, child: _orb(kPurple)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Text(_avatares[_avatarIdx], style: const TextStyle(fontSize: 72)),
                  const SizedBox(height: 24),
                  ShaderMask(
                    shaderCallback: (r) => kGradCyan.createShader(r),
                    child: const Text('CasaControl', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  const SizedBox(height: 8),
                  const Text('Como você quer ser identificado?', style: TextStyle(color: kTextSec, fontSize: 14)),
                  const SizedBox(height: 32),

                  // Avatares
                  GlassCard(
                    child: Wrap(
                      spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
                      children: List.generate(_avatares.length, (i) => GestureDetector(
                        onTap: () => setState(() => _avatarIdx = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _avatarIdx == i ? kCyan.withOpacity(0.2) : Colors.white.withOpacity(0.06),
                            border: Border.all(color: _avatarIdx == i ? kCyan : Colors.transparent, width: 2),
                          ),
                          child: Center(child: Text(_avatares[i], style: const TextStyle(fontSize: 24))),
                        ),
                      )),
                    ),
                  ),

                  const SizedBox(height: 16),
                  TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(hintText: 'Seu nome (ex: João, Maria)'),
                    textCapitalization: TextCapitalization.words,
                    maxLength: 20,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _confirmar,
                      child: _loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Entrar na casa →'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmar() async {
    final nome = _ctrl.text.trim();
    if (nome.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Digite seu nome')));
      return;
    }
    setState(() => _loading = true);
    final cor = _cores[_avatarIdx % _cores.length];
    await context.read<AppState>().completarSetup(nome, _avatares[_avatarIdx], cor);
  }

  Widget _orb(Color color) => Container(
    width: 200, height: 200,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.1)),
  );
}
