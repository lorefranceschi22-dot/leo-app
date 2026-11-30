import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/database.dart';
import '../data/leo_repository.dart';

/// Stato condiviso dell'app: elenco dei bambini e bambino selezionato.
///
/// La scelta del bambino viene ricordata tramite [onSelectedChanged]
/// (nell'app: preferenze del browser/telefono).
class AppState extends ChangeNotifier {
  AppState(this.repository, {String? initialSelectedId, this.onSelectedChanged})
    : _selectedId = initialSelectedId {
    _sub = repository.watchChildren().listen(_onChildren);
  }

  final LeoRepository repository;
  final void Function(String id)? onSelectedChanged;
  late final StreamSubscription<List<Child>> _sub;

  List<Child> _children = const [];
  bool _loaded = false;
  String? _selectedId;

  /// Vero dopo la prima lettura dal database.
  bool get loaded => _loaded;
  List<Child> get children => _children;
  bool get hasChildren => _children.isNotEmpty;

  /// Il bambino selezionato, o il primo se la scelta non è più valida.
  Child? get selected {
    for (final c in _children) {
      if (c.id == _selectedId) return c;
    }
    return _children.isEmpty ? null : _children.first;
  }

  void select(String id) {
    if (id == _selectedId) return;
    _selectedId = id;
    onSelectedChanged?.call(id);
    notifyListeners();
  }

  /// Segnale per il router: cambia solo quando si passa da "nessun bambino"
  /// ad "almeno uno" (o viceversa), o al primo caricamento. Notificare il
  /// router a ogni modifica ricreerebbe le schermate aperte, come il modulo.
  final routeStatus = ValueNotifier<({bool loaded, bool hasChildren})>((
    loaded: false,
    hasChildren: false,
  ));

  void _onChildren(List<Child> list) {
    _children = list;
    _loaded = true;
    routeStatus.value = (loaded: true, hasChildren: list.isNotEmpty);
    notifyListeners();
  }

  @override
  void dispose() {
    _sub.cancel();
    routeStatus.dispose();
    super.dispose();
  }
}
