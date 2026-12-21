import 'package:flutter/material.dart';

import 'package:train_schedule/core/constants/station_constants.dart';
import 'package:train_schedule/core/theme/app_theme.dart';
import 'package:train_schedule/data/models/vbd.dart';

class SeatCard extends StatelessWidget {
  const SeatCard({super.key, required this.vbd});

  final Vbd vbd;

  @override
  Widget build(BuildContext context) {
    final berthColors = Theme.of(context).extension<BerthColors>()!;
    final typeColor = berthColors.forTypeCode(vbd.berthCode);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = _berthLabel();
    final fromName = (stationNameMap[vbd.from] ?? vbd.from).toString();
    final toName = (stationNameMap[vbd.to] ?? vbd.to).toString();

    return Semantics(
      label: 'Seat ${vbd.berthNumber ?? 0}, $label, $fromName to $toName',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outlineVariant),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: typeColor),
              Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$fromName  →  $toName',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Berth  #${vbd.berthNumber ?? 0}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      constraints: const BoxConstraints(maxWidth: 92),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: tt.labelSmall?.copyWith(
                          color: typeColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }

  String _berthLabel() {
    final code = vbd.berthCode;
    if (code == null) return 'NA';
    if (code.endsWith('*')) return code.replaceAll(' *', '');
    return berthCodes[code] ?? code;
  }
}

class SeatCardSkeleton extends StatefulWidget {
  const SeatCardSkeleton({super.key});

  @override
  State<SeatCardSkeleton> createState() => _SeatCardSkeletonState();
}

class _SeatCardSkeletonState extends State<SeatCardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final alpha = 0.07 + 0.09 * _ctrl.value;
        return Container(
          height: 68,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: cs.onSurface.withValues(alpha: alpha),
            borderRadius: BorderRadius.circular(12),
          ),
        );
      },
    );
  }
}
