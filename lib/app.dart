import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/train_repository.dart';
import 'features/connectivity/cubit/connectivity_cubit.dart';
import 'features/home/bloc/home_bloc.dart';
import 'features/settings/cubit/settings_cubit.dart';
import 'features/settings/cubit/settings_state.dart';
import 'router.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.repository,
    required this.homeBloc,
    required this.settingsCubit,
  });

  final TrainRepository repository;
  final HomeBloc homeBloc;
  final SettingsCubit settingsCubit;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [RepositoryProvider.value(value: repository)],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: settingsCubit),
          BlocProvider.value(value: homeBloc),
          BlocProvider(create: (_) => ConnectivityCubit()),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settings) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Lokshakti',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            routerConfig: appRouter,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(settings.fontScale.factor),
              ),
              child: child!,
            ),
          ),
        ),
      ),
    );
  }
}
