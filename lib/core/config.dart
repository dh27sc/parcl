import 'secrets.dart' as secrets;

/// App configuration.
class ParclConfig {
  ParclConfig._();

  /// Developer of the app.
  static const String developer = 'dh27sc';

  static const String ship24ApiKey = secrets.ship24ApiKey;

  /// Whether this run uses real storage, background checks and
  /// notifications. Off in the demo mode and in tests; main() turns it on.
  static bool live = false;
}
