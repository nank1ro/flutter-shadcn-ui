import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

enum ShadState {
  focused,
  hovered,
  pressed,
  disabled,
}

class ShadStatesController extends ValueNotifier<Set<ShadState>> {
  ShadStatesController([Set<ShadState>? value]) : super(<ShadState>{...?value});

  bool _disposed = false;

  /// Adds [state] to [value] if [add] is true, and removes it otherwise,
  /// and notifies listeners if [value] has changed.
  void update(ShadState state, bool add) {
    final valueChanged = add ? value.add(state) : value.remove(state);
    if (valueChanged) {
      notifyListeners();
    }
  }

  /// Like [update], but safe to call during build: [value] changes
  /// immediately, while listeners are notified after the frame, because an
  /// ancestor that listens can't be marked as needing to build during build.
  @internal
  void updateDuringBuild(ShadState state, bool add) {
    final valueChanged = add ? value.add(state) : value.remove(state);
    if (!valueChanged) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
