import 'package:financial_assistant/core/security/authenticator.dart';

/// Authentification simulée : rejoue une suite d'issues (dernière répétée).
final class FakeAuthenticator implements Authenticator {
  FakeAuthenticator([List<AuthOutcome>? outcomes])
    : outcomes = outcomes ?? [AuthOutcome.success];

  final List<AuthOutcome> outcomes;
  final reasons = <String>[];

  @override
  Future<AuthOutcome> authenticate(String reason) async {
    reasons.add(reason);
    return outcomes.length > 1 ? outcomes.removeAt(0) : outcomes.single;
  }
}

/// Chronomètre piloté par le test.
final class FakeStopwatch implements Stopwatch {
  Duration value = Duration.zero;
  bool running = false;

  @override
  Duration get elapsed => value;

  @override
  void start() => running = true;

  @override
  void stop() => running = false;

  @override
  bool get isRunning => running;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
