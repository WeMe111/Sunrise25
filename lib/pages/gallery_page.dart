import 'dart:html' as html;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../home/chrome.dart';
import '../home/hero.dart';
import '../home/motion.dart';
import '../home/sections.dart';
import '../models/gallery_model.dart';
import '../theme/app_theme.dart';
import 'page_parts.dart';

const _instagram = 'https://www.instagram.com/ggumdang/';
const _youtube = 'https://www.youtube.com/@%EA%BF%88%EB%95%85tv';

/// 인스타그램이 공식으로 주는 '퍼가기' 화면을 쓸지 정한다.
/// 계정 설정에서 '웹사이트 퍼가기'를 끄면 빈 화면이 나오므로 그때는 false로 바꾼다.
const _instagramEmbedOn = true;

const _night = Color(0xFF17131F);

class GalleryPage extends StatefulWidget {
  final List<ClassVideo> videos;
  final List<Gallery> items;
  final void Function(Gallery) onOpen;
  final VoidCallback? onWrite;
  const GalleryPage({super.key, required this.videos, required this.items, required this.onOpen, this.onWrite});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final _stage = GlobalKey();
  int _at = 0;
  bool _playing = false;

  void _pick(int i) {
    setState(() {
      _at = i;
      _playing = true;
    });
    final stage = _stage.currentContext;
    if (stage != null) {
      Scrollable.ensureVisible(stage, alignment: 0.1, duration: Duration(milliseconds: reduceMotion ? 1 : 500), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return Column(children: [
      ColoredBox(
        color: _night,
        child: Column(children: [
          Wrapped(
            top: narrow ? 36 : 64,
            child: const Align(
              alignment: Alignment.centerLeft,
              child: PageTitle('활동갤러리', lead: '꿈땅의 수업과 활동을 영상으로 보여드립니다. 아래 필름에서 보고 싶은 영상을 고르세요.', color: Colors.white),
            ),
          ),
          if (widget.videos.isNotEmpty) ...[
            SizedBox(height: narrow ? 24 : 40),
            Wrapped(key: _stage, child: _screen(widget.videos[_at], narrow)),
            SizedBox(height: narrow ? 24 : 40),
            _Film(videos: widget.videos, at: _at, onPick: _pick),
          ],
          Wrapped(
            top: 20,
            bottom: narrow ? 48 : 72,
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextLink('유튜브 꿈땅tv에서 더 보기', color: AppColors.yellow, onTap: () => openUrl(_youtube)),
            ),
          ),
        ]),
      ),
      if (widget.items.isNotEmpty || widget.onWrite != null) _Album(items: widget.items, onOpen: widget.onOpen, onWrite: widget.onWrite),
      const _InstagramSection(),
    ]);
  }

  Widget _screen(ClassVideo video, bool narrow) {
    final screen = AspectRatio(
      aspectRatio: 16 / 9,
      child: _playing
          ? _Player(key: ValueKey(video.id), id: video.id)
          : Pressable(
              label: '${video.title}, 영상 재생',
              onTap: () => setState(() => _playing = true),
              builder: (_, active) => Stack(fit: StackFit.expand, children: [
                Image.network('https://i.ytimg.com/vi/${video.id}/maxresdefault.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Image.network('https://i.ytimg.com/vi/${video.id}/mqdefault.jpg', fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox())),
                Center(
                  child: AnimatedScale(
                    scale: active ? 1.14 : 1,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                    child: Container(
                      width: narrow ? 72 : 112,
                      height: narrow ? 72 : 112,
                      decoration: const BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle),
                      child: Icon(Icons.play_arrow_rounded, size: narrow ? 46 : 72, color: AppColors.ink),
                    ),
                  ),
                ),
              ]),
            ),
    );
    final title = AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      layoutBuilder: (current, previous) => Stack(children: [...previous, if (current != null) current]),
      child: Column(key: ValueKey(video.id), crossAxisAlignment: CrossAxisAlignment.start, children: [
        KoText(video.title,
            style: TextStyle(fontSize: narrow ? 22 : 34, height: 1.4, letterSpacing: -0.6, fontWeight: FontWeight.w700, color: Colors.white)),
        if (video.seconds != null) ...[
          const SizedBox(height: 8),
          Text(video.length, style: const TextStyle(fontSize: 18, color: Colors.white)),
        ],
      ]),
    );
    return narrow
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [screen, const SizedBox(height: 16), title])
        : Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(flex: 8, child: screen),
            const SizedBox(width: 40),
            Expanded(flex: 3, child: title),
          ]);
  }
}

