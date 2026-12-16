import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../home/motion.dart';
import '../home/sections.dart';
import '../theme/app_theme.dart';
import 'page_parts.dart';

const _sky = Color(0xFFCFE6FB);

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: Colors.white,
        child: Column(children: [_History(), _Purpose(), _Work(), _Organization()]),
      );
}

// ───────────────────────── 연혁: 경사로 ─────────────────────────

/// 누구나 오를 수 있는 완만한 경사로를 해바퀴가 굴러 올라간다. 해를 누르면 그 시기로 굴러간다.
class _History extends StatefulWidget {
  const _History();

  static const items = [
    ('2010', '법인 설립, 장애인엑스포 직업체험 참여', AppColors.yellow),
    ('2011~2012', '미국 하와이 장애인 엑스포 참가', AppColors.orange),
    ('2013~2015', '장애인 직업재활 훈련 사업 확대', AppColors.purple),
    ('2016~2018', '장애인 인재개발센터 설립 및 운영', AppColors.green),
    ('2019~현재', '평생교육원, 교육바우처, 직업현장훈련 운영', AppColors.blue),
  ];

  static Color inkOn(Color c) => c == AppColors.purple || c == AppColors.blue ? Colors.white : AppColors.ink;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> with SingleTickerProviderStateMixin {
  late final AnimationController _roll =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200), value: reduceMotion ? 1 : 0)..forward();
  double _from = -0.6;
  int _to = _History.items.length - 1;

  double get _at => _from + (_to + 0.5 - _from) * Curves.easeInOutCubic.transform(_roll.value);

  void _go(int i) {
    if (i == _to) return;
    setState(() {
      _from = _at;
      _to = i;
    });
    if (reduceMotion) return;
    _roll.duration = Duration(milliseconds: 700 + 350 * (i + 0.5 - _from).abs().round());
    _roll.forward(from: 0);
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    const items = _History.items;

    return Column(children: [
      ColoredBox(
        color: _sky,
        child: Column(children: [
          Wrapped(
            top: narrow ? 36 : 64,
            child: const Align(
              alignment: Alignment.centerLeft,
              child: PageTitle('협회소개', lead: '2010년부터 인천에서 장애인의 배움과 일자리를 돕고 있는 사단법인입니다.'),
            ),
          ),
          LayoutBuilder(builder: (_, box) {
            final width = box.maxWidth;
            final side = math.max(narrow ? 20.0 : 32.0, (width - 1240) / 2 + 32);
            final step = (width - side * 2) / items.length;
            final radius = narrow ? 25.0 : 58.0;
            final rise = narrow ? 56.0 : 120.0;
            final base = (narrow ? 64.0 : 176.0) * scale;
            final height = radius * 2 + rise + base + 8;
            double top(double x) => height - base - rise * x.clamp(0, items.length) / items.length;

            return SizedBox(
              height: height,
              child: Stack(children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _RampPainter([for (final i in items) i.$3], side: side, step: step, left: height - base, right: height - base - rise),
                  ),
                ),
                AnimatedBuilder(
                  animation: _roll,
                  builder: (_, child) {
                    final at = _at;
                    return Positioned(
                      left: side + at * step - radius,
                      top: top(at) - radius * 2,
                      child: Transform.rotate(angle: at * step / radius, child: child),
                    );
                  },
                  child: CustomPaint(size: Size.square(radius * 2), painter: const _WheelPainter()),
                ),
                for (final (i, (year, text, color)) in items.indexed)
                  Positioned(
                    left: side + i * step,
                    width: step,
                    top: top(i.toDouble()),
                    bottom: 0,
                    child: Semantics(
                      selected: _to == i,
                      child: Pressable(
                        label: '$year $text',
                        onTap: () => _go(i),
                        builder: (_, active) => Padding(
                          padding: narrow ? const EdgeInsets.only(top: 14) : const EdgeInsets.fromLTRB(20, 24, 16, 0),
                          child: narrow
                              ? Text(year.substring(0, 4),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _History.inkOn(color)))
                              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(year,
                                      style: TextStyle(
                                          fontSize: 27,
                                          height: 1.2,
                                          fontWeight: FontWeight.w700,
                                          color: _History.inkOn(color),
                                          decoration: active ? TextDecoration.underline : null,
                                          decorationColor: _History.inkOn(color))),
                                  const SizedBox(height: 6),
                                  KoText(text, style: TextStyle(fontSize: 18, height: 1.5, color: _History.inkOn(color))),
                                ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            );
          }),
        ]),
      ),
      if (narrow)
        Wrapped(
          top: 20,
          child: Column(children: [
            for (final (i, (year, text, color)) in items.indexed)
              Pressable(
                onTap: () => _go(i),
                builder: (_, __) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.only(top: 4),
                      width: _to == i ? 36 : 14,
                      height: 22,
                      color: color,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(year, style: const TextStyle(fontSize: 20, height: 1.4, fontWeight: FontWeight.w700)),
                        KoText(text, style: const TextStyle(fontSize: 18, height: 1.5)),
                      ]),
                    ),
                  ]),
                ),
              ),
          ]),
        ),
    ]);
  }
}

