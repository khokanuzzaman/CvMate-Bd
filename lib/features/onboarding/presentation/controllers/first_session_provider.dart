import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True in the app session in which the user finished onboarding, so Home
/// says "Welcome" rather than "Welcome back". In memory on purpose: the next
/// launch is no longer the first session.
final firstSessionProvider = NotifierProvider<FirstSession, bool>(
  FirstSession.new,
);

class FirstSession extends Notifier<bool> {
  @override
  bool build() => false;

  void markFirst() => state = true;
}
