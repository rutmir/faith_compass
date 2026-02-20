/// Subscription status model for tracking user subscription state.
///
/// This model represents the current subscription state of a user, including
/// whether they have an active subscription, when it expires, and whether
/// the status is from cached data.
library;

/// Enum representing the possible subscription states.
enum SubscriptionState {
  /// User has an active subscription
  active,

  /// User has never subscribed or subscription is inactive
  inactive,

  /// Subscription has expired
  expired,

  /// Subscription purchase is pending (e.g., payment processing)
  pending,

  /// Subscription was cancelled by user
  cancelled,

  /// Status could not be determined (e.g., network error, first launch)
  unknown,
}

/// Class representing the subscription status of a user.
class SubscriptionStatus {
  /// Current subscription state
  final SubscriptionState state;

  /// Subscription expiration date (null if not applicable)
  final DateTime? expiresAt;

  /// Subscription tier (e.g., "premium")
  final String? tier;

  /// Last time status was verified with billing API
  final DateTime lastVerifiedAt;

  /// Whether status is from cache (not verified with billing API)
  final bool isUsingCachedStatus;

  /// Creates a new SubscriptionStatus instance.
  SubscriptionStatus({
    required this.state,
    this.expiresAt,
    this.tier,
    required this.lastVerifiedAt,
    this.isUsingCachedStatus = false,
  });

  /// Returns true if the subscription is active.
  bool get isActive => state == SubscriptionState.active;

  /// Returns true if the subscription is expired.
  bool get isExpired => state == SubscriptionState.expired;

  /// Returns true if the subscription is pending.
  bool get isPending => state == SubscriptionState.pending;

  /// Returns true if the subscription is cancelled.
  bool get isCancelled => state == SubscriptionState.cancelled;

  /// Returns true if the subscription status is unknown.
  bool get isUnknown => state == SubscriptionState.unknown;

  /// Creates a copy of this SubscriptionStatus with optional field updates.
  SubscriptionStatus copyWith({
    SubscriptionState? state,
    DateTime? expiresAt,
    String? tier,
    DateTime? lastVerifiedAt,
    bool? isUsingCachedStatus,
  }) => SubscriptionStatus(
    state: state ?? this.state,
    expiresAt: expiresAt ?? this.expiresAt,
    tier: tier ?? this.tier,
    lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
    isUsingCachedStatus: isUsingCachedStatus ?? this.isUsingCachedStatus,
  );

  /// Creates a SubscriptionStatus from a JSON map.
  factory SubscriptionStatus.fromJson(Map<String, dynamic> json) =>
      SubscriptionStatus(
        state: SubscriptionState.values.firstWhere(
          (e) => e.name == json['state'],
          orElse: () => SubscriptionState.unknown,
        ),
        expiresAt: json['expiresAt'] != null
            ? DateTime.parse(json['expiresAt'] as String)
            : null,
        tier: json['tier'] as String?,
        lastVerifiedAt: DateTime.parse(json['lastVerifiedAt'] as String),
        isUsingCachedStatus: json['isUsingCachedStatus'] as bool? ?? false,
      );

  /// Converts this SubscriptionStatus to a JSON map.
  Map<String, dynamic> toJson() => {
    'state': state.name,
    'expiresAt': expiresAt?.toIso8601String(),
    'tier': tier,
    'lastVerifiedAt': lastVerifiedAt.toIso8601String(),
    'isUsingCachedStatus': isUsingCachedStatus,
  };

  @override
  String toString() =>
      'SubscriptionStatus(state: $state, expiresAt: $expiresAt, tier: $tier, '
      'lastVerifiedAt: $lastVerifiedAt, isUsingCachedStatus: $isUsingCachedStatus)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SubscriptionStatus &&
        other.state == state &&
        other.expiresAt == expiresAt &&
        other.tier == tier &&
        other.lastVerifiedAt == lastVerifiedAt &&
        other.isUsingCachedStatus == isUsingCachedStatus;
  }

  @override
  int get hashCode =>
      state.hashCode ^
      expiresAt.hashCode ^
      tier.hashCode ^
      lastVerifiedAt.hashCode ^
      isUsingCachedStatus.hashCode;
}
