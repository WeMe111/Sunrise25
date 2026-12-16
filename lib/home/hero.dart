import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

class _Scene {
  final String phrase;
  final String image;
  final String alt;
  final Color color;
  final Color ink;
  final Alignment focus;
  const _Scene(this.phrase, this.image, this.alt, this.color, this.ink, [this.focus = Alignment.center]);
}

const _scenes = [
  _Scene('그림을 그리는 곳', 'draw', '흰 천 위에 붓으로 꽃을 그리는 모습', AppColors.purple, Colors.white, Alignment(0.1, 0)),
  _Scene('요리를 하는 곳', 'cook', '쉐프교실에서 만든 음식을 함께 포장하는 모습', Colors.white, AppColors.ink, Alignment(-0.6, 0)),
  _Scene('글을 배우는 곳', 'read', '생활문해 교실에서 책상에 둘러앉은 모습', AppColors.blue, Colors.white, Alignment(-0.5, 0)),
  _Scene('음료를 만드는 곳', 'drink', '앞치마를 입고 만든 음료를 내놓는 모습', AppColors.orange, AppColors.ink),
  _Scene('공예를 즐기는 곳', 'craft', '직접 만든 공예 작품을 들고 웃는 모습', AppColors.purple, Colors.white, Alignment(0.6, 0)),
  _Scene('게임을 겨루는 곳', 'game', '이스포츠 수업에서 웃으며 화면을 보는 모습', AppColors.ink, Colors.white, Alignment(0.2, 0)),
];

/// 초록 땅 위로 해가 떠오르고, 해 안에서 수업 장면이 바뀌는 첫 화면.
class HomeHero extends StatefulWidget {
  final VoidCallback onCall;
  final VoidCallback onTimetable;
  final VoidCallback onIntroVideo;

