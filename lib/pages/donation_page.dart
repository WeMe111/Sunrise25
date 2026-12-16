import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../home/hero.dart';
import '../home/motion.dart';
import '../home/sections.dart';
import '../models/notice_model.dart';
import '../theme/app_theme.dart';
import 'page_parts.dart';

class DonationPage extends StatelessWidget {
  final List<Notice> notices;
  final VoidCallback onCall;
  final void Function(Notice) onOpen;
  const DonationPage({super.key, required this.notices, required this.onCall, required this.onOpen});

  @override
  Widget build(BuildContext context) => Column(children: [
        _Call(onCall: onCall),
        _Uses(notices: notices, onOpen: onOpen),
      ]);
}

// ───────────────────────── 전화 ─────────────────────────

class _Call extends StatelessWidget {
  final VoidCallback onCall;
  const _Call({required this.onCall});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    const title = PageTitle('후원하기', lead: '후원은 전화로 받습니다. 궁금한 점을 물어보시면 자세히 안내해 드립니다.');

    return ColoredBox(
      color: AppColors.yellow,
      child: Wrapped(
        top: narrow ? 36 : 64,
        bottom: narrow ? 44 : 72,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          narrow
              ? const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  title,
                  SizedBox(height: 24),
                  Center(child: _PhotoDisc(size: 220)),
                ])
              : const Row(children: [Expanded(child: title), SizedBox(width: 48), _PhotoDisc(size: 300)]),
          SizedBox(height: narrow ? 28 : 36),
          Pressable(
            label: '전화 걸기 010-9114-5923',
            onTap: onCall,
            builder: (_, active) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              color: active ? AppColors.blue : AppColors.ink,
              padding: EdgeInsets.symmetric(horizontal: narrow ? 18 : 40, vertical: narrow ? 18 : 26),
              child: FittedBox(
                child: Row(children: [
                  RingingPhone(ringing: active, color: AppColors.yellow, size: 84),
                  const SizedBox(width: 28),
                  _Digits('010-9114-5923', jump: active),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// 마우스를 올리면 숫자가 왼쪽부터 차례로 튀어 오른다.
class _Digits extends StatelessWidget {
  final String text;
  final bool jump;
  const _Digits(this.text, {required this.jump});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: jump && !reduceMotion ? 1 : 0),
        duration: Duration(milliseconds: jump ? 1100 : 1),
        builder: (_, v, __) => Row(children: [
          for (var i = 0; i < text.length; i++)
            Transform.translate(
              offset: Offset(0, -18 * math.sin((v * 2.2 - i / text.length * 1.2).clamp(0, 1) * math.pi)),
              child: Text(text[i],
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 112, height: 1.1, letterSpacing: -3, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
        ]),
      );
}

/// 수업 사진이 들어 있는 원판. 누르면 뒤집히며 다른 수업이 나온다.
class _PhotoDisc extends StatefulWidget {
  final double size;
  const _PhotoDisc({required this.size});

  @override
  State<_PhotoDisc> createState() => _PhotoDiscState();
}

class _PhotoDiscState extends State<_PhotoDisc> with SingleTickerProviderStateMixin {
  static const _photos = [
    ('cook', '쉐프교실', Alignment(-0.6, 0)),
    ('draw', '천아트', Alignment(0.1, 0)),
    ('drink', '바리스타', Alignment.center),
    ('read', '읽기 수업', Alignment.center),
  ];

  late final AnimationController _t =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: reduceMotion ? 1 : 0)..forward();
  int _at = 0;

  void _flip() {
    setState(() => _at = (_at + 1) % _photos.length);
    if (!reduceMotion) _t.forward(from: 0);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Pressable(
        label: '${_photos[_at].$2} 사진, 누르면 다른 수업 사진',
        onTap: _flip,
        builder: (_, active) => AnimatedBuilder(
          animation: _t,
          builder: (_, __) {
            final v = Curves.easeInOutCubic.transform(_t.value);
            // 반 바퀴까지는 앞의 사진, 그 뒤로는 새 사진을 보여준다.
            final (name, _, focus) = _photos[v < 0.5 ? (_at + _photos.length - 1) % _photos.length : _at];
            final turn = v < 0.5 ? v * math.pi : (v - 1) * math.pi;
            return Transform.translate(
              offset: Offset(0, -math.sin(v * math.pi) * 36),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(turn),
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  padding: EdgeInsets.all(widget.size * 0.05),
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ink, width: active ? 7 : 5),
                  ),
                  child: ClipOval(child: Image.asset('assets/images/hero/$name.jpg', fit: BoxFit.cover, alignment: focus)),
                ),
              ),
            );
          },
        ),
      );
}

// ───────────────────────── 쓰는 곳 ─────────────────────────

/// 선물 상자에서 후원금을 쓰는 세 곳(간식, 물품, 캠프)이 튀어나온다.
/// 쓰는 곳은 공지사항의 '기부금 모금액 및 활용실적 명세'를 따랐다. 금액은 화면에 쓰지 않는다.
class _Uses extends StatefulWidget {
  final List<Notice> notices;
  final void Function(Notice) onOpen;
  const _Uses({required this.notices, required this.onOpen});

