import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String lastTellerKey = 'LAST_TELLER';

class SessionState {
  const SessionState({this.username, this.teller});

  final String? username;
  final String? teller;
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  /// Reads the teller name remembered from the previous session.
  static Future<String> loadLastTeller() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(lastTellerKey) ?? '';
  }

  void login(String username) {
    state = SessionState(username: username);
  }

  Future<void> setTeller(String name) async {
    state = SessionState(username: state.username, teller: name);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(lastTellerKey, name);
  }

  void clearTeller() {
    state = SessionState(username: state.username);
  }

  void logout() {
    state = const SessionState();
  }
}

final NotifierProvider<SessionNotifier, SessionState> sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);
