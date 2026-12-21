import 'visit.dart';
import 'visit_repository.dart';

abstract interface class VisitRemoteService {
  Future<String> upload(Visit visit, {required String idempotencyKey});
}

class VisitSyncException implements Exception {
  const VisitSyncException(this.message);

  final String message;

  @override
  String toString() => message;
}

class FakeVisitRemoteService implements VisitRemoteService {
  const FakeVisitRemoteService({
    this.latency = const Duration(milliseconds: 1500),
  });

  final Duration latency;

  @override
  Future<String> upload(Visit visit, {required String idempotencyKey}) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (visit.attemptCount == 1) {
      throw const VisitSyncException(
        'Simulated network interruption. Try again.',
      );
    }
    return 'remote-$idempotencyKey';
  }
}

class SyncService {
  SyncService(this._repository, this._remote);

  final VisitRepository _repository;
  final VisitRemoteService _remote;
  final _inFlight = <String, Future<bool>>{};

  Future<bool> sync(
    String id, {
    int? expectedAttemptCount,
    void Function()? onPersisted,
  }) {
    final active = _inFlight[id];
    if (active != null) return active;

    final visit = _repository.getById(id);
    if (visit == null ||
        visit.status == SyncStatus.synced ||
        (expectedAttemptCount != null &&
            visit.attemptCount != expectedAttemptCount)) {
      return Future<bool>.value(false);
    }

    return _inFlight[id] = _sync(visit, onPersisted).whenComplete(() {
      _inFlight.remove(id);
    });
  }

  Future<bool> _sync(Visit visit, void Function()? onPersisted) async {
    final syncing = visit.withSyncStatus(
      SyncStatus.syncing,
      attemptCount: visit.attemptCount + 1,
      lastAttemptedAt: DateTime.now(),
    );
    await _repository.save(syncing);
    onPersisted?.call();

    Visit result;
    try {
      final remoteId = await _remote.upload(syncing, idempotencyKey: visit.id);
      result = syncing.withSyncStatus(SyncStatus.synced, remoteId: remoteId);
    } on Object catch (error) {
      result = syncing.withSyncStatus(
        SyncStatus.failed,
        lastError: error.toString(),
      );
    }

    try {
      await _repository.save(result);
    } on Object {
      try {
        await _repository.save(result.withSyncStatus(SyncStatus.pending));
      } on Object {
        // Retrying or restarting can recover the persisted syncing record.
      }
      onPersisted?.call();
      rethrow;
    }
    onPersisted?.call();
    return true;
  }
}
