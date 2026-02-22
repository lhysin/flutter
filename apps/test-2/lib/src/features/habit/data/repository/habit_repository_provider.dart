import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/repository/habit_repository.dart';
import '../source/habit_local_data_source.dart';
import 'habit_repository_impl.dart';

part 'habit_repository_provider.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  return AppDatabase();
}

@riverpod
HabitLocalDataSource habitLocalDataSource(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return HabitLocalDataSource(db);
}

@riverpod
HabitRepository habitRepository(Ref ref) {
  final dataSource = ref.watch(habitLocalDataSourceProvider);
  return HabitRepositoryImpl(dataSource);
}
