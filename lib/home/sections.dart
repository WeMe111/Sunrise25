import 'dart:convert';
import 'dart:html' as html;
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/notice_model.dart';
import '../theme/app_theme.dart';
import 'hero.dart';
import 'motion.dart';

bool isNarrow(BuildContext context) => MediaQuery.of(context).size.width < 900;

/// 본문 폭을 맞추는 틀.
class Wrapped extends StatelessWidget {
  final Widget child;
  final double top;
  final double bottom;
  const Wrapped({super.key, required this.child, this.top = 0, this.bottom = 0});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1240),
          padding: EdgeInsets.fromLTRB(isNarrow(context) ? 20 : 32, top, isNarrow(context) ? 20 : 32, bottom),
          width: double.infinity,
          child: child,
        ),
      );
}

class SectionHeading extends StatelessWidget {
  final String text;
  final Color color;
  const SectionHeading(this.text, {super.key, this.color = AppColors.ink});

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: KoText(text,
            style: TextStyle(
                fontSize: isNarrow(context) ? 28 : 36,
                height: 1.3,
                letterSpacing: -0.7,
                fontWeight: FontWeight.w700,
                color: color)),
      );
}

const _soft = AppColors.textSecondary;

// ───────────────────────── 꿈땅tv 영상 ─────────────────────────

/// 자동으로 갱신되는 목록을 읽는다. 주소 뒤에 시각을 붙여 브라우저에 저장된 옛 목록을 피한다.
Future<List<dynamic>> _loadList(String path) async {
  final text = await html.HttpRequest.getString('$path?t=${DateTime.now().millisecondsSinceEpoch}');
  return jsonDecode(text) as List;
}

class ClassVideo {
  final String id;
  final String title;

  /// 자동으로 더해진 새 영상은 길이를 모른다.
  final int? seconds;
  const ClassVideo(this.id, this.title, this.seconds);

  String get length {
    final s = seconds;
    if (s == null) return '';
    return s < 60 ? '$s초' : '${s ~/ 60}분${s % 60 == 0 ? '' : ' ${s % 60}초'}';
  }

  /// .github/workflows/sync-youtube.yml이 갱신하는 목록을 읽는다.
  static Future<List<ClassVideo>> load() async {
    try {
      return [
        for (final v in await _loadList('videos.json'))
          ClassVideo(v['id'] as String, v['title'] as String, v['seconds'] as int?),
      ];
    } catch (e) {
      debugPrint('영상 목록 로드 오류: $e');
      return [];
    }
  }
}

class VideosSection extends StatelessWidget {
  final List<ClassVideo> videos;
  final void Function(String id, String title) onPlay;
  final void Function(String url) onOpen;
  const VideosSection({super.key, required this.videos, required this.onPlay, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final rest = videos.skip(1).take(4).toList();
    final lead = VideoTile(video: videos.first, lead: true, onPlay: onPlay);

    return Wrapped(
      bottom: narrow ? 64 : 104,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 32,
            runSpacing: 4,
            children: [
              const SectionHeading('요즘 꿈땅 소식'),
              Wrap(spacing: 28, children: [
                TextLink('유튜브에서 영상 더 보기', onTap: () => onOpen('https://www.youtube.com/@%EA%BF%88%EB%95%85tv')),
                TextLink('인스타그램에서 사진 보기', onTap: () => onOpen('https://www.instagram.com/ggumdang/')),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 24),
        InView(
          duration: const Duration(milliseconds: 1300),
          builder: (_, t) {
            final list = Column(children: [
              for (final (i, v) in rest.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 20),
                  child: RiseIn(
                    t: part(t, 0.2 + i * 0.12, 0.6 + i * 0.12, Curves.easeOutBack),
                    distance: 48,
                    child: VideoTile(video: v, lead: false, onPlay: onPlay),
                  ),
                ),
            ]);
            final first = RiseIn(t: part(t, 0, 0.5, Curves.easeOutBack), distance: 48, child: lead);
            return narrow
                ? Column(children: [first, const SizedBox(height: 28), list])
                : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 7, child: first),
                    const SizedBox(width: 40),
                    Expanded(flex: 5, child: list),
                  ]);
          },
        ),
      ]),
    );
  }
}

class VideoTile extends StatelessWidget {
  final ClassVideo video;
  final bool lead;
  final void Function(String id, String title) onPlay;
  const VideoTile({super.key, required this.video, required this.onPlay, this.lead = false});

