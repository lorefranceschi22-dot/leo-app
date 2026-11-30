import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'leo_repository.dart';

/// Rende [AppState] (e il suo [LeoRepository]) disponibile alle schermate.
/// I widget che leggono lo stato si ricostruiscono quando cambia.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState stateOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope mancante sopra a questo widget');
    return scope!.notifier!;
  }

  /// Accesso ai dati senza ricostruire il widget a ogni cambio di stato.
  static LeoRepository of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope mancante sopra a questo widget');
    return scope!.notifier!.repository;
  }
}
