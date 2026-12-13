// Swipe actions on a list row (testing week T3/T4): a swipe right or left
// past a threshold fires one action at once, or a swipe left opens a few
// buttons behind the row. One row is open at a time; scrolling the list or
// touching another row closes it.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class SwipeAction {
  const SwipeAction({required this.icon, required this.label, required this.onPressed, this.color, this.key});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// Background of the action; null: the theme's secondary container.
  final Color? color;

  /// Finds a revealed button in tests.
  final Key? key;
}

/// A row with swipe actions. [start]: fires on a swipe right; [end] fires on
/// a swipe left, or else [endButtons] (at most 3) are revealed by it. A row
/// with none of them is just [child].
class SwipeTile extends StatefulWidget {
  const SwipeTile({super.key, required this.child, this.start, this.end, this.endButtons = const []})
      : assert(end == null || endButtons.length == 0, 'end fires, endButtons reveal: not both'),
        assert(endButtons.length <= 3);

  final Widget child;
  final SwipeAction? start;
  final SwipeAction? end;
  final List<SwipeAction> endButtons;

  /// How far a swipe has to go to fire, as a share of the row's width.
  static const fireShare = 0.3;

  /// Width of one revealed button.
  static const buttonWidth = 72.0;

  @override
  State<SwipeTile> createState() => _SwipeTileState();
}

/// The row open now (its buttons showing).
final _open = ValueNotifier<_SwipeTileState?>(null);

class _SwipeTileState extends State<SwipeTile> with SingleTickerProviderStateMixin {
  late final AnimationController _dx = AnimationController.unbounded(vsync: this);
  double _width = 1;
  bool _armed = false;
  ScrollPosition? _scroll;

  /// The buttons are showing: a tap on the row closes them.
  bool _opened = false;

  double get _reveal => widget.endButtons.length * SwipeTile.buttonWidth;

  void _setOpened(bool v) {
    if (v != _opened && mounted) setState(() => _opened = v);
  }

  @override
  void initState() {
    super.initState();
    _open.addListener(_otherOpened);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = Scrollable.maybeOf(context)?.position;
    if (s != _scroll) {
      _scroll?.isScrollingNotifier.removeListener(_scrolled);
      _scroll = s?..isScrollingNotifier.addListener(_scrolled);
    }
  }

  @override
  void dispose() {
    _scroll?.isScrollingNotifier.removeListener(_scrolled);
    _open.removeListener(_otherOpened);
    if (_open.value == this) _open.value = null;
    _dx.dispose();
    super.dispose();
  }

  void _otherOpened() {
    if (_open.value != this && _dx.value != 0) {
      _setOpened(false);
      _settle(0);
    }
  }

  void _scrolled() {
    if (_scroll?.isScrollingNotifier.value == true && _dx.value != 0) _close();
  }

  void _close() {
    if (_open.value == this) _open.value = null;
    _setOpened(false);
    _settle(0);
  }

  void _settle(double to) => _dx.animateTo(to, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);

  double get _fireAt => _width * SwipeTile.fireShare;

  /// The drag began on an open row: it can only close it, never fire the
  /// swipe-right action.
  bool _fromOpen = false;

  void _dragStart(DragStartDetails _) {
    _fromOpen = _dx.value < 0 && widget.endButtons.isNotEmpty;
    _armed = false;
    if (_open.value != this) _open.value = null;
    _setOpened(false);
    _dx.stop();
  }

  void _dragUpdate(DragUpdateDetails d) {
    final max = widget.start == null || _fromOpen ? 0.0 : _width * 0.6;
    final min = widget.end != null
        ? -_width * 0.6
        : widget.endButtons.isNotEmpty
            ? -_reveal - 24
            : 0.0;
    final v = (_dx.value + d.delta.dx).clamp(min, max);
    _dx.value = v;
    final fires = (v > 0 && widget.start != null) || (v < 0 && widget.end != null);
    final armed = fires && v.abs() >= _fireAt;
    if (armed != _armed) {
      _armed = armed;
      if (armed) HapticFeedback.selectionClick();
    }
  }

