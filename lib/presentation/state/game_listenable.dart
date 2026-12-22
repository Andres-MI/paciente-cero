import 'package:material_ui/material_ui.dart';

import '../../domain/observable.dart';

/// Expone un [Observable] del dominio como [Listenable] de Flutter.
class ObservableListenable implements Listenable {
  ObservableListenable._(this._source);

  final Observable _source;
  static final Expando<ObservableListenable> _cache = Expando();

  factory ObservableListenable.of(Observable o) => _cache[o] ??= ObservableListenable._(o);

  @override
  void addListener(VoidCallback listener) => _source.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _source.removeListener(listener);
}

extension ObservableX on Observable {
  Listenable get listenable => ObservableListenable.of(this);
}