  @override
  State<_Uses> createState() => _UsesState();
}

class _UsesState extends State<_Uses> with SingleTickerProviderStateMixin {
  static const _names = ['간식', '물품', '캠프'];
  static const _colors = [AppColors.yellow, AppColors.orange, AppColors.green];

  late final AnimationController _hop = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  int _picked = -1;

  void _pick(int i) {
    setState(() => _picked = i);
    if (!reduceMotion) _hop.forward(from: 0);
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final documents = widget.notices.where((n) => n.title.contains('기부금')).toList()
      ..sort((a, b) => NoticesSection.yearOf(b).compareTo(NoticesSection.yearOf(a)));

    final box = InView(
      duration: const Duration(milliseconds: 1900),
      builder: (_, t) => AspectRatio(
        aspectRatio: 600 / 500,
        child: CustomPaint(painter: _BoxPainter(t, _hop, _picked)),
      ),
    );
    final words = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading('후원금은 이렇게 쓰입니다', color: Colors.white),
      SizedBox(height: narrow ? 10 : 18),
      Wrap(spacing: narrow ? 24 : 36, children: [
        for (final (i, name) in _names.indexed)
          Pressable(
            onTap: () => _pick(i),
            builder: (_, active) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: IntrinsicWidth(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(name,
                      style: TextStyle(
                          fontSize: narrow ? 42 : MediaQuery.of(context).size.width < 1150 ? 52 : 68, height: 1.25, letterSpacing: -1.5, fontWeight: FontWeight.w700, color: _colors[i])),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: 6,
                    color: active || _picked == i ? Colors.white : AppColors.blue,
                  ),
                ]),
              ),
            ),
          ),
      ]),
      SizedBox(height: narrow ? 10 : 18),
      KoText('보내주신 후원금으로 꿈땅 이용자에게 필요한 것을 마련합니다.',
          style: TextStyle(fontSize: narrow ? 18 : 21, height: 1.65, color: Colors.white)),
      if (documents.isNotEmpty) ...[
        SizedBox(height: narrow ? 24 : 36),
        const KoText('사용 내역은 해마다 공시합니다.', style: TextStyle(fontSize: 18, height: 1.6, color: Colors.white)),
        Wrap(spacing: 28, children: [
          for (final n in documents)
            TextLink('${NoticesSection.yearOf(n)}년 공시 문서', color: Colors.white, onTap: () => widget.onOpen(n)),
        ]),
      ],
    ]);

    return ColoredBox(
      color: AppColors.blue,
      child: Wrapped(
        top: narrow ? 48 : 72,
        bottom: narrow ? 52 : 80,
        child: narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [words, const SizedBox(height: 28), box])
            : Row(children: [Expanded(flex: 6, child: words), const SizedBox(width: 48), Expanded(flex: 6, child: box)]),
      ),
    );
  }
}

