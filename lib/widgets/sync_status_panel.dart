import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Compact elevated sync status banner explaining device-first storage honestly.
/// Never claims network connectivity status or treats queued items as active.
class SyncStatusPanel extends StatelessWidget {
  const SyncStatusPanel({
    super.key,
    required this.waitingCount,
    required this.todayFailedCount,
    required this.isSyncing,
    required this.syncError,
    required this.onRetryAll,
  });

  final int waitingCount;
  final int todayFailedCount;
  final bool isSyncing;
  final String? syncError;
  final VoidCallback onRetryAll;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = _resolveState();

    final leadingBadge = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: FieldnoteColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: state.borderColor),
      ),
      alignment: Alignment.center,
      child: state.showSpinner
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: state.accentColor,
              ),
            )
          : Icon(state.icon, size: 17, color: state.textColor),
    );

    final info = Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          leadingBadge,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.title,
                  style: textTheme.titleSmall?.copyWith(
                    color: state.textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  state.description,
                  style: textTheme.bodySmall?.copyWith(
                    color: FieldnoteColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return AnimatedContainer(
      duration: FieldnoteSpacing.motionDuration(context, 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: state.surfaceColor,
        borderRadius: FieldnoteSpacing.cardBorderRadius,
        border: Border.all(color: state.borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (state.actionLabel == null) return info;

          final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
          final stackAction = constraints.maxWidth < 340 || textScale > 1.3;
          final button = OutlinedButton(
            onPressed: isSyncing ? null : onRetryAll,
            style: OutlinedButton.styleFrom(
              backgroundColor: FieldnoteColors.surface,
              foregroundColor: state.textColor,
              side: BorderSide(color: state.borderColor, width: 1.25),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            child: Text(state.actionLabel!, maxLines: 1),
          );

          if (stackAction) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                info,
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 46),
                  child: button,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: info),
              const SizedBox(width: 10),
              button,
            ],
          );
        },
      ),
    );
  }

  _SyncState _resolveState() {
    const deviceFirst = 'Visits are saved on this device first.';
    final trimmedError = syncError?.trim() ?? '';

    if (trimmedError.isNotEmpty) {
      return _SyncState(
        title: 'Local storage issue',
        description: '$trimmedError $deviceFirst',
        icon: Icons.error_outline_rounded,
        accentColor: FieldnoteColors.failedAccent,
        textColor: FieldnoteColors.failedText,
        surfaceColor: FieldnoteColors.failedSurface,
        borderColor: FieldnoteColors.failedBorder,
        // Always offer Retry all for storage recovery even when waitingCount == 0.
        actionLabel: 'Retry all',
      );
    }

    if (isSyncing) {
      return const _SyncState(
        title: 'Syncing visits',
        description: deviceFirst,
        icon: Icons.sync_rounded,
        showSpinner: true,
        accentColor: FieldnoteColors.primary,
        textColor: FieldnoteColors.syncedText,
        surfaceColor: FieldnoteColors.primaryContainer,
        borderColor: FieldnoteColors.syncedBorder,
      );
    }

    if (todayFailedCount > 0) {
      final totalNote = waitingCount > todayFailedCount
          ? ' $waitingCount waiting in total.'
          : '';
      return _SyncState(
        title: todayFailedCount == 1
            ? '1 visit failed to sync'
            : '$todayFailedCount visits failed to sync',
        description: '$deviceFirst$totalNote',
        icon: Icons.priority_high_rounded,
        accentColor: FieldnoteColors.failedAccent,
        textColor: FieldnoteColors.failedText,
        surfaceColor: FieldnoteColors.failedSurface,
        borderColor: FieldnoteColors.failedBorder,
        actionLabel: 'Retry all',
      );
    }

    if (waitingCount > 0) {
      return _SyncState(
        title: waitingCount == 1
            ? '1 visit waiting to sync'
            : '$waitingCount visits waiting to sync',
        description: deviceFirst,
        icon: Icons.schedule_rounded,
        accentColor: FieldnoteColors.pendingAccent,
        textColor: FieldnoteColors.pendingText,
        surfaceColor: FieldnoteColors.pendingSurface,
        borderColor: FieldnoteColors.pendingBorder,
        actionLabel: 'Sync now',
      );
    }

    return const _SyncState(
      title: 'All caught up',
      description: deviceFirst,
      icon: Icons.check_rounded,
      accentColor: FieldnoteColors.primary,
      textColor: FieldnoteColors.syncedText,
      surfaceColor: FieldnoteColors.syncedSurface,
      borderColor: FieldnoteColors.syncedBorder,
    );
  }
}

class _SyncState {
  const _SyncState({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.textColor,
    required this.surfaceColor,
    required this.borderColor,
    this.showSpinner = false,
    this.actionLabel,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool showSpinner;
  final Color accentColor;
  final Color textColor;
  final Color surfaceColor;
  final Color borderColor;
  final String? actionLabel;
}
