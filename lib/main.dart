import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/helpers/flavour_config.dart';
import 'core/helpers/network_helper.dart';
import 'data/repositories/train_repository.dart';
import 'features/home/bloc/home_bloc.dart';
import 'features/settings/cubit/settings_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Future.wait([
    Firebase.initializeApp(),
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
  ]);

  FlavorConfig(
    flavor: Flavor.dev,
    appVersion: '1.0.0',
    color: Colors.cyan,
    versionCode: 1,
  );

  final prefs = await SharedPreferences.getInstance();
  final repository = TrainRepository(
    dio: getDio(),
    baseUrl: FlavorConfig.instance.url(),
  );

  runApp(App(
    repository: repository,
    homeBloc: HomeBloc(repository, prefs),
    settingsCubit: SettingsCubit(prefs),
  ));
}
