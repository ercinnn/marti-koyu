import 'package:marti_koyu/data/progress_store.dart';

class MemoryStore implements ProgressStore {
  MemoryStore([this.text]);

  String? text;
  String? broken;
  bool fails = false;

  void _check() {
    if (fails) throw StateError('storage blocked');
  }

  @override
  Future<String?> read() async {
    _check();
    return text;
  }

  @override
  Future<void> write(String value) async {
    _check();
    text = value;
  }

  @override
  Future<void> keepBroken(String value) async => broken = value;
}
