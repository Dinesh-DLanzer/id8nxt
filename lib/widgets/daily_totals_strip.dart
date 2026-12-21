import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Dark forest-obsidian hero summary card showing today's real visit counts
/// and a subtle emerald sync progress bar.
class DailyTotalsStrip extends StatelessWidget {
  const DailyTotalsStrip({
    super.key,
    required this.total,
    required this.synced,
    required this.outstanding,
  });

  final int total;
  final int synced;
  final int outstanding;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final progress = total == 0 ? 0.0 : (synced / total).clamp(0.0, 1.0);
    final items = [
      (label: 'Total', value: total, color: FieldnoteColors.surface),
      (
        label: 'Synced',
        value: synced,
        color: synced > 0
            ? FieldnoteColors.primaryBright
            : FieldnoteColors.surface,
      ),
      (
        label: 'Outstanding',
        value: outstanding,
        color: outstanding > 0
            ? const Color(0xFFFBBF24)
            : FieldnoteColors.surface,
      ),
    ];

    return Semantics(
      container: true,
      child: Container(
        decoration: const BoxDecoration(
          color: FieldnoteColors.heroSurface,
          borderRadius: FieldnoteSpacing.heroBorderRadius,
          boxShadow: FieldnoteSpacing.heroShadow,
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final stacked =
                    constraints.maxWidth < 260 ||
                    (constraints.maxWidth < 360 && textScale > 1.45);

                if (stacked) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            height: 16,
                            color: FieldnoteColors.heroBorder,
                          ),
                        _StackedMetricRow(
                          label: items[i].label,
                          value: items[i].value,
                          color: items[i].color,
                        ),
                      ],
                    ],
                  );
                }

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0)
                          const VerticalDivider(
                            width: 24,
                            thickness: 1,
                            color: FieldnoteColors.heroBorder,
                          ),
                        Expanded(
                          child: _MetricCell(
                            label: items[i].label,
                            value: items[i].value,
                            color: items[i].color,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: FieldnoteSpacing.pillBorderRadius,
              child: SizedBox(
                height: 5,
                width: double.infinity,
                child: ColoredBox(
                  color: FieldnoteColors.heroTrack,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: FieldnoteSpacing.motionDuration(context, 320),
                      curve: Curves.easeOutCubic,
                      widthFactor: progress,
                      heightFactor: 1,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: FieldnoteColors.primaryBright,
                          borderRadius: FieldnoteSpacing.pillBorderRadius,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: FieldnoteSpacing.motionDuration(context),
          child: Text(
            '$value',
            key: ValueKey<int>(value),
            style: textTheme.headlineMedium?.copyWith(
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(
            color: FieldnoteColors.heroMutedText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _StackedMetricRow extends StatelessWidget {
  const _StackedMetricRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: FieldnoteColors.heroMutedText,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$value',
          style: textTheme.titleLarge?.copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
