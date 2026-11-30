import 'package:material_ui/material_ui.dart';

import 'leo_repository.dart';

/// Rende il [LeoRepository] disponibile a tutte le schermate.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.repository, required super.child});

  final LeoRepository repository;

  static LeoRepository of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope mancante sopra a questo widget');
    return scope!.repository;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      repository != oldWidget.repository;
}