class _Player extends StatefulWidget {
  final String id;
  const _Player({super.key, required this.id});

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  late final _controller = YoutubePlayerController.fromVideoId(
    videoId: widget.id,
    autoPlay: true,
    params: const YoutubePlayerParams(showFullscreenButton: true, playsInline: true),
  );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => YoutubePlayer(controller: _controller, aspectRatio: 16 / 9);
}

/// 양옆에 구멍이 뚫린 필름. 한 칸이 영상 하나다.
class _Film extends StatefulWidget {
  final List<ClassVideo> videos;
  final int at;
  final void Function(int) onPick;
  const _Film({required this.videos, required this.at, required this.onPick});

  @override
  State<_Film> createState() => _FilmState();
}

class _FilmState extends State<_Film> {
  final _scroll = ScrollController();

  void _wind(int direction) {
    final to = (_scroll.offset + direction * _scroll.position.viewportDimension * 0.75).clamp(0.0, _scroll.position.maxScrollExtent);
    reduceMotion
        ? _scroll.jumpTo(to)
        : _scroll.animateTo(to, duration: const Duration(milliseconds: 800), curve: Curves.easeInOutCubic);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final width = narrow ? 200.0 : 280.0;
    final screen = MediaQuery.of(context).size.width;
    final side = narrow ? 20.0 : (screen > 1240 ? (screen - 1240) / 2 + 32 : 32.0);

    Widget arrow(String label, IconData icon, int direction) => Pressable(
          label: label,
          onTap: () => _wind(direction),
          builder: (_, active) => Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: active ? AppColors.yellow : Colors.white, shape: BoxShape.circle),
            child: Icon(icon, size: 30, color: AppColors.ink),
          ),
        );

    return InView(
      duration: const Duration(milliseconds: 1400),
      builder: (_, t) => Column(children: [
        // 필름이 오른쪽에서 감겨 들어온다.
        SlideTransition(
          position: part(t, 0, 1).drive(Tween(begin: const Offset(0.6, 0), end: Offset.zero)),
          child: ColoredBox(
            color: Colors.black,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false, dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad}),
              child: SingleChildScrollView(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                child: CustomPaint(
                  painter: const _HolesPainter(),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(side, 34, side, 34),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      for (final (i, v) in widget.videos.indexed)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Semantics(
                            selected: i == widget.at,
                            child: Pressable(
                              label: '${v.title}, 영상 재생',
                              onTap: () => widget.onPick(i),
                              builder: (_, active) => AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: width,
                                padding: const EdgeInsets.all(5),
                                color: i == widget.at ? AppColors.yellow : (active ? Colors.white : Colors.black),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Image.network('https://i.ytimg.com/vi/${v.id}/mqdefault.jpg',
                                      fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: AppColors.textSecondary)),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        Wrapped(
          top: 18,
          child: Row(children: [
            arrow('앞쪽 영상', Icons.arrow_back_rounded, -1),
            const SizedBox(width: 12),
            arrow('뒤쪽 영상', Icons.arrow_forward_rounded, 1),
          ]),
        ),
      ]),
    );
  }
}

class _HolesPainter extends CustomPainter {
  const _HolesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final hole = Paint()..color = _night;
    for (var x = 8.0; x < size.width; x += 30) {
      for (final y in [10.0, size.height - 24]) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 16, 14), const Radius.circular(3)), hole);
      }
    }
  }

  @override
  bool shouldRepaint(_HolesPainter old) => false;
}

