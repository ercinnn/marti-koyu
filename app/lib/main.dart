import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/progress_store.dart';
import 'state/progress_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = BrowserProgressStore();
  final progress = await loadProgress(store);
  runApp(
    ProviderScope(
      overrides: [
        progressStoreProvider.overrideWithValue(store),
        initialProgressProvider.overrideWithValue(progress),
      ],
      child: const MartiKoyuApp(),
    ),
  );
}
