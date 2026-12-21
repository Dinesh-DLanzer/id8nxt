import 'dart:convert';

import 'package:fieldnote/data/visit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('visit round-trips all persisted fields through JSON', () {
    final visit = Visit(
      id: 'visit-1',
      shopName: 'Café Local',
      outcome: Outcome.followUpRequired,
      note: 'Open after 10.\nAsk for Priya.',
      createdAt: DateTime(2026, 12, 21, 10, 5, 6, 7, 8),
      status: SyncStatus.failed,
      attemptCount: 2,
      lastAttemptedAt: DateTime(2026, 12, 21, 11),
      lastError: 'Simulated interruption',
      remoteId: 'remote-visit-1',
    );

    final json = jsonDecode(jsonEncode(visit)) as Map<String, dynamic>;
    final restored = Visit.fromJson(json);

    expect(json['outcome'], 'followUpRequired');
    expect(json['status'], 'failed');
    expect(json['createdAt'], visit.createdAt.toUtc().toIso8601String());
    expect(restored.id, visit.id);
    expect(restored.shopName, visit.shopName);
    expect(restored.outcome, visit.outcome);
    expect(restored.note, visit.note);
    expect(restored.createdAt, visit.createdAt);
    expect(restored.status, visit.status);
    expect(restored.attemptCount, visit.attemptCount);
    expect(restored.lastAttemptedAt, visit.lastAttemptedAt);
    expect(restored.lastError, visit.lastError);
    expect(restored.remoteId, visit.remoteId);
  });

  test('unsynced visit round-trips without optional metadata', () {
    final visit = Visit(
      id: 'pending',
      shopName: 'Corner Shop',
      outcome: Outcome.noOneAvailable,
      note: '',
      createdAt: DateTime(2026, 12, 21),
    );

    final restored = Visit.fromJson(
      jsonDecode(jsonEncode(visit)) as Map<String, dynamic>,
    );

    expect(restored.toJson(), visit.toJson());
    expect(restored.status, SyncStatus.pending);
    expect(restored.attemptCount, 0);
    expect(restored.lastAttemptedAt, isNull);
    expect(restored.lastError, isNull);
    expect(restored.remoteId, isNull);
  });
}
