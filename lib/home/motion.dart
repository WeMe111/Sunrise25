import 'dart:html' as html;

import 'package:flutter/material.dart';

/// 기기에서 '동작 줄이기'를 켠 방문자에게는 움직임 없이 완성된 화면을 보여준다.
final bool reduceMotion =
    html.window.matchMedia('(prefers-reduced-motion: reduce)').matches;

/// 화면에 처음 들어올 때 한 번 0에서 1로 진행하는 애니메이션을 자식에게 넘긴다.
class InView extends StatefulWidget {
  final Widget Function(BuildContext context, Animation<double> t) builder;
  final Duration duration;

  const InView({
    super.key,
    required this.builder,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  State<InView> createState() => _InViewState();
}

class _InViewState extends State<InView> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: reduceMotion ? 1 : 0,
  );
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    if (_controller.value < 1) {
      _position?.addListener(_check);
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  void _check() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.of(context).size.height * 0.85) {
      _position?.removeListener(_check);
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// [t]의 일부 구간만 떼어 쓴다. 여러 요소를 차례로 움직일 때 사용한다.
Animation<double> part(Animation<double> t, double begin, double end,
        [Curve curve = Curves.easeOutCubic]) =>
    t.drive(CurveTween(curve: Interval(begin, end.clamp(0.0, 1.0), curve: curve)));

/// 아래에서 올라오며 나타난다.
class RiseIn extends StatelessWidget {
  final Animation<double> t;
  final double distance;
  final Widget child;

  const RiseIn({super.key, required this.t, required this.child, this.distance = 28});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: t,
        child: child,
        builder: (_, child) => Opacity(
          opacity: t.value.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, (1 - t.value) * distance), child: child),
        ),
      );
}

/// 마우스를 올리거나 키보드로 선택한 상태를 자식에게 알려주는 누름 영역.
class Pressable extends StatefulWidget {
  final VoidCallback onTap;
  final String? label;
  final Widget Function(BuildContext context, bool active) builder;

  const Pressable({super.key, required this.onTap, required this.builder, this.label});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.label,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (v) => setState(() => _hovered = v),
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
              widget.onTap();
              return null;
            }),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: Container(
              foregroundDecoration: _focused
                  ? BoxDecoration(border: Border.all(color: const Color(0xFF1B4B9B), width: 3))
                  : null,
              child: widget.builder(context, _hovered || _focused),
            ),
          ),
        ),
      );
}

final _betweenHangul = RegExp(r'(?<=[가-힣0-9()])(?=[가-힣,.!?)’0-9])');

/// 한글이 단어 중간에서 줄바꿈되지 않게 글자 사이를 붙인다(CSS의 word-break: keep-all).
/// 화면낭독기에는 원래 문장을 읽어준다.
class KoText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  const KoText(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) =>
      Text(text.replaceAll(_betweenHangul, '\u2060'), style: style, semanticsLabel: text);
}
