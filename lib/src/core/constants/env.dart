/// Values passed at build time, e.g. `--dart-define-from-file=.env`.
abstract final class Env {
  /// API address: a full URL such as `https://flashycart-api.vercel.app`, or
  /// host[:port] such as `localhost:8000` (http for local addresses, https otherwise).
  static const host = String.fromEnvironment('HOST');

  /// TomTom key for the map picture on the profile.
  static const map = String.fromEnvironment('MAP');

  /// True when talking to the demo server in `backend/`: shows its test login and code.
  static const demo = bool.fromEnvironment('DEMO');
}
