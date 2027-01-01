import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Rapporte la taille de [child] après chaque mise en page qui la change
/// (après l'image, jamais pendant la mise en page), et à chaque nouveau
/// [onSize].
class SizeReporter extends SingleChildRenderObjectWidget {
  const SizeReporter({required this.onSize, required super.child, super.key});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onSize);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderSizeReporter).onSize = onSize;
  }
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this._onSize);

  ValueChanged<Size> _onSize;
  set onSize(ValueChanged<Size> value) {
    if (value == _onSize) return;
    _onSize = value;
    _reported = null;
    markNeedsLayout();
  }

  Size? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final current = size;
    if (current == _reported) return;
    _reported = current;
    SchedulerBinding.instance.addPostFrameCallback((_) => _onSize(current));
  }
}
