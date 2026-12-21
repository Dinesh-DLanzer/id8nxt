import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';

import 'visit.dart';

abstract interface class VisitRepository {
  List<Visit> getAll();
  Visit? getById(String id);
  Future<void> save(Visit visit);
}

class HiveVisitRepository implements VisitRepository {
  HiveVisitRepository(this._box) {
    for (final value in _box.values) {
      final visit = Visit.fromJson(jsonDecode(value) as Map<String, dynamic>);
      _visits[visit.id] = visit;
    }
  }

  final Box<String> _box;

  // Hive makes writes readable before they finish. Expose only committed visits.
  final _visits = <String, Visit>{};

  @override
  List<Visit> getAll() => _visits.values.toList();

  @override
  Visit? getById(String id) => _visits[id];

  @override
  Future<void> save(Visit visit) async {
    await _box.put(visit.id, jsonEncode(visit.toJson()));
    _visits[visit.id] = visit;
  }

  Future<void> recoverInterrupted() async {
    for (final visit in getAll()) {
      if (visit.status == SyncStatus.syncing) {
        await save(visit.withSyncStatus(SyncStatus.pending));
      }
    }
  }
}