  @override
  Widget build(BuildContext context) => Pressable(
        label: [video.title, if (video.seconds != null) video.length, '영상 재생'].join(', '),
        onTap: () => onPlay(video.id, video.title),
        builder: (_, active) {
          final picture = _thumbnail(active, lead && !isNarrow(context) ? 76 : lead ? 56 : 44);
          final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            KoText(video.title,
                style: TextStyle(
                    fontSize: lead ? (isNarrow(context) ? 20 : 24) : 18,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                    color: active ? AppColors.blue : AppColors.ink)),
            if (video.seconds != null) ...[
              const SizedBox(height: 4),
              Text(video.length, style: const TextStyle(fontSize: 16, color: _soft)),
            ],
          ]);
          return lead
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [picture, const SizedBox(height: 16), text])
              : Row(children: [
                  SizedBox(width: isNarrow(context) ? 132 : 184, child: picture),
                  const SizedBox(width: 18),
                  Expanded(child: text),
                ]);
        },
      );

  Widget _thumbnail(bool active, double badge) {
    final url = 'https://i.ytimg.com/vi/${video.id}';
    Widget image(String name, Widget Function() orElse) =>
        Image.network('$url/$name.jpg', fit: BoxFit.cover, errorBuilder: (_, __, ___) => orElse());
    Widget small() => image('mqdefault', () => const SizedBox());

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: AppColors.border,
          child: Stack(fit: StackFit.expand, children: [
            AnimatedScale(
              scale: active ? 1.07 : 1,
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              child: lead ? image('maxresdefault', small) : small(),
            ),
            Center(
              child: AnimatedScale(
                scale: active ? 1.15 : 1,
                duration: const Duration(milliseconds: 500),
                curve: Curves.elasticOut,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: badge,
                  height: badge,
                  decoration: BoxDecoration(color: active ? AppColors.yellow : Colors.white, shape: BoxShape.circle),
                  child: Icon(Icons.play_arrow_rounded, size: badge * 0.62, color: AppColors.ink),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ───────────────────────── 해피트레인 ─────────────────────────

class TrainSection extends StatefulWidget {
  final VoidCallback onRead;
  final VoidCallback onWatch;
  const TrainSection({super.key, required this.onRead, required this.onWatch});

  @override
  State<TrainSection> createState() => _TrainSectionState();
}

class _TrainSectionState extends State<TrainSection> with SingleTickerProviderStateMixin {
  // 0: 왼쪽 바깥, 1: 역에 정차, 2: 오른쪽 바깥
  late final AnimationController _run =
      AnimationController(vsync: this, upperBound: 2, value: reduceMotion ? 1 : 0);
  bool _started = reduceMotion;

  void _arrive() => _run.animateTo(1, duration: const Duration(milliseconds: 3200), curve: Curves.easeOutCubic);

  Future<void> _depart() async {
    if (reduceMotion || _run.isAnimating) return;
    await _run.animateTo(2, duration: const Duration(milliseconds: 1800), curve: Curves.easeInCubic);
    if (!mounted) return;
    _run.value = 0;
    _arrive();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    const title = '기차 타고 군산으로,\n30명이 함께한 2박 3일';
    const body = '코레일 수도권서부본부와 함께 해피트레인을 탔습니다. 군산 근대역사거리와 경암동 철길마을을 걷고 변산반도까지 다녀왔습니다.';
    final links = Wrap(spacing: 28, children: [
      TextLink('여행 이야기 읽기', onTap: widget.onRead),
      TextLink('영상으로 보기', onTap: widget.onWatch),
    ]);
    const bodyText = KoText(body, style: TextStyle(fontSize: 18, height: 1.7, color: AppColors.ink));

    return ColoredBox(
      color: const Color(0xFFDCEBFA),
      child: Column(children: [
        Wrapped(
          top: narrow ? 52 : 76,
          bottom: 28,
          child: narrow
              ? Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [const SectionHeading(title), const SizedBox(height: 16), bodyText, const SizedBox(height: 12), links])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Expanded(flex: 6, child: SectionHeading(title)),
                  const SizedBox(width: 40),
                  Expanded(flex: 6, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bodyText, const SizedBox(height: 12), links])),
                ]),
        ),
        InView(
          duration: Duration.zero,
          builder: (_, t) => AnimatedBuilder(
            animation: t,
            builder: (_, child) {
              if (t.value == 1 && !_started) {
                _started = true;
                WidgetsBinding.instance.addPostFrameCallback((_) => _arrive());
              }
              return child!;
            },
            child: Semantics(
              label: '네 가지 색 객차에 사람들이 탄 기차 그림',
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _depart,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _TrainPainter(_run),
                      size: Size(double.infinity, narrow ? 130 : 190),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _TrainPainter extends CustomPainter {
  final Animation<double> run;
  _TrainPainter(this.run) : super(repaint: run);

  static const _cars = [AppColors.green, AppColors.purple, AppColors.orange, AppColors.yellow];
  static const _faces = [Color(0xFFF2C9A1), Color(0xFFE8B48A), Color(0xFFF6D5B5)];
  static const _hair = [Color(0xFF2B2320), Color(0xFF4A3A33), Color(0xFF8C8C8C), Color(0xFF1F1F1F)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final u = size.height / 190; // 190 높이를 기준으로 그린다
    final ground = size.height - 34 * u;
    final p = Paint();

    canvas.drawRect(Rect.fromLTRB(0, ground + 10 * u, size.width, size.height), p..color = AppColors.green);
    p.color = const Color(0xFF7A5A3C);
    for (double x = 0; x < size.width; x += 30 * u) {
      canvas.drawRect(Rect.fromLTWH(x, ground + 5 * u, 16 * u, 7 * u), p);
    }
    canvas.drawRect(Rect.fromLTWH(0, ground, size.width, 5 * u), p..color = const Color(0xFF5B6470));

    final carW = 196 * u, carH = 104 * u, gap = 12 * u, noseW = 236 * u;
    final length = _cars.length * (carW + gap) + noseW;
    final stop = math.min((size.width - length) / 2, size.width - length - 16 * u);
    final left = run.value <= 1
        ? -length + (stop + length) * run.value
        : stop + (size.width - stop + 40) * (run.value - 1);
    final moving = run.isAnimating;

    void wheels(double x, double w) {
      for (final wx in [x + 38 * u, x + 64 * u, x + w - 64 * u, x + w - 38 * u]) {
        final c = Offset(wx, ground - 11 * u);
        canvas.drawCircle(c, 11 * u, p..color = AppColors.ink);
        final a = left / (11 * u);
        p
          ..color = Colors.white
          ..strokeWidth = 2.5 * u;
        canvas.drawLine(c - Offset(math.cos(a), math.sin(a)) * 7 * u, c + Offset(math.cos(a), math.sin(a)) * 7 * u, p);
      }
    }

    void windows(double x, double top, int count, int seed) {
      for (var i = 0; i < count; i++) {
        final rect = Rect.fromLTWH(x + 20 * u + i * 54 * u, top + 20 * u, 44 * u, 38 * u);
        canvas.save();
        canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(7 * u)));
        canvas.drawRect(rect, p..color = const Color(0xFFF3FAFF));
        final bob = moving ? math.sin(left / 22 + i * 1.7 + seed) * 2.2 * u : 0.0;
        final head = Offset(rect.center.dx, rect.bottom - 14 * u + bob);
        canvas.drawOval(Rect.fromCenter(center: Offset(head.dx, rect.bottom + 7 * u + bob), width: 34 * u, height: 22 * u),
            p..color = _cars[(i + seed + 1) % 4]);
        canvas.drawCircle(head - Offset(0, 3 * u), 11.5 * u, p..color = _hair[(i + seed) % 4]);
        canvas.drawCircle(head, 10 * u, p..color = _faces[(i * 2 + seed) % 3]);
        p.color = AppColors.ink;
        canvas.drawCircle(head + Offset(-3.4 * u, -0.5 * u), 1.3 * u, p);
        canvas.drawCircle(head + Offset(3.4 * u, -0.5 * u), 1.3 * u, p);
        canvas.drawArc(Rect.fromCenter(center: head + Offset(0, 2 * u), width: 8 * u, height: 6 * u), 0.2, math.pi - 0.4, false,
            Paint()
              ..color = AppColors.ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5 * u);
        canvas.restore();
      }
    }

    var x = left;
    for (final (i, color) in _cars.indexed) {
      final top = ground - 14 * u - carH + (moving ? math.sin(left / 18 + i) * 1.2 * u : 0);
      canvas.drawRect(Rect.fromLTWH(x + carW - 4 * u, ground - 34 * u, gap + 8 * u, 6 * u), p..color = AppColors.ink);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, top, carW, carH), Radius.circular(12 * u)), p..color = color);
      windows(x, top, 3, i);
      canvas.drawRect(Rect.fromLTWH(x, top + 72 * u, carW, 6 * u), p..color = Colors.white);
      wheels(x, carW);
      x += carW + gap;
    }

    final top = ground - 14 * u - carH + (moving ? math.sin(left / 18 + 4) * 1.2 * u : 0);
    final nose = Path()
      ..moveTo(x + 12 * u, top)
      ..lineTo(x + 140 * u, top)
      ..cubicTo(x + 196 * u, top + 4 * u, x + noseW, top + 58 * u, x + noseW, top + carH - 10 * u)
      ..quadraticBezierTo(x + noseW, top + carH, x + noseW - 12 * u, top + carH)
      ..lineTo(x + 12 * u, top + carH)
      ..quadraticBezierTo(x, top + carH, x, top + carH - 12 * u)
      ..lineTo(x, top + 12 * u)
      ..quadraticBezierTo(x, top, x + 12 * u, top)
      ..close();
    canvas.drawPath(nose, p..color = AppColors.blue);
    windows(x, top, 2, 2);
    canvas.drawPath(
      Path()
        ..moveTo(x + 136 * u, top + 18 * u)
        ..lineTo(x + 152 * u, top + 18 * u)
        ..quadraticBezierTo(x + 184 * u, top + 24 * u, x + 202 * u, top + 56 * u)
        ..lineTo(x + 136 * u, top + 56 * u)
        ..close(),
      p..color = const Color(0xFFF3FAFF),
    );
    canvas.save();
    canvas.clipPath(nose);
    canvas.drawRect(Rect.fromLTWH(x, top + 72 * u, noseW, 6 * u), p..color = Colors.white);
    canvas.restore();
    canvas.drawCircle(Offset(x + noseW - 14 * u, top + 88 * u), 6 * u, p..color = AppColors.yellow);
    wheels(x, noseW - 20 * u);
  }

  @override
  bool shouldRepaint(_TrainPainter old) => false;
}

// ───────────────────────── 공지 ─────────────────────────

class NoticesSection extends StatelessWidget {
  final List<Notice> notices;
  final void Function(Notice) onOpen;
  final VoidCallback onAll;
  const NoticesSection({super.key, required this.notices, required this.onOpen, required this.onAll});

  static final _year = RegExp(r'(20\d\d)\s*년\s*');

  static int yearOf(Notice n) => int.tryParse(_year.firstMatch(n.title)?.group(1) ?? '') ?? n.createdAt.year;

  static String shortTitle(Notice n) {
    final t = n.title.replaceFirst(_year, '').trim();
    return t.isEmpty ? n.title : t;
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final years = <int, List<Notice>>{};
    for (final n in notices) {
      years.putIfAbsent(yearOf(n), () => []).add(n);
    }
    final sorted = years.keys.toList()..sort((a, b) => b.compareTo(a));

    final lead = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading('공지와 살림 공개'),
      const SizedBox(height: 10),
      const KoText('해마다 예산과 결산, 기부금을 어디에 썼는지 공시합니다.', style: TextStyle(fontSize: 18, height: 1.65, color: _soft)),
      const SizedBox(height: 8),
      TextLink('공지사항 모두 보기', onTap: onAll),
    ]);

    final list = Column(children: [
      for (final y in sorted.take(4))
        InView(
          duration: const Duration(milliseconds: 700),
          builder: (_, t) => Stack(children: [
            // 가로줄이 왼쪽부터 그어진다.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: AnimatedBuilder(
                animation: t,
                builder: (_, __) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: Curves.easeOutCubic.transform(t.value),
                    child: Container(height: 2, color: AppColors.ink),
                  ),
                ),
              ),
            ),
            RiseIn(
              t: part(t, 0.15, 1),
              distance: 16,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: (narrow ? 72 : 110) * MediaQuery.textScalerOf(context).scale(1),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text('$y', style: const TextStyle(fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  Expanded(
                    child: Column(children: [
                      for (final n in years[y]!.take(5)) _NoticeRow(title: shortTitle(n), full: n.title, onTap: () => onOpen(n)),
                    ]),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      if (notices.isEmpty)
        const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Text('등록된 공지사항이 없습니다.', style: TextStyle(fontSize: 18, color: _soft))),
    ]);

    return Wrapped(
      top: narrow ? 60 : 96,
      bottom: narrow ? 64 : 104,
      child: narrow
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [lead, const SizedBox(height: 24), list])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 4, child: lead),
              const SizedBox(width: 48),
              Expanded(flex: 8, child: list),
            ]),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  final String title;
  final String full;
  final VoidCallback onTap;
  const _NoticeRow({required this.title, required this.full, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        label: full,
        onTap: onTap,
        builder: (_, active) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Expanded(
              child: AnimatedSlide(
                offset: Offset(active ? 0.015 : 0, 0),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: KoText(title,
                    style: TextStyle(
                        fontSize: 18, height: 1.5, color: active ? AppColors.blue : AppColors.ink,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
              ),
            ),
            const SizedBox(width: 20),
            AnimatedSlide(
              offset: Offset(active ? 0 : -0.4, 0),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: AnimatedOpacity(
                opacity: active ? 1 : 0.35,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.arrow_forward_rounded, color: active ? AppColors.blue : AppColors.ink, size: 24),
              ),
            ),
          ]),
        ),
      );
}

