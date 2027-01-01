import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../router/route_stack_observer.dart';
import 'size_reporter.dart';

/// Déclare [child] comme **barre basse** de sa page (barre d'onglets de la
/// fiche) : sa hauteur est transmise à [RouteStackObserver], pour que les
/// signaux globaux flottants (`CombatCallout`) se posent au-dessus d'elle,
/// comme une `SnackBar`. Sans effet visuel.
class BottomBarInsetReporter extends ConsumerStatefulWidget {
  const BottomBarInsetReporter({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<BottomBarInsetReporter> createState() =>
      _BottomBarInsetReporterState();
}

class _BottomBarInsetReporterState
    extends ConsumerState<BottomBarInsetReporter> {
  RouteStackObserver? _observer;
  Route<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer ??= ref.read(routeStackObserverProvider);
    final route = ModalRoute.of(context);
    if (route != _route) {
      final previous = _route;
      if (previous != null) _observer?.clearBottomBar(previous);
      _route = route;
    }
  }

  @override
  void dispose() {
    final route = _route;
    if (route != null) _observer?.clearBottomBar(route);
    super.dispose();
  }

  void _onSize(Size size) {
    final route = _route;
    if (!mounted || route == null) return;
    _observer?.reportBottomBar(route, size.height);
  }

  @override
  Widget build(BuildContext context) =>
      SizeReporter(onSize: _onSize, child: widget.child);
}
