/// The kind of listing a facility offers.
///
/// Courses were renamed **PRO activities** and plain activities **GO
/// activities** (backend and design, Nov 2026). A PRO facility offers both
/// kinds; a GO facility only [go]; a Flow facility only [flow].
enum FacilityServiceType {
  go,
  pro,
  flow
  ;

  /// Value sent as `type` to `services/{facilityId}`.
  String get queryParam => name;

  /// Value sent as `type` to `POST calendar`, which still validates the old
  /// names (`go`/`pro` are rejected there as of 2026-11-28).
  String get calendarParam => switch (this) {
    go => 'activity',
    pro => 'course',
    flow => 'flow',
  };

  /// Parses the `type` an API payload reports for a service, accepting both
  /// the current names and the pre-rename ones. Null when missing or unknown.
  static FacilityServiceType? fromApi(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'go' || 'activity' => go,
      'pro' || 'course' => pro,
      'flow' => flow,
      _ => null,
    };
  }
}
