import 'dart:async';

import 'package:fieldnote/controllers/visits_controller.dart';
import 'package:fieldnote/data/sync_service.dart';
import 'package:fieldnote/data/visit.dart';
import 'package:fieldnote/data/visit_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => Get.delete<VisitsController>(force: true));

  test('first attempt fails and retry syncs the same stored visit', () async {
    final repository = _MemoryRepository();
    final sync = SyncService(
      repository,
      const FakeVisitRemoteService(latency: Duration.zero),
    );
    final visit = _visit('visit-1', DateTime.now());
    await repository.save(visit);

    await sync.sync(visit.id);

    final failed = repository.getById(visit.id)!;
    expect(failed.status, SyncStatus.failed);
    expect(failed.attemptCount, 1);
    expect(failed.lastAttemptedAt, isNotNull);
    expect(failed.lastError, 'Simulated network interruption. Try again.');
    expect(failed.remoteId, isNull);

    await sync.sync(visit.id);

    final synced = repository.getAll().single;
    expect(synced.id, visit.id);
    expect(synced.shopName, visit.shopName);
    expect(synced.outcome, visit.outcome);
    expect(synced.note, visit.note);
    expect(synced.createdAt, visit.createdAt);
    expect(synced.status, SyncStatus.synced);
    expect(synced.attemptCount, 2);
    expect(synced.lastError, isNull);
    expect(synced.remoteId, 'remote-${visit.id}');
    expect(repository.writes.map((visit) => visit.status), [
      SyncStatus.pending,
      SyncStatus.syncing,
      SyncStatus.failed,
      SyncStatus.syncing,
      SyncStatus.synced,
    ]);
  });

  test('save waits for local storage and returns during remote sync', () async {
    final allowWrite = Completer<void>();
    final remote = _GatedRemote();
    final repository = _MemoryRepository(
      beforeWrite: (visit) async {
        if (visit.status == SyncStatus.pending) await allowWrite.future;
      },
    );
    final controller = Get.put(
      VisitsController(repository, SyncService(repository, remote)),
    );
    final saved = controller.save(
      shopName: '  Corner Shop ',
      outcome: Outcome.interested,
      note: '  Asked for samples.  ',
    );

    expect(controller.today, isEmpty);
    expect(remote.keys, isEmpty);
    allowWrite.complete();
    await saved;
    await remote.started.future;

    final stored = controller.today.single;
    expect(stored.id, isNotEmpty);
    expect(stored.shopName, 'Corner Shop');
    expect(stored.note, 'Asked for samples.');
    expect(stored.status, SyncStatus.syncing);
    expect(controller.isSyncing, isTrue);
    expect(remote.keys, [stored.id]);

    final retry = controller.retry(stored.id);
    remote.release.complete();
    await retry;
    expect(controller.today.single.status, SyncStatus.synced);
    expect(controller.isSyncing, isFalse);
    expect(remote.keys, [stored.id]);
  });

  test('failed local insert propagates without enqueueing a visit', () async {
    final repository = _MemoryRepository(
      beforeWrite: (_) => throw StateError('Disk write failed'),
    );
    final remote = _GatedRemote('unused');
    final controller = Get.put(
      VisitsController(repository, SyncService(repository, remote)),
    );

    await expectLater(
      controller.save(
        shopName: 'Corner Shop',
        outcome: Outcome.interested,
        note: '',
      ),
      throwsStateError,
    );

    expect(repository.getAll(), isEmpty);
    expect(controller.today, isEmpty);
    expect(controller.waitingCount, 0);
    expect(controller.syncError, isNull);
    expect(remote.keys, isEmpty);
  });

  test('failed syncing write leaves the saved visit pending', () async {
    final repository = _MemoryRepository(
      beforeWrite: (visit) async {
        if (visit.status == SyncStatus.syncing) {
          throw StateError('Disk write failed');
        }
      },
    );
    await repository.save(_visit('pending', DateTime.now()));
    final remote = _GatedRemote('unused');
    final controller = Get.put(
      VisitsController(repository, SyncService(repository, remote)),
    );

    await controller.retry('pending');

    expect(remote.keys, isEmpty);
    expect(controller.today.single.status, SyncStatus.pending);
    expect(controller.today.single.attemptCount, 0);
    expect(controller.waitingCount, 1);
    expect(controller.isSyncing, isFalse);
    expect(controller.syncError, isNotNull);
  });

  test(
    'retry all includes earlier days and coalesces overlapping retries',
    () async {
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final repository = _MemoryRepository();
      await repository.save(_visit('today', now));
      await repository.save(_visit('prior', yesterday));
      final remote = _GatedRemote('today');
      final controller = Get.put(
        VisitsController(repository, SyncService(repository, remote)),
      );

      expect(controller.today.single.id, 'today');
      expect(controller.waitingCount, 2);
      final bulk = controller.retryAll();
      await remote.started.future;
      final duplicate = controller.retryAll();
      final sameVisit = controller.retry('today');
      await controller.retry('prior');

      expect(identical(bulk, duplicate), isTrue);
      expect(remote.keys, ['today', 'prior']);
      expect(controller.isSyncing, isTrue);
      expect(controller.waitingCount, 1);

      remote.release.complete();
      await Future.wait([bulk, duplicate, sameVisit]);

      expect(remote.keys, ['today', 'prior']);
      expect(repository.getAll().map((visit) => visit.attemptCount), [1, 1]);
      expect(controller.today.single.status, SyncStatus.synced);
      expect(repository.getById('prior')!.status, SyncStatus.failed);
      expect(controller.waitingCount, 1);
      expect(controller.isSyncing, isFalse);
      expect(controller.syncError, isNull);

      await controller.retryAll();
      expect(remote.keys, ['today', 'prior', 'prior']);
      expect(repository.getById('prior')!.status, SyncStatus.synced);
      expect(controller.waitingCount, 0);
    },
  );

  test(
    'retry recovers an interrupted terminal write with the same key',
    () async {
      var rejectResult = true;
      final repository = _MemoryRepository(
        beforeWrite: (visit) async {
          if (rejectResult &&
              visit.id == 'interrupted' &&
              visit.status != SyncStatus.syncing) {
            throw StateError('Disk write failed');
          }
        },
      );
      await repository.save(
        _visit(
          'interrupted',
          DateTime.now(),
        ).withSyncStatus(SyncStatus.syncing, attemptCount: 1),
      );
      final now = DateTime.now();
      await repository.save(
        _visit('unrelated', DateTime(now.year, now.month, now.day - 1)),
      );
      final remote = _GatedRemote('unused');
      final controller = Get.put(
        VisitsController(repository, SyncService(repository, remote)),
      );

      await controller.retry('interrupted');

      expect(controller.today.single.status, SyncStatus.syncing);
      expect(controller.syncError, isNotNull);
      expect(controller.isSyncing, isFalse);

      await controller.retry('unrelated');
      expect(controller.syncError, isNotNull);

      rejectResult = false;
      await controller.retryAll();

      expect(remote.keys, ['interrupted', 'unrelated', 'interrupted']);
      expect(controller.today.single.status, SyncStatus.synced);
      expect(controller.today.single.remoteId, 'remote-interrupted');
      expect(controller.syncError, isNull);
    },
  );
}

