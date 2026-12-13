import 'package:shared_preferences/shared_preferences.dart';

import 'auth_outcome.dart';

/// What the app remembers about who is signed in.
/// Until there is a backend, this is the only record of a verified sign-in.
abstract final class Session {
  static const _key = 'auth_outcome';

  /// The saved outcome, or null for a logged-out user.
  static Future<AuthOutcome?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    for (final outcome in AuthOutcome.values) {
      if (outcome.name == saved) return outcome;
    }
    return null;
  }

  static Future<void> save(AuthOutcome outcome) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, outcome.name);
  }
}
