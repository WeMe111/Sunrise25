import 'package:flutter/material.dart';

import '../home/chrome.dart';
import '../home/hero.dart';
import '../home/motion.dart';
import '../home/sections.dart';
import '../models/press_release_model.dart';
import '../theme/app_theme.dart';
import 'page_parts.dart';

/// 신문에서 오려 초록 게시판에 붙인 기사들.
class PressPage extends StatelessWidget {
  final List<PressRelease> releases;
  final bool loading;
  final void Function(PressRelease) onOpen;
  final VoidCallback? onWrite;
  const PressPage({super.key, required this.releases, required this.loading, required this.onOpen, this.onWrite});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final head = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageTitle('보도자료', lead: '언론에 실린 협회 이야기를 오려 모았습니다.'),
      if (onWrite != null) ...[const SizedBox(height: 24), AdminButton(label: '보도자료 쓰기', onTap: onWrite!)],
    ]);
    final clippings = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (releases.isEmpty) Text(loading ? '불러오는 중입니다.' : '등록된 보도자료가 없습니다.', style: const TextStyle(fontSize: 18)),
      for (final (i, r) in releases.indexed)
        Padding(
          padding: EdgeInsets.only(bottom: narrow ? 36 : 56),
          child: InView(
            builder: (_, t) => _Clipping(release: r, tilt: i.isEven ? 0.0035 : -0.003, t: t, onOpen: () => onOpen(r)),
          ),
        ),
    ]);

    return ColoredBox(
      color: AppColors.green,
      child: Wrapped(
        top: narrow ? 36 : 64,
        bottom: narrow ? 24 : 48,
        child: narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [head, const SizedBox(height: 32), clippings])
            : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 4, child: head),
                const SizedBox(width: 48),
                Expanded(flex: 8, child: Padding(padding: const EdgeInsets.only(top: 20), child: clippings)),
              ]),
      ),
    );
  }
}

class _Clipping extends StatelessWidget {
  final PressRelease release;
  final double tilt;
  final Animation<double> t;
  final VoidCallback onOpen;
  const _Clipping({required this.release, required this.tilt, required this.t, required this.onOpen});

  static final _source = RegExp(r'출처:\s*([^\n(]+)');
  static final _original = RegExp(r'원문:\s*(https?://\S+)');

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final images = release.fileUrls.where(isImageUrl);
    final source = _source.firstMatch(release.content)?.group(1)?.trim();
    final original = _original.firstMatch(release.content)?.group(1);
    final opening = release.content.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).take(2);

    final article = Pressable(
      label: '${release.title}, ${[if (source != null) source, dateText(release.createdAt)].join(', ')}',
      onTap: onOpen,
      builder: (_, active) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (source != null) Expanded(child: Text(source, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700))) else const Spacer(),
          Text(dateText(release.createdAt), style: const TextStyle(fontSize: 17)),
        ]),
        Container(height: 4, color: AppColors.ink, margin: const EdgeInsets.only(top: 10, bottom: 22)),
        KoText(release.title,
            style: TextStyle(
                fontSize: narrow ? 27 : 42,
                height: 1.32,
                letterSpacing: -1,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.blue : AppColors.ink)),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 22),
          ClipRect(
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: AnimatedScale(
                scale: active ? 1.04 : 1,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                child: Image.network(images.first, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ImageMissing()),
              ),
            ),
          ),
        ],
        for (final p in opening) ...[
          const SizedBox(height: 16),
          KoText(p, style: const TextStyle(fontSize: 18, height: 1.75)),
        ],
      ]),
    );

    return AnimatedBuilder(
      animation: t,
      // 위에서 내려와 게시판에 붙는다.
      builder: (_, child) {
        final v = Curves.easeOutBack.transform(t.value);
        return Opacity(
          opacity: (t.value * 2.5).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - v) * -70),
            child: Transform.rotate(angle: (tilt + (1 - v) * 0.02) * 6.283, child: child),
          ),
        );
      },
      child: Stack(clipBehavior: Clip.none, children: [
        ClipPath(
          clipper: const _ScissorClipper(),
          child: Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(narrow ? 20 : 48, narrow ? 34 : 48, narrow ? 20 : 48, narrow ? 36 : 52),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              article,
              const SizedBox(height: 20),
              Wrap(spacing: 32, children: [
                TextLink('기사 끝까지 읽기', onTap: onOpen),
                if (original != null) TextLink('신문사 원문 보기', onTap: () => openUrl(original)),
              ]),
            ]),
          ),
        ),
        Positioned(
          top: -14,
          left: 0,
          right: 0,
          child: Center(
            child: Transform.rotate(
              angle: -0.04,
              child: Container(width: narrow ? 110 : 160, height: 34, color: AppColors.yellow),
            ),
          ),
        ),
      ]),
    );
  }
}

/// 가위로 오린 듯 아래쪽이 고르지 않은 종이.
class _ScissorClipper extends CustomClipper<Path> {
  const _ScissorClipper();

  static const _cut = [6, 0, 9, 4, 12, 3, 8, 1, 10, 5];

  @override
  Path getClip(Size s) {
    final path = Path()
      ..moveTo(0, 4)
      ..lineTo(s.width * 0.6, 0)
      ..lineTo(s.width, 5);
    for (var i = 0; i < _cut.length; i++) {
      path.lineTo(s.width * (1 - i / (_cut.length - 1)), s.height - _cut[i]);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_ScissorClipper old) => false;
}