Visit _visit(String id, DateTime createdAt) => Visit(
  id: id,
  shopName: 'Corner Shop',
  outcome: Outcome.interested,
  note: 'Asked for samples.',
  createdAt: createdAt,
);

class _MemoryRepository implements VisitRepository {
  _MemoryRepository({this.beforeWrite});

  final Future<void> Function(Visit visit)? beforeWrite;
  final _visits = <String, Visit>{};
  final writes = <Visit>[];

  @override
  List<Visit> getAll() => _visits.values.toList();

  @override
  Visit? getById(String id) => _visits[id];

  @override
  Future<void> save(Visit visit) async {
    final beforeWrite = this.beforeWrite;
    if (beforeWrite != null) await beforeWrite(visit);
    _visits[visit.id] = visit;
    writes.add(visit);
  }
}

class _GatedRemote implements VisitRemoteService {
  _GatedRemote([this.gatedId]);

  final String? gatedId;
  final started = Completer<void>();
  final release = Completer<void>();
  final keys = <String>[];

  @override
  Future<String> upload(Visit visit, {required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    if (!started.isCompleted) started.complete();
    if (gatedId == null || visit.id == gatedId) await release.future;
    if (visit.id == 'prior' && visit.attemptCount == 1) {
      throw const VisitSyncException('No signal');
    }
    return 'remote-$idempotencyKey';
  }
}