class _RampPainter extends CustomPainter {
  final List<Color> colors;
  final double side, step, left, right;
  const _RampPainter(this.colors, {required this.side, required this.step, required this.left, required this.right});

  @override
  void paint(Canvas canvas, Size size) {
    double y(int i) => left + (right - left) * i / colors.length;
    void block(double x1, double y1, double x2, double y2, Color c) => canvas.drawPath(
        Path()..addPolygon([Offset(x1, y1), Offset(x2, y2), Offset(x2, size.height), Offset(x1, size.height)], true), Paint()..color = c);
    block(0, left, side + 0.5, left, colors.first);
    for (final (i, c) in colors.indexed) {
      block(side + i * step, y(i), side + (i + 1) * step + 0.5, y(i + 1), c);
    }
    block(size.width - side, right, size.width, right, colors.last);
  }

  @override
  bool shouldRepaint(_RampPainter old) => old.step != step || old.left != left || old.right != right;
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = AppColors.ink);
    canvas.drawCircle(c, r * 0.9, Paint()..color = AppColors.yellow);
    final spoke = Paint()
      ..color = AppColors.ink
      ..strokeWidth = r * 0.07
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final d = Offset.fromDirection(i * math.pi / 5);
      canvas.drawLine(c + d * r * 0.48, c + d * r * 0.74, spoke);
    }
    canvas.drawCircle(c, r * 0.3, Paint()..color = AppColors.orange);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => false;
}

// ───────────────────────── 목적 ─────────────────────────

class _Purpose extends StatelessWidget {
  const _Purpose();

  static const _text = '본 협회는 불우하고 소외된 이웃과 장애인들의 복지를 위하여 아가페적인 사랑을 밑거름으로 돌봄, 재활, 교육개선 및 선진 복지를 실천함을 목적으로 한다.';

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final words = _text.split(' ');
    return Wrapped(
      top: narrow ? 56 : 120,
      bottom: narrow ? 48 : 96,
      child: InView(
        duration: const Duration(milliseconds: 2400),
        builder: (_, t) {
          // 낱말이 차례로 또렷해진다.
          final text = Semantics(
            label: _text,
            excludeSemantics: true,
            child: AnimatedBuilder(
              animation: t,
              builder: (_, __) => Wrap(spacing: narrow ? 7 : 11, children: [
                for (final (i, w) in words.indexed)
                  Text(w,
                      style: TextStyle(
                          fontSize: narrow ? 25 : 38,
                          height: 1.55,
                          letterSpacing: -0.8,
                          fontWeight: FontWeight.w700,
                          color: Color.lerp(const Color(0xFFBDBDBD), AppColors.ink, (t.value * (words.length + 4) - i).clamp(0, 1)))),
              ]),
            ),
          );
          final photo = RiseIn(
            t: part(t, 0, 0.4),
            distance: 56,
            child: ClipPath(
              clipper: const _SlopeClipper(),
              child: AspectRatio(
                aspectRatio: 1.25,
                child: Image.asset('assets/images/EXPO.jpg',
                    fit: BoxFit.cover, semanticLabel: '잔디 운동장에서 참가자와 봉사자가 함께 찍은 단체 사진'),
              ),
            ),
          );
          return narrow
              ? Column(children: [text, const SizedBox(height: 28), photo])
              : Row(children: [Expanded(flex: 7, child: text), const SizedBox(width: 64), Expanded(flex: 5, child: photo)]);
        },
      ),
    );
  }
}

