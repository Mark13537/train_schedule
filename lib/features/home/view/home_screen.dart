import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:train_schedule/core/constants/station_constants.dart';
import 'package:train_schedule/core/constants/train_configs.dart';
import 'package:train_schedule/features/home/bloc/home_bloc.dart';
import 'package:train_schedule/features/home/bloc/home_event.dart';
import 'package:train_schedule/features/home/bloc/home_state.dart';
import 'package:train_schedule/features/home/widgets/coach_selector.dart';
import 'package:train_schedule/features/home/widgets/seat_card.dart';
import 'package:train_schedule/features/connectivity/cubit/connectivity_cubit.dart';
import 'package:train_schedule/features/settings/cubit/settings_cubit.dart';
import 'package:train_schedule/features/settings/cubit/settings_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<HomeBloc>();
    if (bloc.state is HomeInitial) {
      final i = bloc.lastTrainIndex;
      bloc.add(HomeSeatsRequested(
        TrainConfigs.forIndex(i),
        trainIndex: i,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: _buildAppBar(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _ConnectivityBanner(),
          _TrainDateSelector(),
          const Expanded(child: _Body()),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      scrolledUnderElevation: 0,
      backgroundColor: cs.primary,
      foregroundColor: cs.onPrimary,
      title: BlocBuilder<HomeBloc, HomeState>(
        buildWhen: (p, c) =>
            p.runtimeType != c.runtimeType ||
            (p is HomeLoaded &&
                c is HomeLoaded &&
                p.selectedTrainIndex != c.selectedTrainIndex),
        builder: (context, state) => Text(
          state is HomeLoaded
              ? TrainConfigs.labels[state.selectedTrainIndex]
              : 'Lokshakti',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
        ),
      ),
      actions: [
        BlocBuilder<HomeBloc, HomeState>(
          buildWhen: (p, c) => (p is HomeLoaded) != (c is HomeLoaded),
          builder: (context, state) {
            if (state is! HomeLoaded) return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(Icons.copy_all_outlined),
              tooltip: 'Copy seat list to clipboard',
              onPressed: () => _copySeats(context, state),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Settings',
          onPressed: () => _showSettings(context),
        ),
      ],
    );
  }

  void _copySeats(BuildContext context, HomeLoaded state) {
    final trainName = TrainConfigs.labels[state.selectedTrainIndex];
    final seats = state.filteredSeats;
    final buf = StringBuffer()
      ..writeln('$trainName — Coach ${state.selectedCoach} '
          '(${seats.length} seat${seats.length == 1 ? '' : 's'})')
      ..writeln();
    for (int i = 0; i < seats.length; i++) {
      final v = seats[i];
      final from = stationNameMap[v.from] ?? v.from ?? '';
      final to = stationNameMap[v.to] ?? v.to ?? '';
      final type = _berthName(v.berthCode);
      buf.writeln('${i + 1}.  #${v.berthNumber}  $type  ·  $from → $to');
    }
    Clipboard.setData(ClipboardData(text: buf.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Seat list copied'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  String _berthName(String? code) {
    if (code == null) return 'NA';
    if (code.endsWith('*')) return code.replaceAll(' *', '');
    return berthCodes[code] ?? code;
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<SettingsCubit>(),
        child: const _SettingsSheet(),
      ),
    );
  }
}

class _TrainDateSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bloc = context.read<HomeBloc>();

    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) {
        int idx(HomeState s) => switch (s) {
              HomeLoaded(:final selectedTrainIndex) => selectedTrainIndex,
              HomeEmpty(:final selectedTrainIndex) => selectedTrainIndex,
              HomeFailure(:final selectedTrainIndex) => selectedTrainIndex,
              _ => -1,
            };
        return idx(p) != idx(c) || p.runtimeType != c.runtimeType;
      },
      builder: (context, state) {
        final selectedIndex = switch (state) {
          HomeLoaded(:final selectedTrainIndex) => selectedTrainIndex,
          HomeEmpty(:final selectedTrainIndex) => selectedTrainIndex,
          HomeFailure(:final selectedTrainIndex) => selectedTrainIndex,
          _ => bloc.lastTrainIndex,
        };

        return Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          color: cs.surfaceContainerLow,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: List.generate(TrainConfigs.labels.length, (i) {
                final active = i == selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(TrainConfigs.labels[i]),
                    selected: active,
                    showCheckmark: false,
                    onSelected: (_) => bloc.add(HomeSeatsRequested(
                      TrainConfigs.forIndex(i),
                      trainIndex: i,
                    )),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) => switch (state) {
        HomeInitial() || HomeLoading() => const _SkeletonBody(),
        HomeLoaded() => _LoadedBody(state: state),
        HomeEmpty() => _StatusBody(
            icon: Icons.train_outlined,
            title: 'No data yet',
            message:
                'Charts are usually ready 4 hours before departure.',
            trainIndex: state.selectedTrainIndex,
          ),
        HomeFailure() => _StatusBody(
            icon: Icons.error_outline_rounded,
            title: 'Request failed',
            message: 'The server could not be reached. Try again.',
            trainIndex: state.selectedTrainIndex,
            isError: true,
          ),
      },
    );
  }
}