  void _dragEnd(DragEndDetails d) {
    final v = _dx.value;
    final speed = d.velocity.pixelsPerSecond.dx;
    if (v > 0 && widget.start != null && (v >= _fireAt || (speed > 900 && v > 40))) {
      _settle(0);
      widget.start!.onPressed();
    } else if (v < 0 && widget.end != null && (-v >= _fireAt || (speed < -900 && v < -40))) {
      _settle(0);
      widget.end!.onPressed();
    } else if (v < 0 && widget.endButtons.isNotEmpty && (-v >= _reveal / 2 || speed < -500) && speed < 500) {
      _open.value = this;
      _setOpened(true);
      _settle(-_reveal);
    } else {
      _close();
    }
    _armed = false;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    if (w.start == null && w.end == null && w.endButtons.isEmpty) return w.child;
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, box) {
      _width = box.maxWidth.isFinite && box.maxWidth > 0 ? box.maxWidth : 360;
      return Semantics(
        customSemanticsActions: {
          for (final a in [?w.start, ?w.end, ...w.endButtons]) CustomSemanticsAction(label: a.label): a.onPressed,
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: _dragStart,
          onHorizontalDragUpdate: _dragUpdate,
          onHorizontalDragEnd: _dragEnd,
          onHorizontalDragCancel: _close,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _dx,
              builder: (context, child) {
                final v = _dx.value;
                return Stack(children: [
                  if (v > 0 && w.start != null)
                    Positioned.fill(child: _FireBackground(action: w.start!, alignStart: true, armed: v >= _fireAt)),
                  if (v < 0 && w.end != null)
                    Positioned.fill(child: _FireBackground(action: w.end!, alignStart: false, armed: -v >= _fireAt)),
                  if (v < 0 && w.endButtons.isNotEmpty)
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      width: -v,
                      child: Row(children: [
                        for (final a in w.endButtons)
                          Expanded(
                            child: Material(
                              key: a.key,
                              color: a.color ?? scheme.secondaryContainer,
                              child: InkWell(
                                onTap: () {
                                  _close();
                                  a.onPressed();
                                },
                                child: Tooltip(
                                  message: a.label,
                                  child: Center(
                                    child: Icon(a.icon,
                                        semanticLabel: a.label, color: a.color == null ? scheme.onSecondaryContainer : Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ]),
                    ),
                  Transform.translate(offset: Offset(v, 0), child: child),
                ]);
              },
              // The row covers what is behind it; while open, a tap on it closes it.
              child: Material(
                color: scheme.surface,
                child: Stack(children: [
                  AbsorbPointer(absorbing: _opened, child: w.child),
                  if (_opened) Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _close)),
                ]),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _FireBackground extends StatelessWidget {
  const _FireBackground({required this.action, required this.alignStart, required this.armed});
  final SwipeAction action;
  final bool alignStart;
  final bool armed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = action.color ?? scheme.secondaryContainer;
    final fg = action.color == null ? scheme.onSecondaryContainer : Colors.white;
    final content = [
      Icon(action.icon, color: fg),
      const SizedBox(width: 8),
      Flexible(
        child: Text(action.label,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
      ),
    ];
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 120),
      opacity: armed ? 1 : 0.6,
      child: ColoredBox(
        color: bg,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: alignStart ? MainAxisAlignment.start : MainAxisAlignment.end,
            children: alignStart ? content : content.reversed.toList(),
          ),
        ),
      ),
    );
  }
}

/// A horizontal swipe over [child] (testing week T5: the next or previous
/// chat). [onSwipe] gets +1 for a swipe left (the next one) and -1 for a
/// swipe right. Drags that start at a screen edge are left alone (Android's
/// back gesture lives there), so are mostly vertical ones; [enabled] false
/// turns it off. The content follows the finger a little as a hint.
class HorizontalSwipe extends StatefulWidget {
  const HorizontalSwipe({super.key, required this.child, required this.onSwipe, this.enabled = true});

  final Widget child;
  final ValueChanged<int> onSwipe;
  final bool enabled;

  /// How far (logical pixels) a swipe has to go, or a fling with half of it.
  static const distance = 96.0;

  /// The edge band left to the system, at least.
  static const edge = 24.0;

  @override
  State<HorizontalSwipe> createState() => _HorizontalSwipeState();
}

class _HorizontalSwipeState extends State<HorizontalSwipe> with SingleTickerProviderStateMixin {
  late final AnimationController _dx = AnimationController.unbounded(vsync: this);
  Offset? _start;
  Offset _last = Offset.zero;

  @override
  void dispose() {
    _dx.dispose();
    super.dispose();
  }

  void _begin(DragStartDetails d) {
    final insets = MediaQuery.systemGestureInsetsOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final x = d.globalPosition.dx;
    final left = insets.left > HorizontalSwipe.edge ? insets.left : HorizontalSwipe.edge;
    final right = insets.right > HorizontalSwipe.edge ? insets.right : HorizontalSwipe.edge;
    _start = (x < left || x > width - right) ? null : d.globalPosition;
    _last = d.globalPosition;
    _dx.stop();
  }

  void _update(DragUpdateDetails d) {
    if (_start == null) return;
    _last = d.globalPosition;
    // A damped follow: a hint, not a page drag.
    _dx.value = ((_last.dx - _start!.dx) * 0.35).clamp(-60.0, 60.0);
  }

  void _end(DragEndDetails d) {
    final start = _start;
    _start = null;
    _dx.animateTo(0, duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
    if (start == null) return;
    final dx = _last.dx - start.dx;
    final dy = _last.dy - start.dy;
    final speed = d.velocity.pixelsPerSecond.dx;
    if (dx.abs() < 1.5 * dy.abs()) return;
    final far = dx.abs() >= HorizontalSwipe.distance;
    final fling = speed.abs() > 800 && dx.abs() >= HorizontalSwipe.distance / 2 && speed.sign == dx.sign;
    if (far || fling) widget.onSwipe(dx < 0 ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _begin,
      onHorizontalDragUpdate: _update,
      onHorizontalDragEnd: _end,
      onHorizontalDragCancel: () {
        _start = null;
        _dx.animateTo(0, duration: const Duration(milliseconds: 180));
      },
      child: AnimatedBuilder(
        animation: _dx,
        builder: (_, child) => Transform.translate(offset: Offset(_dx.value, 0), child: child),
        child: widget.child,
      ),
    );
  }
}