/// 가로 600, 세로 500 크기의 그림판에 그린 뒤 화면에 맞춰 늘인다.
class _BoxPainter extends CustomPainter {
  final Animation<double> t;
  final Animation<double> hop;

  /// 고른 쓰임새의 물건이 한 번 뛰어오른다. 없으면 -1.
  final int picked;
  _BoxPainter(this.t, this.hop, this.picked) : super(repaint: Listenable.merge([t, hop]));

  // (쓰임새, 놓이는 자리, 기울기, 그리는 법)
  static final _things = <(int, Offset, double, void Function(Canvas))>[
    (2, const Offset(462, 196), 0.06, _tent),
    (0, const Offset(206, 92), -0.12, _milk),
    (1, const Offset(322, 84), 0.1, _pencil),
    (0, const Offset(92, 214), -0.1, _apple),
    (1, const Offset(404, 72), 0.42, _brush),
    (0, const Offset(196, 236), 0.08, _bread),
    (1, const Offset(318, 232), -0.06, _notebook),
    (2, const Offset(528, 330), 0.2, _ball),
  ];

  static Paint _p(Color c) => Paint()..color = c;
  static RRect _r(double x, double y, double w, double h, [double r = 6]) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
  static Path _poly(List<Offset> points) => Path()..addPolygon(points, true);

  static void _milk(Canvas c) {
    c.drawRRect(_r(-32, -30, 64, 88, 4), _p(Colors.white));
    c.drawPath(_poly(const [Offset(-32, -30), Offset(-18, -56), Offset(18, -56), Offset(32, -30)]), _p(const Color(0xFFD6E4F5)));
    c.drawRRect(_r(-20, -68, 40, 14, 3), _p(AppColors.green));
    c.drawRect(const Rect.fromLTWH(-32, -2, 64, 34), _p(AppColors.green));
  }

  static void _apple(Canvas c) {
    c.drawCircle(const Offset(-15, 2), 33, _p(AppColors.orange));
    c.drawCircle(const Offset(15, 2), 33, _p(AppColors.orange));
    c.drawOval(const Rect.fromLTWH(-36, 0, 72, 42), _p(AppColors.orange));
    c.drawRRect(_r(-3, -50, 7, 26, 3), _p(AppColors.ink));
    c.drawOval(const Rect.fromLTWH(4, -54, 34, 18), _p(AppColors.green));
    c.drawOval(const Rect.fromLTWH(-34, -16, 12, 22), _p(Colors.white));
  }

  static void _bread(Canvas c) {
    c.drawRRect(_r(-46, -14, 92, 48, 10), _p(const Color(0xFFE0A13A)));
    for (final x in [-28.0, 0.0, 28.0]) {
      c.drawCircle(Offset(x, -14), 22, _p(const Color(0xFFE0A13A)));
    }
    c.drawRRect(_r(-38, -8, 76, 34, 8), _p(const Color(0xFFFFE3A3)));
  }

  static void _pencil(Canvas c) {
    c.drawRRect(_r(-13, -62, 26, 18, 6), _p(AppColors.orange));
    c.drawRect(const Rect.fromLTWH(-13, -48, 26, 84), _p(AppColors.yellow));
    c.drawRect(const Rect.fromLTWH(-4, -48, 8, 84), _p(const Color(0xFFE5AE00)));
    c.drawPath(_poly(const [Offset(-13, 36), Offset(13, 36), Offset(0, 66)]), _p(const Color(0xFFFFE3C2)));
    c.drawPath(_poly(const [Offset(-5, 54.5), Offset(5, 54.5), Offset(0, 66)]), _p(AppColors.ink));
  }

