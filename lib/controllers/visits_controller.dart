import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../data/sync_service.dart';
import '../data/visit.dart';
import '../data/visit_repository.dart';

class VisitsController extends GetxController with WidgetsBindingObserver {
  VisitsController(this._repository, this._syncService);

  final VisitRepository _repository;
  final SyncService _syncService;
  final _visits = Rx<List<Visit>>([]);
  final _date = DateTime.now().obs;
  final _activeActions = 0.obs;
  final _storageFailures = <String>{}.obs;
  Timer? _midnight;
  Future<void>? _retryingAll;

  List<Visit> get today {
    final day = date;
    return _visits.value.where((visit) {
      final local = visit.createdAt.toLocal();
      return local.year == day.year &&
          local.month == day.month &&
          local.day == day.day;
    }).toList();
  }

  DateTime get date => _date.value;

  int get waitingCount => _visits.value
      .where(
        (visit) =>
            visit.status == SyncStatus.pending ||
            visit.status == SyncStatus.failed,
      )
      .length;

  bool get isSyncing => _activeActions.value > 0;
  String? get syncError => _storageFailures.isEmpty
      ? null
      : 'Could not update sync status on this device.';

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _refreshDate();
    _refreshVisits();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDate();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    super.onClose();
  }

  void _refreshDate() {
    final now = DateTime.now();
    _date.value = DateTime(now.year, now.month, now.day);
    _midnight?.cancel();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(nextMidnight.difference(now), _refreshDate);
  }

  void _refreshVisits() {
    if (isClosed) return;
    final visits = _repository.getAll();
    visits.sort((first, second) => second.createdAt.compareTo(first.createdAt));
    _visits.value = visits;
  }

  Future<void> save({
    required String shopName,
    required Outcome outcome,
    required String note,
  }) async {
    final trimmedName = shopName.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(shopName, 'shopName', 'Enter a shop name.');
    }

    final visit = Visit(
      id: const Uuid().v4(),
      shopName: trimmedName,
      outcome: outcome,
      note: note.trim(),
      createdAt: DateTime.now(),
    );
    await _repository.save(visit);
    if (isClosed) return;
    _refreshDate();
    _refreshVisits();
    unawaited(retry(visit.id));
  }

  Future<void> retry(String id) => _runSync(() => _trySync(id));

  Future<void> retryAll() => _retryingAll ??=
      _runSync(() async {
        final batch = _repository
            .getAll()
            .where((visit) => visit.status != SyncStatus.synced)
            .toList();
        for (final visit in batch) {
          // Another action may already have attempted this visit.
          await _trySync(visit.id, expectedAttemptCount: visit.attemptCount);
        }
      }).whenComplete(() {
        _retryingAll = null;
      });

  Future<void> _runSync(Future<void> Function() action) async {
    _activeActions.value++;
    try {
      await action();
    } finally {
      _activeActions.value--;
    }
  }

  Future<void> _trySync(String id, {int? expectedAttemptCount}) async {
    try {
      final attempted = await _syncService.sync(
        id,
        expectedAttemptCount: expectedAttemptCount,
        onPersisted: _refreshVisits,
      );
      if (attempted) _storageFailures.remove(id);
    } on Object {
      _storageFailures.add(id);
    }
  }
}
