import 'dart:io';

import 'package:fieldnote/data/sync_service.dart';
import 'package:fieldnote/data/visit.dart';
import 'package:fieldnote/data/visit_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  test('disk reopen preserves visits and recovers interrupted sync', () async {
    final directory = await Directory.systemTemp.createTemp('fieldnote_test_');
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });
    Hive.init(directory.path);

    var box = await Hive.openBox<String>('visits');
    var repository = HiveVisitRepository(box);
    final pending = Visit(
      id: 'pending',
      shopName: 'Corner Shop',
      outcome: Outcome.notInterested,
      note: '',
      createdAt: DateTime(2026, 12, 20, 10, 11),
    );
    final interrupted = Visit(
      id: 'interrupted',
      shopName: 'Market Café',
      outcome: Outcome.followUpRequired,
      note: 'Return tomorrow.',
      createdAt: DateTime(2026, 12, 21, 9, 8, 7),
      status: SyncStatus.syncing,
      attemptCount: 1,
      lastAttemptedAt: DateTime(2026, 12, 21, 9, 9),
      lastError: 'Previous interruption',
    );
    await repository.save(pending);
    await repository.save(interrupted);
    final failed = Visit(
      id: 'failed',
      shopName: 'Survey Stop',
      outcome: Outcome.noOneAvailable,
      note: 'Closed.',
      createdAt: DateTime(2026, 12, 19),
      status: SyncStatus.failed,
      attemptCount: 1,
      lastAttemptedAt: DateTime(2026, 12, 19, 10),
      lastError: 'No signal',
    );
    await repository.save(failed);

    await box.close();
    box = await Hive.openBox<String>('visits');
    repository = HiveVisitRepository(box);
    expect(repository.getById(pending.id)!.toJson(), pending.toJson());
    expect(repository.getById(failed.id)!.toJson(), failed.toJson());
    expect(repository.getById(interrupted.id)!.toJson(), interrupted.toJson());

    await repository.recoverInterrupted();
    await repository.recoverInterrupted();
    await box.close();
    box = await Hive.openBox<String>('visits');
    repository = HiveVisitRepository(box);
    expect(repository.getById(pending.id)!.toJson(), pending.toJson());
    expect(repository.getById(failed.id)!.toJson(), failed.toJson());
    expect(repository.getById(interrupted.id)!.toJson(), {
      ...interrupted.toJson(),
      'status': 'pending',
    });

    await SyncService(
      repository,
      const FakeVisitRemoteService(latency: Duration.zero),
    ).sync(interrupted.id);
    await box.close();
    box = await Hive.openBox<String>('visits');
    repository = HiveVisitRepository(box);

    final synced = repository.getById(interrupted.id)!;
    expect(box.length, 3);
    expect(synced.id, interrupted.id);
    expect(synced.status, SyncStatus.synced);
    expect(synced.attemptCount, 2);
    expect(synced.remoteId, 'remote-interrupted');
    expect(synced.shopName, interrupted.shopName);
    expect(synced.note, interrupted.note);
  });
}