  const HomeHero({super.key, required this.onCall, required this.onTimetable, required this.onIntroVideo});

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero> with TickerProviderStateMixin {
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800), value: reduceMotion ? 1 : 0);
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 60));
  late final AnimationController _swap =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: 1);
  Timer? _timer;
  ScrollPosition? _position;
  int _index = 0;
  int _previous = 0;
  bool _paused = reduceMotion;
  bool _onScreen = true;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _play();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_onScroll);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_onScroll);
    for (final s in _scenes) {
      precacheImage(AssetImage('assets/images/hero/${s.image}.jpg'), context);
    }
  }

  // 화면 밖으로 나가면 멈춰서 배터리를 아낀다.
  void _onScroll() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final visible = box.localToGlobal(Offset(0, box.size.height)).dy > 0;
    if (visible == _onScreen) return;
    _onScreen = visible;
    visible ? _play() : _stop();
  }

  void _play() {
    if (_paused || !_onScreen) return;
    _loop.repeat();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 3800), (_) => _next());
  }

  void _stop() {
    _timer?.cancel();
    _loop.stop();
  }

  void _next() {
    setState(() {
      _previous = _index;
      _index = (_index + 1) % _scenes.length;
    });
    _swap.forward(from: 0);
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    _paused ? _stop() : _play();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _position?.removeListener(_onScroll);
    _intro.dispose();
    _loop.dispose();
    _swap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final mobile = width < 900;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final contentWidth = math.min(width, 1240.0) - 64;
    final sunWidth = mobile ? math.min(width - 56, 420.0) : math.min(contentWidth * 0.46, 540.0);
    final sunHeight = sunWidth * (mobile ? 1.0 : 1.02);
    final skyHeight = mobile ? sunHeight + 56 : math.max(sunHeight + 76, 560 * scale);
    final sunRight = mobile ? (width - sunWidth) / 2 : (width - contentWidth) / 2;

    final sky = SizedBox(
      height: skyHeight,
      width: width,
      child: Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: RaysPainter(_loop, Offset(width - sunRight - sunWidth / 2, skyHeight - sunHeight / 2 - 20)),
            ),
          ),
        ),
        Positioned(right: sunRight, bottom: 0, width: sunWidth, height: sunHeight, child: _sun(sunWidth, sunHeight)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: mobile ? 64 : 96,
          child: RepaintBoundary(child: CustomPaint(painter: HillsPainter(_loop))),
        ),
        if (!mobile)
          Positioned(
            left: (width - contentWidth) / 2,
            top: 0,
            bottom: 70,
            width: contentWidth - sunWidth - 48,
            child: Center(child: _text(mobile)),
          ),
        Positioned(right: mobile ? 16 : 28, bottom: mobile ? 8 : 16, child: _pauseButton()),
      ]),
    );

    return ColoredBox(
      color: AppColors.yellow,
      child: mobile
          ? Column(children: [
              Padding(padding: const EdgeInsets.fromLTRB(20, 36, 20, 4), child: _text(mobile)),
              sky,
            ])
          : sky,
    );
  }

  Widget _sun(double w, double h) {
    Widget photo(_Scene s) => Image.asset('assets/images/hero/${s.image}.jpg',
        width: w, height: h, fit: BoxFit.cover, alignment: s.focus, semanticLabel: s.alt, gaplessPlayback: true);

    final rise = part(_intro, 0.1, 0.85, Curves.easeOutBack);
    return AnimatedBuilder(
      animation: rise,
      builder: (_, child) => Transform.translate(offset: Offset(0, (1 - rise.value) * h), child: child),
      child: ClipPath(
        clipper: const _SunClipper(),
        child: ColoredBox(
          color: AppColors.orange,
          child: AnimatedBuilder(
            animation: Listenable.merge([_swap, _loop]),
            builder: (_, __) {
              final t = Curves.easeInOutCubic.transform(_swap.value);
              // 사진이 바뀐 뒤에도 아주 천천히 다가가는 느낌을 준다.
              final zoom = 1.04 + 0.03 * math.sin(_loop.value * 2 * math.pi * 6);
              return Transform.scale(
                scale: zoom,
                child: Stack(fit: StackFit.expand, children: [
                  if (t < 1) Transform.translate(offset: Offset(0, -h * 0.25 * t), child: photo(_scenes[_previous])),
                  Transform.translate(offset: Offset(0, h * 1.05 * (1 - t)), child: photo(_scenes[_index])),
                ]),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _text(bool mobile) {
    final width = MediaQuery.of(context).size.width;
    final size = mobile ? (width < 360 ? 30.0 : 34.0) : (width < 1100 ? 42.0 : 52.0);
    final style = TextStyle(fontSize: size, height: 1.3, fontWeight: FontWeight.w700, letterSpacing: -size * 0.02);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          label: '성인 장애인이 배우고 일을 익히는 곳',
          child: ExcludeSemantics(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              RiseIn(
                t: part(_intro, 0, 0.4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('성인 장애인이', style: style.copyWith(color: AppColors.ink)),
                ),
              ),
              const SizedBox(height: 8),
              RiseIn(
                t: part(_intro, 0.15, 0.55),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: _rollingPhrase(style, size),
                ),
              ),
            ]),
          ),
        ),
        SizedBox(height: mobile ? 18 : 24),
        RiseIn(
          t: part(_intro, 0.35, 0.75),
          child: KoText(
            '인천 제물포구에서 평생교육원 ‘꿈 땅’과 직업현장훈련, 체육 교실을 운영합니다. 2010년에 설립한 사단법인입니다.',
            style: TextStyle(fontSize: mobile ? 18 : 20, height: 1.65, color: AppColors.ink),
          ),
        ),
        SizedBox(height: mobile ? 22 : 30),
        RiseIn(
          t: part(_intro, 0.5, 0.9),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Pressable(
              onTap: widget.onCall,
              builder: (_, active) => AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: active ? AppColors.blue : AppColors.ink,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  RingingPhone(ringing: active, color: Colors.white),
                  const SizedBox(width: 12),
                  const Flexible(
                    child: Text('전화 문의 010-9114-5923',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(spacing: 28, children: [
              TextLink('수업 시간표 보기', onTap: widget.onTimetable, color: AppColors.ink),
              TextLink('소개 영상 보기', onTap: widget.onIntroVideo, color: AppColors.ink),
            ]),
          ]),
        ),
      ],
    );
  }

  /// 새 문구가 자기 색 바탕을 끌고 아래에서 올라오며 이전 문구를 밀어낸다.
  Widget _rollingPhrase(TextStyle style, double size) {
    final scene = _scenes[_index];
    final previous = _scenes[_previous];
    Widget phrase(_Scene s) => Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.3, vertical: size * 0.08),
          child: Text(s.phrase, maxLines: 1, softWrap: false, style: style.copyWith(color: s.ink)),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
        alignment: Alignment.centerLeft,
        child: AnimatedBuilder(
          animation: _swap,
          builder: (_, __) {
            final t = Curves.easeInOutCubic.transform(_swap.value);
            return ColoredBox(
              color: t < 1 ? previous.color : scene.color,
              child: Stack(children: [
                Positioned.fill(
                  child: FractionalTranslation(translation: Offset(0, 1 - t), child: ColoredBox(color: scene.color)),
                ),
                FractionalTranslation(translation: Offset(0, 1 - t), child: phrase(scene)),
                if (t < 1)
                  Positioned(left: 0, top: 0, child: FractionalTranslation(translation: Offset(0, -t), child: phrase(previous))),
              ]),
            );
          },
        ),
      ),
    );
  }

  Widget _pauseButton() => Pressable(
        onTap: _togglePause,
        label: _paused ? '움직임 다시 재생' : '움직임 멈추기',
        builder: (_, active) => Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: active ? AppColors.ink : Colors.white, shape: BoxShape.circle),
          child: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              color: active ? Colors.white : AppColors.ink, size: 26),
        ),
      );
}

