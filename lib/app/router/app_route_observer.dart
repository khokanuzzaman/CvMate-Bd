import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Tells [RouteAware] widgets when their screen becomes visible again (a
/// screen above it was popped), e.g. Home's satisfaction prompt.
final appRouteObserverProvider = Provider<RouteObserver<ModalRoute<void>>>(
  (ref) => RouteObserver<ModalRoute<void>>(),
);
