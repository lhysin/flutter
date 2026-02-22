import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/app.dart';
import 'src/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: configuredSupabaseUrl,
      anonKey: configuredSupabaseAnonKey,
    );
  } catch (error) {
    // Fallback to demo mode if Supabase is unreachable or not configured.
    debugPrint('Supabase init skipped: $error');
  }

  runApp(const ProviderScope(child: GrowApp()));
}
