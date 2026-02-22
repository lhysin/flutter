import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'grow_repository.dart';

final growRepositoryProvider = Provider<GrowRepository>((ref) {
  return GrowRepository();
});