/// 위아래가 경사로처럼 기운 사진 틀.
class _SlopeClipper extends CustomClipper<Path> {
  const _SlopeClipper();

  @override
  Path getClip(Size s) => Path()
    ..addPolygon([Offset(0, s.height * 0.12), Offset(s.width, 0), Offset(s.width, s.height * 0.88), Offset(0, s.height)], true);

  @override
  bool shouldReclip(_SlopeClipper old) => false;
}

// ───────────────────────── 하는 일 ─────────────────────────

class _Work extends StatelessWidget {
  const _Work();

  static const _items = [
    ('성인장애인\n평생교육원 ‘꿈\u00A0땅’', '학업의 기회를 놓친 성인 장애인을 위한 맞춤교육입니다. 특화교육활동으로 여가와 취미를 즐기고 직업재활 능력을 키웁니다.', '3월~12월',
        '인천 제물포구 월미문화로 95, 3층', AppColors.yellow, 'read'),
    ('교육바우처', '장애인 직업훈련과 평생교육을 위한 바우처 사업입니다. 학습자가 자율적으로 학습합니다.', '3월~12월', '인천 제물포구 월미문화로 95, 3층',
        AppColors.green, null),
    ('직업현장훈련', '장애영역에 맞는 직종을 개발하고 직업재활을 훈련합니다. 바리스타, 체험강사, 문화해설사, 마사지 서비스 과정이 있습니다.',
        '월요일~금요일, 오전 9시~오후 3시', null, AppColors.orange, 'drink'),
    ('캠프', '창의적인 체육 프로그램으로 건강한 삶을 누립니다. 농구교실, 무예댄스, 스트레칭 교실이 있습니다.', '매주 화요일, 목요일', null, AppColors.purple, null),
  ];

  @override
  Widget build(BuildContext context) => Column(children: [
        const Wrapped(child: Align(alignment: Alignment.centerLeft, child: SectionHeading('하는 일'))),
        for (var i = 0; i < _items.length; i++) _band(context, i),
      ]);

  Widget _band(BuildContext context, int i) {
    final narrow = isNarrow(context);
    final (name, text, time, place, color, photo) = _items[i];
    final ink = _History.inkOn(color);
    final slope = MediaQuery.of(context).size.width / 18;

    Widget fact(IconData icon, String value) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 24, color: ink)),
            const SizedBox(width: 10),
            Expanded(child: KoText(value, style: TextStyle(fontSize: 18, height: 1.5, fontWeight: FontWeight.w700, color: ink))),
          ]),
        );
    final title = Text(name,
        style: TextStyle(
            fontSize: narrow ? 30 : (MediaQuery.of(context).size.width < 1150 ? 38 : photo == null ? 64 : 44), height: 1.25, letterSpacing: -1.2, fontWeight: FontWeight.w700, color: ink));
    final body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      KoText(text, style: TextStyle(fontSize: narrow ? 18 : 20, height: 1.7, color: ink)),
      const SizedBox(height: 10),
      fact(Icons.schedule_rounded, time),
      if (place != null) fact(Icons.place_outlined, place),
    ]);
    final picture = photo == null
        ? null
        : ClipPath(
            clipper: const _SlopeClipper(),
            child: AspectRatio(aspectRatio: 1.35, child: Image.asset('assets/images/hero/$photo.jpg', fit: BoxFit.cover, excludeFromSemantics: true)),
          );

    return CustomPaint(
      painter: _BandPainter(color, i == 0 ? Colors.white : _items[i - 1].$5, slope),
      child: Wrapped(
        top: slope + (narrow ? 28 : 36),
        bottom: narrow ? 44 : 64,
        child: InView(
          duration: const Duration(milliseconds: 1000),
          builder: (_, t) {
            final a = RiseIn(t: part(t, 0, 0.7), distance: 40, child: title);
            final b = RiseIn(t: part(t, 0.2, 0.9), distance: 40, child: body);
            final c = picture == null ? null : RiseIn(t: part(t, 0.3, 1, Curves.easeOutBack), distance: 64, child: picture);
            return narrow
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    a,
                    if (c != null) ...[const SizedBox(height: 16), c],
                    const SizedBox(height: 14),
                    b,
                  ])
                : Row(children: [
                    Expanded(flex: 5, child: a),
                    const SizedBox(width: 40),
                    Expanded(flex: 5, child: b),
                    if (c != null) ...[const SizedBox(width: 48), Expanded(flex: 4, child: c)],
                  ]);
          },
        ),
      ),
    );
  }
}

