import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/browser.dart';

final browserProvider = Provider<Browser>((ref) => Browser());