class _SkeletonBody extends StatelessWidget {
  const _SkeletonBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        const LinearProgressIndicator(),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            itemCount: 7,
            itemBuilder: (_, __) => const SeatCardSkeleton(),
          ),
        ),
      ],
    );
  }
}

class _StatusBody extends StatelessWidget {
  const _StatusBody({
    required this.icon,
    required this.title,
    required this.message,
    required this.trainIndex,
    this.isError = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final int trainIndex;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bloc = context.read<HomeBloc>();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 56,
                color: isError
                    ? cs.error.withValues(alpha: 0.7)
                    : cs.primary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(title,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(message,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () => bloc.add(HomeSeatsRequested(
                TrainConfigs.forIndex(trainIndex),
                trainIndex: trainIndex,
              )),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadedBody extends StatelessWidget {
  const _LoadedBody({required this.state});

  final HomeLoaded state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoBar(state: state),
        _BerthFilterRow(state: state),
        const SizedBox(height: 4),
        CoachSelector(state: state),
        const Divider(height: 16),
        Expanded(child: _SeatList(state: state)),
      ],
    );
  }
}

class _InfoBar extends StatelessWidget {
  const _InfoBar({required this.state});

  final HomeLoaded state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final labelStyle = tt.labelSmall?.copyWith(color: cs.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    '${state.filteredSeats.length} seats · ${state.selectedCoach}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (!state.isFreshData) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: cs.tertiaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Chart 1',
                      style: labelStyle?.copyWith(
                          color: cs.onTertiaryContainer),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: _LastUpdatedLabel(state.lastUpdated),
          ),
        ],
      ),
    );
  }
}

class _LastUpdatedLabel extends StatefulWidget {
  const _LastUpdatedLabel(this.lastUpdated);

  final DateTime lastUpdated;

  @override
  State<_LastUpdatedLabel> createState() => _LastUpdatedLabelState();
}

class _LastUpdatedLabelState extends State<_LastUpdatedLabel> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30),
        (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diff = DateTime.now().difference(widget.lastUpdated);
    final label = diff.inMinutes < 1 ? 'just now' : '${diff.inMinutes}m ago';
    return Text(
      label,
      style: Theme.of(context)
          .textTheme
          .labelSmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}

class _BerthFilterRow extends StatelessWidget {
  const _BerthFilterRow({required this.state});

  final HomeLoaded state;

  static const _names = {
    'L': 'Lower',
    'M': 'Middle',
    'U': 'Upper',
    'P': 'Side Upper',
    'R': 'Side Lower',
  };

  @override
  Widget build(BuildContext context) {
    final types = state.availableBerthTypes.toList()..sort();
    if (types.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: types.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final code = types[i];
          final active =
              state.berthFilter.isEmpty || state.berthFilter.contains(code);
          return FilterChip(
            label: Text(_names[code] ?? code),
            selected: active,
            visualDensity: VisualDensity.compact,
            showCheckmark: false,
            onSelected: (_) {
              final cur = state.berthFilter;
              final Set<String> next;
              if (cur.isEmpty) {
                next = {code};
              } else if (cur.contains(code) && cur.length == 1) {
                next = {};
              } else if (cur.contains(code)) {
                next = cur.difference({code});
              } else {
                next = cur.union({code});
              }
              context.read<HomeBloc>().add(HomeBerthFilterChanged(next));
            },
          );
        },
      ),
    );
  }
}

class _SeatList extends StatelessWidget {
  const _SeatList({required this.state});

  final HomeLoaded state;

  @override
  Widget build(BuildContext context) {
    final seats = state.filteredSeats;
    if (seats.isEmpty) {
      return Center(
        child: Text(
          state.berthFilter.isNotEmpty
              ? 'No seats match the selected filters'
              : 'No seats in this coach',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<HomeBloc>();
        bloc.add(HomeSeatsRequested(
          TrainConfigs.forIndex(state.selectedTrainIndex),
          trainIndex: state.selectedTrainIndex,
        ));
        await bloc.stream.firstWhere((s) => s is! HomeLoading);
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: seats.length,
        itemBuilder: (context, i) => SeatCard(vbd: seats[i]),
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) {
        final cubit = context.read<SettingsCubit>();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: cs.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Settings', style: tt.titleLarge),
                const SizedBox(height: 20),
                Text('Appearance', style: tt.labelMedium),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (s) => cubit.setThemeMode(s.first),
                ),
                const SizedBox(height: 20),
                Text('Font Size', style: tt.labelMedium),
                const SizedBox(height: 10),
                SegmentedButton<FontScale>(
                  showSelectedIcon: false,
                  segments: FontScale.values
                      .map((s) => ButtonSegment(
                            value: s,
                            label: Text(s.label),
                          ))
                      .toList(),
                  selected: {settings.fontScale},
                  onSelectionChanged: (s) => cubit.setFontScale(s.first),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConnectivityBanner extends StatelessWidget {
  const _ConnectivityBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, bool>(
      builder: (context, isOnline) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: isOnline
            ? const SizedBox.shrink()
            : ColoredBox(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi_off_rounded,
                        size: 16,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'You\'re offline',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