/// 위쪽 가장자리가 오른쪽으로 올라가는 색 띠.
class _BandPainter extends CustomPainter {
  final Color color, above;
  final double slope;
  const _BandPainter(this.color, this.above, this.slope);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, slope + 1), Paint()..color = above);
    canvas.drawPath(
      Path()..addPolygon([Offset(0, slope), Offset(size.width, 0), Offset(size.width, size.height + 0.5), Offset(0, size.height + 0.5)], true),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.slope != slope;
}

// ───────────────────────── 조직: 건물 ─────────────────────────

/// 대표이사와 이사회가 지붕, 세 부문이 각 동, 팀이 창문인 건물. 창문에 차례로 불이 켜진다.
class _Organization extends StatelessWidget {
  const _Organization();

  static const _wings = [
    ('법인 사무국', ['기획행정팀', '지원홍보팀', '교육사업팀', '직업재활지원팀'], AppColors.yellow),
    ('평생교육원', ['꿈땅 장애인평생교육시설', '평생교육바우처 수행기관', '서비스직업 트레이닝센터'], AppColors.green),
    ('장애인거주시설', ['장애인공동생활가정', '장애인 자립홈', '장애인행복가정'], AppColors.orange),
  ];

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);

    Widget floor(String text, Color color, Color ink) => Container(
          color: color,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
          alignment: Alignment.center,
          child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: narrow ? 20 : 23, fontWeight: FontWeight.w700, color: ink)),
        );

    Widget wing(int w, Animation<double> t) {
      final (name, teams, color) = _wings[w];
      return ColoredBox(
        color: color,
        child: Padding(
          padding: EdgeInsets.all(narrow ? 18 : 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(name, style: const TextStyle(fontSize: 25, height: 1.3, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            for (final (i, team) in teams.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnimatedBuilder(
                  animation: t,
                  builder: (_, child) {
                    final on = Interval((w * 0.12 + i * 0.14).clamp(0, 0.75), (w * 0.12 + i * 0.14).clamp(0, 0.75) + 0.2).transform(t.value);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                      decoration: BoxDecoration(
                        color: Color.lerp(color, Colors.white, on),
                        border: Border.all(color: AppColors.ink, width: 3),
                      ),
                      child: child,
                    );
                  },
                  child: KoText(team, style: const TextStyle(fontSize: 18, height: 1.4)),
                ),
              ),
          ]),
        ),
      );
    }

    return ColoredBox(
      color: _sky,
      child: Wrapped(
        top: narrow ? 56 : 100,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading('조직'),
          SizedBox(height: narrow ? 24 : 36),
          InView(
            duration: const Duration(milliseconds: 2200),
            builder: (_, t) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: narrow ? 56 : 340),
                child: floor('법인대표이사', AppColors.ink, Colors.white),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: narrow ? 24 : 160),
                child: Row(children: [
                  Expanded(child: floor('법인이사회', AppColors.blue, Colors.white)),
                  Expanded(child: floor('감사', AppColors.purple, Colors.white)),
                ]),
              ),
              if (narrow)
                for (var i = 0; i < _wings.length; i++) wing(i, t)
              else
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (var i = 0; i < _wings.length; i++) Expanded(child: wing(i, t)),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
