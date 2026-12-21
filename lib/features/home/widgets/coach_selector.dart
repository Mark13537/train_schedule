import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:train_schedule/features/home/bloc/home_bloc.dart';
import 'package:train_schedule/features/home/bloc/home_event.dart';
import 'package:train_schedule/features/home/bloc/home_state.dart';

class CoachSelector extends StatelessWidget {
  const CoachSelector({super.key, required this.state});

  final HomeLoaded state;

  @override
  Widget build(BuildContext context) {
    final coaches = state.coaches;
    final selected = state.selectedCoach;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: coaches.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final coach = coaches[i];
          final count = state.coachMap[coach]?.length ?? 0;
          final isSelected = coach == selected;
          return Semantics(
            button: true,
            label: 'Coach $coach, $count ${count == 1 ? 'seat' : 'seats'}',
            selected: isSelected,
            child: ChoiceChip(
              label: Text('$coach  $count',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              selected: isSelected,
              onSelected: (_) =>
                  context.read<HomeBloc>().add(HomeCoachSelected(coach)),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          );
        },
      ),
    );
  }
}