  static void _brush(Canvas c) {
    c.drawPath(_poly(const [Offset(-7, -10), Offset(7, -10), Offset(4, 72), Offset(-4, 72)]), _p(Colors.white));
    c.drawRect(const Rect.fromLTWH(-10, -28, 20, 22), _p(const Color(0xFFB9C4D6)));
    c.drawPath(
        Path()
          ..moveTo(-10, -28)
          ..quadraticBezierTo(-20, -52, 2, -76)
          ..quadraticBezierTo(20, -52, 10, -28)
          ..close(),
        _p(AppColors.green));
  }

  static void _notebook(Canvas c) {
    c.drawRRect(_r(-42, -50, 84, 104, 6), _p(AppColors.orange));
    c.drawRect(const Rect.fromLTWH(-42, -44, 14, 92), _p(const Color(0xFFC75F0F)));
    c.drawRRect(_r(-14, -30, 42, 24, 3), _p(Colors.white));
  }

  static void _tent(Canvas c) {
    c.drawPath(_poly(const [Offset(0, -70), Offset(88, 56), Offset(-88, 56)]), _p(AppColors.green));
    c.drawPath(_poly(const [Offset(0, -70), Offset(34, 56), Offset(-34, 56)]), _p(const Color(0xFF3F7F22)));
    c.drawPath(_poly(const [Offset(0, -20), Offset(0, 56), Offset(-34, 56)]), _p(AppColors.yellow));
    c.drawRect(const Rect.fromLTWH(-2, -92, 4, 26), _p(Colors.white));
    c.drawPath(_poly(const [Offset(2, -92), Offset(28, -83), Offset(2, -74)]), _p(AppColors.orange));
  }

  static void _ball(Canvas c) {
    c.drawCircle(Offset.zero, 34, _p(AppColors.orange));
    final line = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 34)));
    c.drawLine(const Offset(-34, 0), const Offset(34, 0), line);
    c.drawLine(const Offset(0, -34), const Offset(0, 34), line);
    c.drawCircle(const Offset(-44, 0), 30, line);
    c.drawCircle(const Offset(44, 0), 30, line);
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 600);
    // 상자 뚜껑과 안쪽
    final open = Curves.easeOutBack.transform((t.value * 4).clamp(0, 1));
    const lid = Color(0xFFE5AE00);
    canvas.drawPath(_poly([const Offset(170, 350), const Offset(300, 350), Offset(300 - 178 * open, 350 - 34 * open), Offset(170 - 62 * open, 350 - 6 * open)]), _p(lid));
    canvas.drawPath(_poly([const Offset(430, 350), const Offset(300, 350), Offset(300 + 178 * open, 350 - 34 * open), Offset(430 + 62 * open, 350 - 6 * open)]), _p(lid));
    canvas.drawRect(const Rect.fromLTWH(170, 336, 260, 30), _p(const Color(0xFF8A5F00)));

    const from = Offset(300, 420);
    for (final (i, (use, to, tilt, draw)) in _things.indexed) {
      final v = Interval(0.14 + i * 0.06, 0.14 + i * 0.06 + 0.42, curve: Curves.easeOutBack).transform(t.value);
      if (v <= 0) continue;
      final jump = use == picked ? math.sin(hop.value * math.pi * 2).abs() * (1 - hop.value) * 70 : 0.0;
      final at = Offset.lerp(from, to, v)!;
      canvas.save();
      canvas.translate(at.dx, at.dy - jump);
      canvas.rotate(tilt + (1 - v) * 2);
      canvas.scale(v.clamp(0.1, 1.2));
      draw(canvas);
      canvas.restore();
    }

    // 상자 앞면과 리본
    canvas.drawRect(const Rect.fromLTWH(170, 350, 260, 140), _p(AppColors.yellow));
    canvas.drawRect(const Rect.fromLTWH(280, 350, 40, 140), _p(AppColors.orange));
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.picked != picked || old.t != t;
}
