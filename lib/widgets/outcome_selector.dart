import 'package:material_ui/material_ui.dart';

import '../data/visit.dart';
import '../theme.dart';
import 'visit_card.dart';

/// Tactile elevated outcome cards with color-coded icon badges.
/// Uses single-column cards on narrow/scaled screens and 2 columns when wide.
class OutcomeSelector extends StatelessWidget {
  const OutcomeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    this.errorText,
  });

  final Outcome? selected;
  final ValueChanged<Outcome> onSelected;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final outcomes = Outcome.values;

    Widget buildTile(Outcome outcome) => _OutcomeTile(
      outcome: outcome,
      isSelected: selected == outcome,
      enabled: enabled,
      hasError: errorText != null,
      onTap: () => onSelected(outcome),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = (constraints.maxWidth < 400 || textScale > 1.3)
                ? 1
                : 2;
            final rows = <Widget>[];
            for (var i = 0; i < outcomes.length; i += columns) {
              if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
              if (columns == 1) {
                rows.add(buildTile(outcomes[i]));
                continue;
              }
              final hasRight = i + 1 < outcomes.length;
              rows.add(
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: buildTile(outcomes[i])),
                      const SizedBox(width: 10),
                      Expanded(
                        child: hasRight
                            ? buildTile(outcomes[i + 1])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Column(mainAxisSize: MainAxisSize.min, children: rows);
          },
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText!,
                style: textTheme.bodySmall?.copyWith(
                  color: FieldnoteColors.failedText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _OutcomeTile extends StatelessWidget {
  const _OutcomeTile({
    required this.outcome,
    required this.isSelected,
    required this.enabled,
    required this.hasError,
    required this.onTap,
  });

  final Outcome outcome;
  final bool isSelected;
  final bool enabled;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final duration = FieldnoteSpacing.motionDuration(context);
    final palette = outcomePalette(outcome);

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: enabled,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected
              ? FieldnoteColors.primaryContainer
              : FieldnoteColors.surface,
          borderRadius: FieldnoteSpacing.controlBorderRadius,
          border: Border.all(
            color: isSelected
                ? FieldnoteColors.primary
                : hasError
                ? FieldnoteColors.failedAccent
                : FieldnoteColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected ? null : FieldnoteSpacing.softShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: FieldnoteSpacing.controlBorderRadius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: FieldnoteSpacing.buttonHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? FieldnoteColors.surface
                            : palette.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        outcomeIcon(outcome),
                        size: 18,
                        color: isSelected
                            ? FieldnoteColors.primary
                            : palette.foreground,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        outcome.label,
                        style: textTheme.bodyMedium?.copyWith(
                          color: FieldnoteColors.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? FieldnoteColors.primary
                            : Colors.transparent,
                        border: Border.all(
                          color: isSelected
                              ? FieldnoteColors.primary
                              : FieldnoteColors.borderStrong,
                          width: 1.5,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: FieldnoteColors.surface,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
