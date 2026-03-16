import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client.dart';
import '../../features/hardware_stash/data/datasources/perfume_local_data_source.dart';
import '../../features/hardware_stash/data/datasources/perfume_remote_data_source.dart';
import '../../features/hardware_stash/data/repositories/perfume_repository_impl.dart';
import '../../features/hardware_stash/domain/repositories/perfume_repository.dart';
import '../../features/hardware_stash/domain/usecases/add_perfume.dart';
import '../../features/hardware_stash/domain/usecases/analyze_image.dart';
import '../../features/hardware_stash/domain/usecases/delete_perfume.dart';
import '../../features/hardware_stash/domain/usecases/get_perfumes.dart';
import '../../features/hardware_stash/domain/usecases/import_perfumes.dart';
import '../../features/hardware_stash/domain/usecases/get_perfume_description.dart';
import '../../features/hardware_stash/presentation/bloc/perfume_bloc.dart';

final getIt = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  final dioClient = DioClient();
  getIt.registerLazySingleton(() => dioClient.dio);

  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton(() => sharedPreferences);

  await Hive.initFlutter();
  final aiCacheBox = await Hive.openBox<String>('ai_cache');
  getIt.registerLazySingleton(() => aiCacheBox);

  // Data sources
  getIt.registerLazySingleton<PerfumeLocalDataSource>(
    () => PerfumeLocalDataSourceImpl(),
  );
  getIt.registerLazySingleton<PerfumeRemoteDataSource>(
    () => PerfumeRemoteDataSourceImpl(getIt()),
  );

  // Repositories
  getIt.registerLazySingleton<PerfumeRepository>(
    () => PerfumeRepositoryImpl(
      localDataSource: getIt(),
      remoteDataSource: getIt(),
      aiCacheBox: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton(() => GetPerfumes(getIt()));
  getIt.registerLazySingleton(() => AddPerfume(getIt()));
  getIt.registerLazySingleton(() => DeletePerfume(getIt()));
  getIt.registerLazySingleton(() => ImportPerfumes(getIt()));
  getIt.registerLazySingleton(() => GetPerfumeDescription(getIt()));
  getIt.registerLazySingleton(() => AnalyzeImage(getIt()));

  // BLoC
  getIt.registerLazySingleton(
    () => PerfumeBloc(
      getPerfumes: getIt(),
      addPerfume: getIt(),
      deletePerfume: getIt(),
      importPerfumes: getIt(),
      getPerfumeDescription: getIt(),
      analyzeImage: getIt(),
    ),
  );
}
