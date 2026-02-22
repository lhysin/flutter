import 'package:get_it/get_it.dart';
import '../data/datasources/local/hive_database.dart';
import '../data/datasources/local/task_local_datasource.dart';
import '../data/repositories/task_repository.dart';
import '../domain/repositories/i_task_repository.dart';

final getIt = GetIt.instance;

Future<void> initDependencies() async {
  final hiveDatabase = HiveDatabase();
  await hiveDatabase.init();

  getIt.registerSingleton<HiveDatabase>(hiveDatabase);

  getIt.registerLazySingleton<TaskLocalDatasource>(
    () => TaskLocalDatasource(getIt<HiveDatabase>()),
  );

  getIt.registerLazySingleton<ITaskRepository>(
    () => TaskRepository(getIt<TaskLocalDatasource>()),
  );
}