/// 위쪽이 둥근 해 모양.
class _SunClipper extends CustomClipper<Path> {
  const _SunClipper();

  @override
  Path getClip(Size size) => Path()
    ..addRRect(RRect.fromRectAndCorners(Offset.zero & size,
        topLeft: Radius.circular(size.width / 2), topRight: Radius.circular(size.width / 2)));

  @override
  bool shouldReclip(_SunClipper oldClipper) => false;
}

class RaysPainter extends CustomPainter {
  final Animation<double> loop;
  final Offset center;
  final Color color;
  RaysPainter(this.loop, this.center, {this.color = const Color(0xFFFFD957)}) : super(repaint: loop);

  static const _count = 16;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()..color = color;
    final radius = size.width + size.height;
    const step = 2 * math.pi / _count;
    for (var i = 0; i < _count; i++) {
      final a = i * step + loop.value * step * 4;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + radius * math.cos(a), center.dy + radius * math.sin(a))
          ..lineTo(center.dx + radius * math.cos(a + step / 2), center.dy + radius * math.sin(a + step / 2))
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(RaysPainter old) => old.center != center;
}

class HillsPainter extends CustomPainter {
  final Animation<double> loop;
  final Color back;
  final Color front;
  HillsPainter(this.loop, {this.back = const Color(0xFF5FA336), this.front = AppColors.green}) : super(repaint: loop);

  @override
  void paint(Canvas canvas, Size size) {
    void hill(Color color, double top, double height, double waves, double phase, int speed) {
      final path = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width + 8; x += 8) {
        final y = math.sin(x / size.width * waves * 2 * math.pi + phase + loop.value * 2 * math.pi * speed);
        path.lineTo(x, size.height * (top + height * (y + 1) / 2));
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    final waves = size.width < 700 ? 1.0 : 1.6;
    hill(back, 0.0, 0.5, waves, 0.6, 4);
    hill(front, 0.28, 0.42, waves * 0.8, 3.2, -3);
  }

  @override
  bool shouldRepaint(HillsPainter old) => false;
}

/// 마우스를 올리면 벨이 울리듯 흔들리는 전화 아이콘.
class RingingPhone extends StatelessWidget {
  final bool ringing;
  final Color color;
  final double size;
  const RingingPhone({super.key, required this.ringing, required this.color, this.size = 24});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: ringing && !reduceMotion ? 1 : 0),
        duration: const Duration(milliseconds: 700),
        builder: (_, v, child) =>
            Transform.rotate(angle: math.sin(v * math.pi * 6) * 0.3 * (1 - v), child: child),
        child: Icon(Icons.phone, color: color, size: size),
      );
}

/// 마우스를 올리면 밑줄이 굵어지는 글자 링크.
class TextLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color color;
  final double size;
  const TextLink(this.text, {super.key, required this.onTap, this.color = AppColors.blue, this.size = 18});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        builder: (_, active) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.only(bottom: active ? 1 : 3),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: color, width: active ? 4 : 2))),
            child: Text(text, style: TextStyle(fontSize: size, height: 1.4, fontWeight: FontWeight.w700, color: color)),
          ),
        ),
      );
}
