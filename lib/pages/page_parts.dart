import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../home/chrome.dart';
import '../home/hero.dart';
import '../home/motion.dart';
import '../home/sections.dart';
import '../theme/app_theme.dart';

String dateText(DateTime d) => '${d.year}. ${d.month}. ${d.day}.';

bool isImageUrl(String url) => RegExp(r'\.(jpg|jpeg|png|gif|webp)(\?.*)?$', caseSensitive: false).hasMatch(url);

/// 메뉴 이름을 크게 보여주는 화면 제목.
class PageTitle extends StatelessWidget {
  final String text;
  final String lead;
  final Color color;
  const PageTitle(this.text, {super.key, required this.lead, this.color = AppColors.ink});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return InView(
      builder: (_, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        RiseIn(
          t: part(t, 0, 0.6),
          child: Semantics(
            header: true,
            // 글자를 크게 해도 제목이 단어 중간에서 끊기지 않게 폭에 맞춘다.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text,
                  style: TextStyle(
                      fontSize: narrow ? 44 : 76, height: 1.15, letterSpacing: narrow ? -1 : -2.5, fontWeight: FontWeight.w700, color: color)),
            ),
          ),
        ),
        SizedBox(height: narrow ? 10 : 16),
        RiseIn(
          t: part(t, 0.2, 0.8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: KoText(lead, style: TextStyle(fontSize: narrow ? 18 : 21, height: 1.6, color: color)),
          ),
        ),
      ]),
    );
  }
}

/// 관리자에게만 보이는 등록 버튼.
class AdminButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const AdminButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Pressable(
          onTap: onTap,
          builder: (_, active) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(color: active ? AppColors.ink : AppColors.blue, borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.edit, size: 20, color: Colors.white),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
            ]),
          ),
        ),
      );
}

/// 공지, 갤러리, 보도자료의 본문 화면.
class ArticleView extends StatelessWidget {
  final String backLabel;
  final VoidCallback onBack;
  final String title;
  final DateTime date;
  final String author;
  final String content;
  final List<String> fileUrls;
  final List<String> fileNames;

  /// 관리자일 때만 넘긴다.
  final VoidCallback? onDelete;

  const ArticleView({
    super.key,
    required this.backLabel,
    required this.onBack,
    required this.title,
    required this.date,
    required this.author,
    required this.content,
    required this.fileUrls,
    this.fileNames = const [],
    this.onDelete,
  });

  static final _url = RegExp(r'https?://[^\s\)]+');

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final images = fileUrls.where(isImageUrl).toList();
    final files = [for (final (i, u) in fileUrls.indexed) if (!isImageUrl(u)) (u, i < fileNames.length ? fileNames[i] : '파일 ${i + 1}')];

    return ColoredBox(
      color: Colors.white,
      child: Wrapped(
        top: narrow ? 24 : 44,
        bottom: narrow ? 64 : 104,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: InView(
              builder: (_, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _BackLink(label: backLabel, onTap: onBack),
                SizedBox(height: narrow ? 20 : 32),
                RiseIn(
                  t: part(t, 0, 0.6),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SectionHeading(title),
                    const SizedBox(height: 14),
                    Text('${dateText(date)}  $author', style: const TextStyle(fontSize: 17, color: AppColors.textSecondary)),
                  ]),
                ),
                const SizedBox(height: 28),
                RiseIn(
                  t: part(t, 0.2, 0.9),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final url in images)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(url,
                              fit: BoxFit.cover, width: double.infinity, errorBuilder: (_, __, ___) => const ImageMissing()),
                        ),
                      ),
                    for (final line in content.split('\n')) _line(line),
                    if (files.isNotEmpty) ...[
                      const SizedBox(height: 36),
                      const Text('첨부파일', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      for (final (url, name) in files) _FileRow(name: name, onTap: () => openUrl(url)),
                    ],
                  ]),
                ),
                if (onDelete != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: TextLink('이 글 삭제', onTap: onDelete!, color: const Color(0xFFB3261E)),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(String line) {
    if (line.trim().isEmpty) return const SizedBox(height: 16);
    const style = TextStyle(fontSize: 18, height: 1.8, color: AppColors.ink);
    final matches = _url.allMatches(line).toList();
    if (matches.isEmpty) return KoText(line, style: style);

    final spans = <TextSpan>[];
    var end = 0;
    for (final m in matches) {
      spans.add(TextSpan(text: line.substring(end, m.start)));
      final url = m.group(0)!;
      spans.add(TextSpan(
        text: url,
        style: const TextStyle(color: AppColors.blue, decoration: TextDecoration.underline),
        mouseCursor: SystemMouseCursors.click,
        recognizer: TapGestureRecognizer()..onTap = () => openUrl(url),
      ));
      end = m.end;
    }
    spans.add(TextSpan(text: line.substring(end)));
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

class _BackLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BackLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        builder: (_, active) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AnimatedSlide(
              offset: Offset(active ? -0.25 : 0, 0),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: const Icon(Icons.arrow_back_rounded, size: 24, color: AppColors.blue),
            ),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.blue)),
          ]),
        ),
      );
}

class _FileRow extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const _FileRow({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        label: '$name 내려받기',
        onTap: onTap,
        builder: (_, active) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: active ? AppColors.yellow : const Color(0xFFF1F1F1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(children: [
            Expanded(child: Text(name, style: const TextStyle(fontSize: 17, height: 1.5))),
            const SizedBox(width: 16),
            AnimatedSlide(
              offset: Offset(0, active ? 0.15 : 0),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: const Icon(Icons.download_rounded, size: 24, color: AppColors.ink),
            ),
          ]),
        ),
      );
}

class ImageMissing extends StatelessWidget {
  const ImageMissing({super.key});

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 160),
        color: const Color(0xFFF1F1F1),
        alignment: Alignment.center,
        child: const Text('사진을 불러오지 못했습니다.', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
      );
}

/// 폭에 맞춰 칸 수가 바뀌는 격자. 높이는 내용에 맞춘다.
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double minWidth;
  final double gap;
  const ResponsiveGrid({super.key, required this.children, this.minWidth = 300, this.gap = 32});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, box) {
        final columns = ((box.maxWidth + gap) / (minWidth + gap)).floor().clamp(1, 4);
        final width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(spacing: gap, runSpacing: gap, children: [for (final c in children) SizedBox(width: width, child: c)]);
      });
}
