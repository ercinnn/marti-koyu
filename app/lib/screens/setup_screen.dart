import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/progress.dart';
import '../state/progress_provider.dart';
import '../theme.dart';
import 'map_screen.dart';
import 'ui.dart';

/// First start: name and difficulty. The name never leaves the tablet.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _name = TextEditingController();
  late var _difficulty = ref.read(progressProvider).difficulty;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _start() {
    if (_name.text.trim().isEmpty) return;
    ref.read(progressProvider.notifier).setUp(_name.text, _difficulty);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MapScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: babyBlue,
      body: Center(
        // Scrolls when the on-screen keyboard takes half the height.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text('Merhaba! Adın ne?', style: titleStyle),
              const SizedBox(height: 16),
              SizedBox(
                width: 420,
                child: TextField(
                  controller: _name,
                  maxLength: Progress.maxNameLength,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.words,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: const TextStyle(fontSize: 32, color: deepBlue),
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                  onSubmitted: (_) => _start(),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Oyun nasıl olsun?', style: bodyStyle),
              const SizedBox(height: 12),
              DifficultyPicker(
                selected: _difficulty,
                onChanged: (value) => setState(() => _difficulty = value),
              ),
              const SizedBox(height: 32),
              ListenableBuilder(
                listenable: _name,
                builder: (context, _) => BigButton(
                  'Başla',
                  onPressed: _name.text.trim().isEmpty ? null : _start,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
