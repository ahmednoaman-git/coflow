/// Features available to facility accounts.
///
/// Features are gated by [AccountType] and [SubscriptionStatus].
///
/// **Mutual exclusivity rules:**
/// - A facility has either GO activities ([goActivities], optionally with
///   [proActivities]) or [flows], never both.
/// - A facility has either [schedule] or [calendar], never both.
///   [calendar] is a premium upgrade of [schedule].
///
/// **[purchasing]** encompasses tickets, promotions, and coupons — all three
/// are bundled together across every account type that supports purchasing.
enum FacilityFeature {
  /// GO activities: no level, no instructors (Go and Pro profiles).
  goActivities,

  /// Similar to activities but with richer data (Flow profiles only).
  /// Mutually exclusive with [goActivities].
  flows,

  /// PRO activities — formerly "courses": levelled, instructor-led services
  /// (Pro profiles only). Shown beside [goActivities] behind a GO/PRO switch.
  proActivities,

  /// Basic time-slot management (Flow basic tier).
  /// Mutually exclusive with [calendar].
  schedule,

  /// Premium time-slot management with advanced views (Flow & Pro active tier).
  /// Mutually exclusive with [schedule].
  calendar,

  /// Tickets, promotions, and coupons for purchasable services.
  purchasing,

  /// Online payment processing (active/trial subscription only).
  onlinePayment,
}
