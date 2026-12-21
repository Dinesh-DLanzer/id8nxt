enum Outcome {
  interested('Interested'),
  followUpRequired('Follow-up Required'),
  notInterested('Not Interested'),
  noOneAvailable('No One Available');

  const Outcome(this.label);

  final String label;
}

enum SyncStatus { pending, syncing, synced, failed }

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    this.status = SyncStatus.pending,
    this.attemptCount = 0,
    this.lastAttemptedAt,
    this.lastError,
    this.remoteId,
  });

  factory Visit.fromJson(Map<String, dynamic> json) {
    final lastAttemptedAt = json['lastAttemptedAt'] as String?;
    return Visit(
      id: json['id'] as String,
      shopName: json['shopName'] as String,
      outcome: Outcome.values.byName(json['outcome'] as String),
      note: json['note'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      status: SyncStatus.values.byName(json['status'] as String),
      attemptCount: json['attemptCount'] as int,
      lastAttemptedAt: lastAttemptedAt == null
          ? null
          : DateTime.parse(lastAttemptedAt).toLocal(),
      lastError: json['lastError'] as String?,
      remoteId: json['remoteId'] as String?,
    );
  }

  final String id;
  final String shopName;
  final Outcome outcome;
  final String note;
  final DateTime createdAt;
  final SyncStatus status;
  final int attemptCount;
  final DateTime? lastAttemptedAt;
  final String? lastError;
  final String? remoteId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'shopName': shopName,
    'outcome': outcome.name,
    'note': note,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'status': status.name,
    'attemptCount': attemptCount,
    'lastAttemptedAt': lastAttemptedAt?.toUtc().toIso8601String(),
    'lastError': lastError,
    'remoteId': remoteId,
  };

  Visit withSyncStatus(
    SyncStatus status, {
    int? attemptCount,
    DateTime? lastAttemptedAt,
    String? lastError,
    String? remoteId,
  }) => Visit(
    id: id,
    shopName: shopName,
    outcome: outcome,
    note: note,
    createdAt: createdAt,
    status: status,
    attemptCount: attemptCount ?? this.attemptCount,
    lastAttemptedAt: lastAttemptedAt ?? this.lastAttemptedAt,
    lastError: status == SyncStatus.synced ? null : lastError ?? this.lastError,
    remoteId: remoteId ?? this.remoteId,
  );
}
