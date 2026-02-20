/// Health status models for tracking API health and app version information.
///
/// This file contains models for health check responses from the API,
/// including the health state enum and the health status class.
library;

/// Enum representing the possible health states of the API.
enum HealthState {
  /// API is healthy and responding correctly
  healthy,

  /// API is unhealthy or not responding
  unhealthy,

  /// Health status could not be determined
  unknown,
}

/// Model for the last app version information from the API.
class LastAppVersion {
  /// Latest Android version (null if not available)
  final String? android;

  /// Latest iOS version (null if not available)
  final String? ios;

  /// Creates a new LastAppVersion instance.
  LastAppVersion({this.android, this.ios});

  /// Creates a LastAppVersion from a JSON map.
  factory LastAppVersion.fromJson(Map<String, dynamic> json) => LastAppVersion(
    android: json['android'] as String?,
    ios: json['ios'] as String?,
  );

  /// Converts this LastAppVersion to a JSON map.
  Map<String, dynamic> toJson() => {'android': android, 'ios': ios};

  @override
  String toString() => 'LastAppVersion(android: $android, ios: $ios)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is LastAppVersion &&
        other.android == android &&
        other.ios == ios;
  }

  @override
  int get hashCode => android.hashCode ^ ios.hashCode;
}

/// Model for the health check response from the API.
class HealthCheckResponse {
  /// Number of advice requests made by this device
  final int adviceCount;

  /// Latest app version information
  final LastAppVersion lastAppVersion;

  /// Creates a new HealthCheckResponse instance.
  HealthCheckResponse({
    required this.adviceCount,
    required this.lastAppVersion,
  });

  /// Creates a HealthCheckResponse from a JSON map.
  factory HealthCheckResponse.fromJson(Map<String, dynamic> json) =>
      HealthCheckResponse(
        adviceCount: json['adviceCount'] as int,
        lastAppVersion: LastAppVersion.fromJson(
          json['lastAppVersion'] as Map<String, dynamic>,
        ),
      );

  /// Converts this HealthCheckResponse to a JSON map.
  Map<String, dynamic> toJson() => {
    'adviceCount': adviceCount,
    'lastAppVersion': lastAppVersion.toJson(),
  };

  @override
  String toString() =>
      'HealthCheckResponse(adviceCount: $adviceCount, lastAppVersion: $lastAppVersion)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is HealthCheckResponse &&
        other.adviceCount == adviceCount &&
        other.lastAppVersion == lastAppVersion;
  }

  @override
  int get hashCode => adviceCount.hashCode ^ lastAppVersion.hashCode;
}

/// Class representing the current health status of the app and API.
class HealthStatus {
  /// Current health state
  final HealthState state;

  /// Last time health was checked
  final DateTime lastCheckedAt;

  /// Number of advice requests made (null if unknown)
  final int? adviceCount;

  /// Latest app version for the current OS (null if unknown)
  final String? lastAppVersionForCurrentOS;

  /// Whether status is from cache (not verified with API)
  final bool isUsingCachedStatus;

  /// Creates a new HealthStatus instance.
  HealthStatus({
    required this.state,
    required this.lastCheckedAt,
    this.adviceCount,
    this.lastAppVersionForCurrentOS,
    this.isUsingCachedStatus = false,
  });

  /// Returns true if the API is healthy.
  bool get isHealthy => state == HealthState.healthy;

  /// Returns true if the API is unhealthy.
  bool get isUnhealthy => state == HealthState.unhealthy;

  /// Returns true if the health status is unknown.
  bool get isUnknown => state == HealthState.unknown;

  /// Creates a copy of this HealthStatus with optional field updates.
  HealthStatus copyWith({
    HealthState? state,
    DateTime? lastCheckedAt,
    int? adviceCount,
    String? lastAppVersionForCurrentOS,
    bool? isUsingCachedStatus,
  }) => HealthStatus(
    state: state ?? this.state,
    lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
    adviceCount: adviceCount ?? this.adviceCount,
    lastAppVersionForCurrentOS:
        lastAppVersionForCurrentOS ?? this.lastAppVersionForCurrentOS,
    isUsingCachedStatus: isUsingCachedStatus ?? this.isUsingCachedStatus,
  );

  /// Creates a HealthStatus from a JSON map.
  factory HealthStatus.fromJson(Map<String, dynamic> json) => HealthStatus(
    state: HealthState.values.firstWhere(
      (e) => e.name == json['state'],
      orElse: () => HealthState.unknown,
    ),
    lastCheckedAt: DateTime.parse(json['lastCheckedAt'] as String),
    adviceCount: json['adviceCount'] as int?,
    lastAppVersionForCurrentOS: json['lastAppVersionForCurrentOS'] as String?,
    isUsingCachedStatus: json['isUsingCachedStatus'] as bool? ?? false,
  );

  /// Converts this HealthStatus to a JSON map.
  Map<String, dynamic> toJson() => {
    'state': state.name,
    'lastCheckedAt': lastCheckedAt.toIso8601String(),
    'adviceCount': adviceCount,
    'lastAppVersionForCurrentOS': lastAppVersionForCurrentOS,
    'isUsingCachedStatus': isUsingCachedStatus,
  };

  @override
  String toString() =>
      'HealthStatus(state: $state, lastCheckedAt: $lastCheckedAt, '
      'adviceCount: $adviceCount, lastAppVersionForCurrentOS: $lastAppVersionForCurrentOS, '
      'isUsingCachedStatus: $isUsingCachedStatus)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is HealthStatus &&
        other.state == state &&
        other.lastCheckedAt == lastCheckedAt &&
        other.adviceCount == adviceCount &&
        other.lastAppVersionForCurrentOS == lastAppVersionForCurrentOS &&
        other.isUsingCachedStatus == isUsingCachedStatus;
  }

  @override
  int get hashCode =>
      state.hashCode ^
      lastCheckedAt.hashCode ^
      adviceCount.hashCode ^
      lastAppVersionForCurrentOS.hashCode ^
      isUsingCachedStatus.hashCode;
}

/// Extension for semantic version comparison.
extension VersionComparison on String {
  /// Compares this version string with another using semantic versioning.
  ///
  /// Returns:
  /// - negative if this version is older than [other]
  /// - 0 if versions are equal
  /// - positive if this version is newer than [other]
  int compareToVersion(String other) {
    final thisParts = split('.').map(int.parse).toList();
    final otherParts = other.split('.').map(int.parse).toList();

    // Pad with zeros if needed
    while (thisParts.length < 3) thisParts.add(0);
    while (otherParts.length < 3) otherParts.add(0);

    for (int i = 0; i < 3; i++) {
      if (thisParts[i] != otherParts[i]) {
        return thisParts[i].compareTo(otherParts[i]);
      }
    }

    return 0;
  }

  /// Returns true if this version is newer than [other].
  bool isNewerThan(String other) => compareToVersion(other) > 0;

  /// Returns true if this version is older than [other].
  bool isOlderThan(String other) => compareToVersion(other) < 0;
}
