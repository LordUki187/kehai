/// The three things a ping can be (server: `pings.kind`, a select field —
/// see server/migrations/13_pings.go).
enum PingKind {
  thinking('thinking', 'thinking of you'),
  kiss('kiss', 'a kiss'),
  hug('hug', 'a hug');

  const PingKind(this.id, this.label);

  /// Wire value. Never localize this — it's the server's enum.
  final String id;

  /// Short human name, sentence case, for buttons and notification bodies.
  final String label;

  static PingKind byId(String id) =>
      PingKind.values.firstWhere((k) => k.id == id, orElse: () => thinking);
}

/// One ping, as stored. Immutable server-side (no update rule) and purged
/// after a week, so this model is read-once-and-react rather than something
/// the app keeps a long list of.
class Ping {
  const Ping({
    required this.id,
    required this.coupleId,
    required this.fromId,
    required this.kind,
    required this.created,
  });

  final String id;
  final String coupleId;
  final String fromId;
  final PingKind kind;
  final DateTime created;
}
