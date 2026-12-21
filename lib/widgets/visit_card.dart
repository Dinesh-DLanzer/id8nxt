import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/visit.dart';
import '../theme.dart';

/// Elevated modern card displaying one shop visit with color-coded outcome,
/// timestamp, optional note preview, status pill, and Retry action when failed.
class VisitCard extends StatelessWidget {
  const VisitCard({
    super.key,
    required this.visit,
    required this.isSyncingAny,
    required this.onRetry,
  });

  final Visit visit;
  final bool isSyncingAny;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final timeLabel = DateFormat.jm().format(visit.createdAt);
    final trimmedNote = visit.note.trim();
    final trimmedError = visit.lastError?.trim() ?? '';
    final isFailed = visit.status == SyncStatus.failed;
    final badge = _badgeStyle(visit.status);
    final outcomeStyle = outcomePalette(visit.outcome);

    return Semantics(
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: FieldnoteColors.surface,
          borderRadius: FieldnoteSpacing.cardBorderRadius,
          border: Border.all(
            color: isFailed
                ? FieldnoteColors.failedBorder
                : FieldnoteColors.border,
          ),
          boxShadow: FieldnoteSpacing.cardShadow,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale =
                    MediaQuery.textScalerOf(context).scale(14) / 14;
                final shop = Text(
                  visit.shopName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                );
                final time = Text(
                  timeLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: FieldnoteColors.textHint,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                );

                if (constraints.maxWidth < 250 || textScale > 1.5) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [shop, const SizedBox(height: 2), time],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: shop),
                    const SizedBox(width: 12),
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: time,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            _Pill(
              icon: outcomeIcon(visit.outcome),
              label: visit.outcome.label,
              textColor: outcomeStyle.foreground,
              iconColor: outcomeStyle.foreground,
              backgroundColor: outcomeStyle.background,
            ),
            if (trimmedNote.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                trimmedNote,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: FieldnoteColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Pill(
                    icon: badge.icon,
                    label: badge.label,
                    textColor: badge.textColor,
                    iconColor: badge.textColor,
                    backgroundColor: badge.surfaceColor,
                    borderColor: badge.borderColor,
                    showSpinner: badge.showSpinner,
                  ),
                  if (isFailed)
                    OutlinedButton.icon(
                      onPressed: isSyncingAny ? null : onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      label: const Text('Retry'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: FieldnoteColors.failedText,
                        backgroundColor: FieldnoteColors.failedSurface,
                        side: const BorderSide(
                          color: FieldnoteColors.failedBorder,
                          width: 1.25,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (isFailed && trimmedError.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: FieldnoteColors.failedSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  trimmedError,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: FieldnoteColors.failedText,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  _BadgeStyle _badgeStyle(SyncStatus status) {
    return switch (status) {
      SyncStatus.pending => const _BadgeStyle(
        label: 'Pending',
        icon: Icons.schedule_rounded,
        textColor: FieldnoteColors.pendingText,
        surfaceColor: FieldnoteColors.pendingSurface,
        borderColor: FieldnoteColors.pendingBorder,
      ),
      SyncStatus.syncing => const _BadgeStyle(
        label: 'Syncing',
        icon: Icons.sync_rounded,
        showSpinner: true,
        textColor: FieldnoteColors.syncedText,
        surfaceColor: FieldnoteColors.primaryContainer,
        borderColor: FieldnoteColors.syncedBorder,
      ),
      SyncStatus.synced => const _BadgeStyle(
        label: 'Synced',
        icon: Icons.check_circle_rounded,
        textColor: FieldnoteColors.syncedText,
        surfaceColor: FieldnoteColors.syncedSurface,
        borderColor: FieldnoteColors.syncedBorder,
      ),
      SyncStatus.failed => const _BadgeStyle(
        label: 'Failed',
        icon: Icons.error_rounded,
        textColor: FieldnoteColors.failedText,
        surfaceColor: FieldnoteColors.failedSurface,
        borderColor: FieldnoteColors.failedBorder,
      ),
    };
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.textColor,
    required this.iconColor,
    required this.backgroundColor,
    this.borderColor,
    this.showSpinner = false,
  });

  final IconData icon;
  final String label;
  final Color textColor;
  final Color iconColor;
  final Color backgroundColor;
  final Color? borderColor;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: FieldnoteSpacing.pillBorderRadius,
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSpinner)
              SizedBox(
                width: 13,
                height: 13,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: iconColor,
                ),
              )
            else
              Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeStyle {
  const _BadgeStyle({
    required this.label,
    required this.icon,
    required this.textColor,
    required this.surfaceColor,
    required this.borderColor,
    this.showSpinner = false,
  });

  final String label;
  final IconData icon;
  final bool showSpinner;
  final Color textColor;
  final Color surfaceColor;
  final Color borderColor;
}

/// Color pairing for an outcome chip or icon badge.
typedef OutcomePalette = ({Color foreground, Color background});

/// Maps each [Outcome] to calm, accessible tonal colors.
OutcomePalette outcomePalette(Outcome outcome) => switch (outcome) {
  Outcome.interested => (
    foreground: FieldnoteColors.syncedText,
    background: FieldnoteColors.syncedSurface,
  ),
  Outcome.followUpRequired => (
    foreground: FieldnoteColors.pendingText,
    background: FieldnoteColors.pendingSurface,
  ),
  Outcome.notInterested => (
    foreground: FieldnoteColors.slateText,
    background: FieldnoteColors.slateSurface,
  ),
  Outcome.noOneAvailable => (
    foreground: FieldnoteColors.infoText,
    background: FieldnoteColors.infoSurface,
  ),
};

/// Maps each [Outcome] enum value to a crisp Material icon.
IconData outcomeIcon(Outcome outcome) => switch (outcome) {
  Outcome.interested => Icons.thumb_up_rounded,
  Outcome.followUpRequired => Icons.event_repeat_rounded,
  Outcome.notInterested => Icons.do_not_disturb_on_rounded,
  Outcome.noOneAvailable => Icons.storefront_rounded,
};
