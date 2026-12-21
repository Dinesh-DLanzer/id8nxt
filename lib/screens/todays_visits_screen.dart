import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/visits_controller.dart';
import '../data/visit.dart';
import '../theme.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/daily_totals_strip.dart';
import '../widgets/fieldnote_marks.dart';
import '../widgets/sync_status_panel.dart';
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';

/// Primary screen displaying the hero summary card, local-first sync strip,
/// elevated visit cards (or clean empty state), and floating pill action.
class TodaysVisitsScreen extends StatelessWidget {
  const TodaysVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VisitsController>();
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final gutter = FieldnoteSpacing.gutter(viewportWidth);

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final visits = controller.today;
          final date = controller.date;
          final waitingCount = controller.waitingCount;
          final isSyncing = controller.isSyncing;
          final syncError = controller.syncError;

          final total = visits.length;
          final synced = visits
              .where((v) => v.status == SyncStatus.synced)
              .length;
          final outstanding = total - synced;
          final todayFailed = visits
              .where((v) => v.status == SyncStatus.failed)
              .length;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: FieldnoteSpacing.maxContentWidth,
              ),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(gutter, 18, gutter, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Header(date: date),
                          const SizedBox(height: 22),
                          DailyTotalsStrip(
                            total: total,
                            synced: synced,
                            outstanding: outstanding,
                          ),
                          const SizedBox(height: 12),
                          SyncStatusPanel(
                            waitingCount: waitingCount,
                            todayFailedCount: todayFailed,
                            isSyncing: isSyncing,
                            syncError: syncError,
                            onRetryAll: () {
                              controller.retryAll();
                            },
                          ),
                          if (visits.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            Text(
                              'Recent activity',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.4,
                                  ),
                            ),
                            const SizedBox(height: 10),
                          ] else
                            const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  if (visits.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 108),
                        child: const _EmptyVisitsState(),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 112),
                      sliver: SliverList.separated(
                        itemCount: visits.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final visit = visits[index];
                          return VisitCard(
                            key: ValueKey<String>(visit.id),
                            visit: visit,
                            isSyncingAny: isSyncing,
                            onRetry: () {
                              controller.retry(visit.id);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: FieldnoteBottomActionBar(
        label: 'Log a Visit',
        icon: Icons.add_rounded,
        onPressed: () => Get.to(() => const LogVisitScreen()),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final formattedDate = DateFormat('EEE, MMM d').format(date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FieldnoteLogoMark(size: 30),
                  const SizedBox(width: 10),
                  Text(
                    'Fieldnote',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: FieldnoteColors.surface,
                  borderRadius: FieldnoteSpacing.pillBorderRadius,
                  border: Border.all(color: FieldnoteColors.border),
                  boxShadow: FieldnoteSpacing.softShadow,
                ),
                child: Text(
                  formattedDate,
                  style: textTheme.labelSmall?.copyWith(
                    color: FieldnoteColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text("Today's Visits", style: textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text('Your visits, even offline.', style: textTheme.bodyMedium),
      ],
    );
  }
}

class _EmptyVisitsState extends StatelessWidget {
  const _EmptyVisitsState();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 256),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FieldnoteEmptyIllustration(),
            const SizedBox(height: 18),
            Text(
              'No visits logged yet',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Start your day by recording your first shop visit.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
