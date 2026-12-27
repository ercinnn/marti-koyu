import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/browser_provider.dart';
import '../state/progress_provider.dart';
import '../theme.dart';
import 'ui.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _message = '';

  void _download() {
    final day = DateTime.now().toIso8601String().substring(0, 10);
    ref
        .read(browserProvider)
        .downloadText(
          'marti-koyu-yedek-$day.json',
          ref.read(progressProvider).encode(),
        );
    setState(() => _message = 'Yedek, indirilenler klasörüne kaydediliyor.');
  }

  Future<void> _restore() async {
    String message;
    try {
      final text = await ref.read(browserProvider).pickTextFile();
      if (text == null || !mounted) return;
      ref.read(progressProvider.notifier).restore(text);
      message = 'İlerleme geri yüklendi.';
    } on FormatException {
      message = 'Bu dosya oyunun yedeği değil. Hiçbir şey değişmedi.';
    } catch (error) {
      debugPrint('Restore failed: $error');
      message = 'Dosya okunamadı. Hiçbir şey değişmedi.';
    }
    if (mounted) setState(() => _message = message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: babyBlue,
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text('Ayarlar', style: titleStyle),
                  const SizedBox(height: 24),
                  const Text('Zorluk', style: bodyStyle),
                  const SizedBox(height: 12),
                  DifficultyPicker(
                    selected: ref.watch(
                      progressProvider.select((p) => p.difficulty),
                    ),
                    onChanged: ref
                        .read(progressProvider.notifier)
                        .setDifficulty,
                  ),
                  const SizedBox(height: 32),
                  const Text('Yedek (anne ve babalar için)', style: bodyStyle),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      BigButton(
                        'Yedeği indir',
                        primary: false,
                        onPressed: _download,
                      ),
                      BigButton(
                        'Geri yükle',
                        primary: false,
                        onPressed: _restore,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(_message, textAlign: TextAlign.center, style: bodyStyle),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 16,
            child: RoundIconButton(
              icon: Icons.home_rounded,
              label: 'Ana ekran',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