// ───────────────────────── 전화와 오시는 길 ─────────────────────────

class VisitSection extends StatelessWidget {
  final VoidCallback onCall;
  final VoidCallback onMap;
  const VisitSection({super.key, required this.onCall, required this.onMap});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final big = TextStyle(
        fontSize: narrow ? 26 : 34, height: 1.35, letterSpacing: -0.6, fontWeight: FontWeight.w700, color: Colors.white);
    const label = TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white);
    const note = TextStyle(fontSize: 18, height: 1.6, color: Colors.white);

    final phone = Pressable(
      onTap: onCall,
      builder: (_, active) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          RingingPhone(ringing: active, color: AppColors.yellow, size: 30),
          const SizedBox(width: 10),
          const Text('전화', style: label),
        ]),
        const SizedBox(height: 12),
        Text('010-9114-5923', style: big.copyWith(color: active ? AppColors.yellow : Colors.white)),
        const SizedBox(height: 8),
        const Text('수업, 봉사, 후원 문의를 받습니다.', style: note),
      ]),
    );

    final map = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        InView(
          duration: const Duration(milliseconds: 1100),
          builder: (_, t) => AnimatedBuilder(
            animation: t,
            builder: (_, child) => Transform.translate(
                offset: Offset(0, -70 * (1 - Curves.bounceOut.transform(t.value))),
                child: Opacity(opacity: (t.value * 4).clamp(0.0, 1.0), child: child)),
            child: const Icon(Icons.place, color: AppColors.yellow, size: 30),
          ),
        ),
        const SizedBox(width: 10),
        const Text('오시는 길', style: label),
      ]),
      const SizedBox(height: 12),
      KoText('인천 제물포구 월미문화로 95, 3층', style: big),
      const SizedBox(height: 4),
      TextLink('네이버 지도에서 보기', onTap: onMap, color: Colors.white),
    ]);

    return ColoredBox(
      color: AppColors.blue,
      child: Wrapped(
        top: narrow ? 52 : 72,
        bottom: narrow ? 52 : 72,
        child: narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [phone, const SizedBox(height: 40), map])
            : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: phone),
                const SizedBox(width: 48),
                Expanded(child: map),
              ]),
      ),
    );
  }
}

/// 자료를 불러오는 동안 초록 땅 위로 해가 오르내린다.
class SunriseLoader extends StatefulWidget {
  const SunriseLoader({super.key});

  @override
  State<SunriseLoader> createState() => _SunriseLoaderState();
}

class _SunriseLoaderState extends State<SunriseLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: reduceMotion ? 1 : 0);

  @override
  void initState() {
    super.initState();
    if (!reduceMotion) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRect(
            child: SizedBox(
              width: 120,
              height: 72,
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, child) => Transform.translate(
                    offset: Offset(0, 44 - 40 * Curves.easeInOut.transform(_c.value)), child: child),
                child: const OverflowBox(
                  maxHeight: 80,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: DecoratedBox(decoration: BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle)),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 160,
            height: 12,
            decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(6)),
          ),
        ]),
      );
}
