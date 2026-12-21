import 'dart:async';

import 'package:fieldnote/app.dart';
import 'package:fieldnote/controllers/visits_controller.dart';
import 'package:fieldnote/data/sync_service.dart';
import 'package:fieldnote/data/visit.dart';
import 'package:fieldnote/data/visit_repository.dart';
import 'package:fieldnote/widgets/visit_card.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(Get.reset);

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 680), 1.5),
  ]) {
    testWidgets(
      'Logs and retries a visit at ${size.width}dp and ${scale}x text',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final repository = _MemoryVisitRepository();
        final remote = _ControlledRemote();
        await tester.pumpWidget(
          FieldnoteApp(repository: repository, remoteService: remote),
        );
        try {
          final visitsScroll = find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          );
          final empty = find.text('No visits logged yet');
          expect(find.text('Fieldnote'), findsOneWidget);
          expect(find.text("Today's Visits"), findsOneWidget);
          await tester.scrollUntilVisible(empty, 100, scrollable: visitsScroll);
          expect(empty, findsOneWidget);
          expect(find.byType(VisitCard), findsNothing);
          await tester.tap(find.text('Log a Visit'));
          await tester.pumpAndSettle();

          final save = find.text('Save Visit');
          final name = find.byType(EditableText).first;
          final note = find.byType(EditableText).last;
          final nameError = find.text('Please enter a shop name.');
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(nameError, findsOneWidget);

          await tester.ensureVisible(name);
          await tester.pump();
          await tester.enterText(name, '   ');
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(nameError, findsOneWidget);
          expect(repository.getAll(), isEmpty);
          expect(remote.attempts, isEmpty);

          const shopName = 'Pine Shop';
          const visitNote = 'Met owner.\nCall soon.';
          await tester.ensureVisible(name);
          await tester.pump();
          await tester.enterText(name, ' $shopName ');
          await tester.tap(save);
          await tester.pumpAndSettle();
          expect(find.text('Please select a visit outcome.'), findsOneWidget);
          expect(repository.getAll(), isEmpty);

          final interested = find.text('Interested');
          await Scrollable.ensureVisible(
            tester.element(interested),
            alignment: 0.5,
          );
          await tester.pump();
          await tester.tap(interested);
          await tester.ensureVisible(note);
          await tester.pump();
          await tester.enterText(note, visitNote);
          final returnDuration = ModalRoute.of(tester.element(save))!
              .reverseTransitionDuration;
          await tester.tap(save);
          // Let the form close while the sync indicators are still animating.
          await tester.pump();
          await tester.pump(returnDuration);
          await tester.pump();

          final visit = repository.getAll().single;
          expect(remote.idempotencyKeys, [visit.id]);
          expect(visit.note, visitNote);
          expect(save, findsNothing);
          expect(find.text("Today's Visits"), findsOneWidget);
          expect(empty, findsNothing);
          final card = find.byType(VisitCard);
          final notePreview = find.descendant(
            of: card,
            matching: find.text(visitNote),
          );
          await tester.scrollUntilVisible(
            notePreview,
            100,
            scrollable: visitsScroll,
          );
          await tester.pump();
          expect(card, findsOneWidget);
          expect(find.text(shopName), findsOneWidget);
          expect(
            find.descendant(of: card, matching: find.text('Interested')),
            findsOneWidget,
          );
          expect(notePreview.hitTestable(), findsOneWidget);
          expect(
            find.descendant(of: card, matching: find.text('Syncing')),
            findsOneWidget,
          );

          remote.attempts.single.completeError(
            StateError('Network interrupted'),
          );
          await tester.pumpAndSettle();
          expect(find.text('Failed'), findsOneWidget);

          final retry = find.text('Retry');
          await tester.scrollUntilVisible(retry, 100, scrollable: visitsScroll);
          await tester.pump();
          await tester.tap(retry);
          await tester.pump();
          expect(remote.idempotencyKeys, [visit.id, visit.id]);
          remote.attempts.last.complete('remote-${visit.id}');
          await tester.pumpAndSettle();

          expect(find.text('Failed'), findsNothing);
          expect(
            find.descendant(of: card, matching: find.text('Synced')),
            findsOneWidget,
          );
          expect(retry, findsNothing);
          expect(card, findsOneWidget);
          expect(find.text(shopName), findsOneWidget);
          expect(repository.getAll().single.id, visit.id);
        } finally {
          await Get.delete<VisitsController>();
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );
  }
}

class _MemoryVisitRepository implements VisitRepository {
  final _visits = <String, Visit>{};

  @override
  List<Visit> getAll() => _visits.values.toList();

  @override
  Visit? getById(String id) => _visits[id];

  @override
  Future<void> save(Visit visit) async {
    _visits[visit.id] = visit;
  }
}

class _ControlledRemote implements VisitRemoteService {
  final attempts = <Completer<String>>[];
  final idempotencyKeys = <String>[];

  @override
  Future<String> upload(Visit visit, {required String idempotencyKey}) {
    idempotencyKeys.add(idempotencyKey);
    final result = Completer<String>();
    attempts.add(result);
    return result.future;
  }
}
