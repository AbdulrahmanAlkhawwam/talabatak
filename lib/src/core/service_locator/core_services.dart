import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/env.dart';
import '../helpers/database_helper.dart';
import '../helpers/http_helper.dart';
import '../helpers/storage_helper.dart';

Future<void> initializeCoreServices(GetIt sl) async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await EasyLocalization.ensureInitialized();

  final db = await DatabaseHelperImpl.instance();
  final preferences = await SharedPreferences.getInstance();
  sl
    ..registerLazySingleton<DatabaseHelper>(() => db, dispose: (db) => db.close())
    ..registerLazySingleton<StorageHelper>(() => StorageHelperImpl(preferences))
    ..registerLazySingleton<HttpHelper>(
      () => HttpHelperImpl(
        host: Env.host,
        basePath: '/api',
        client: http.Client(),
        storage: sl(),
      ),
    );
}