/// 관리자가 홈페이지에 직접 올린 사진.
class _Album extends StatelessWidget {
  final List<Gallery> items;
  final void Function(Gallery) onOpen;
  final VoidCallback? onWrite;
  const _Album({required this.items, required this.onOpen, this.onWrite});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return ColoredBox(
      color: Colors.white,
      child: Wrapped(
        top: narrow ? 48 : 80,
        bottom: narrow ? 48 : 80,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading('사진'),
          const SizedBox(height: 20),
          if (onWrite != null) AdminButton(label: '사진 올리기', onTap: onWrite!),
          ResponsiveGrid(
            gap: narrow ? 12 : 20,
            minWidth: narrow ? 150 : 260,
            children: [
              for (final g in items)
                Pressable(
                  label: g.title,
                  onTap: () => onOpen(g),
                  builder: (_, active) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    ClipRect(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: AnimatedScale(
                          scale: active ? 1.07 : 1,
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                          child: g.imageUrls.isEmpty
                              ? const ImageMissing()
                              : Image.network(g.imageUrls.first, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ImageMissing()),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    KoText(g.title, style: TextStyle(fontSize: 18, height: 1.5, color: active ? AppColors.blue : AppColors.ink)),
                  ]),
                ),
            ],
          ),
        ]),
      ),
    );
  }
}

class _InstagramSection extends StatelessWidget {
  const _InstagramSection();

  static const _photos = ['draw', 'cook', 'read', 'drink', 'craft', 'game'];

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final words = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      FittedBox(
        child: Text('@ggumdang',
            style: TextStyle(fontSize: narrow ? 44 : 60, height: 1.2, letterSpacing: -1.5, fontWeight: FontWeight.w700)),
      ),
      const SizedBox(height: 10),
      KoText('꿈땅의 하루는 인스타그램에서 사진으로 볼 수 있습니다.', style: TextStyle(fontSize: narrow ? 18 : 21, height: 1.6)),
      const SizedBox(height: 14),
      TextLink('인스타그램 열기', color: AppColors.ink, size: 20, onTap: () => openUrl(_instagram)),
    ]);
    final photos = _instagramEmbedOn ? const _InstagramEmbed() : _grid();

    return ColoredBox(
      color: AppColors.yellow,
      child: Wrapped(
        top: narrow ? 44 : 80,
        bottom: narrow ? 44 : 80,
        child: narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [words, const SizedBox(height: 24), photos])
            : Row(children: [Expanded(flex: 5, child: words), const SizedBox(width: 56), Expanded(flex: 7, child: photos)]),
      ),
    );
  }

  Widget _grid() => Pressable(
        label: '꿈땅 인스타그램 열기',
        onTap: () => openUrl(_instagram),
        builder: (_, active) => InView(
          duration: const Duration(milliseconds: 1300),
          builder: (_, t) => GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final (i, name) in _photos.indexed)
                ScaleTransition(
                  scale: part(t, i * 0.1, i * 0.1 + 0.5, Curves.easeOutBack),
                  child: ClipRect(
                    child: AnimatedScale(
                      scale: active ? 1.08 : 1,
                      duration: Duration(milliseconds: 300 + i * 70),
                      curve: Curves.easeOutCubic,
                      child: Image.asset('assets/images/hero/$name.jpg', fit: BoxFit.cover),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}

/// 최근 게시물 여섯 개를 인스타그램이 직접 그려준다. 새로 올리면 저절로 바뀐다.
class _InstagramEmbed extends StatelessWidget {
  const _InstagramEmbed();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) => SizedBox(
          height: box.maxWidth * 2 / 3 + 150,
          child: HtmlElementView.fromTagName(
            tagName: 'iframe',
            onElementCreated: (element) => (element as html.IFrameElement)
              ..src = '${_instagram}embed/'
              ..title = '꿈땅 인스타그램 최근 게시물'
              ..style.border = '0'
              ..style.width = '100%'
              ..style.height = '100%'
              ..style.background = 'white',
          ),
        ),
      );
}
