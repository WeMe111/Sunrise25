import 'package:flutter/material.dart';

import '../home/chrome.dart';
import '../home/motion.dart';
import '../home/sections.dart';
import '../models/notice_model.dart';
import '../theme/app_theme.dart';
import 'page_parts.dart';

/// 해마다 서류철이 한 권씩 꽂혀 있고, 고른 서류철이 펼쳐진다.
class NoticePage extends StatefulWidget {
  final List<Notice> notices;
  final bool loading;
  final void Function(Notice) onOpen;
  final VoidCallback? onWrite;
  const NoticePage({super.key, required this.notices, required this.loading, required this.onOpen, this.onWrite});

  @override
  State<NoticePage> createState() => _NoticePageState();
}

class _NoticePageState extends State<NoticePage> {
  int? _picked;

  // 해가 바뀌어도 같은 연도는 같은 색을 쓴다.
  static Color _colorOf(int year) => menuColors[year % 5];
  static Color _inkOf(int year) => const [AppColors.purple, AppColors.blue].contains(_colorOf(year)) ? Colors.white : AppColors.ink;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final byYear = <int, List<Notice>>{};
    for (final n in widget.notices) {
      byYear.putIfAbsent(NoticesSection.yearOf(n), () => []).add(n);
    }
    final years = byYear.keys.toList()..sort((a, b) => b.compareTo(a));

    return ColoredBox(
      color: Colors.white,
      child: Column(children: [
        Wrapped(
          top: narrow ? 36 : 64,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const PageTitle('공지사항', lead: '협회 소식과 예산, 결산, 기부금 공시를 해마다 모아 둡니다. 연도를 누르면 그해 서류가 펼쳐집니다.'),
            if (widget.onWrite != null) ...[const SizedBox(height: 20), AdminButton(label: '공지 쓰기', onTap: widget.onWrite!)],
            SizedBox(height: narrow ? 12 : 20),
            if (years.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 80),
                child: Text(widget.loading ? '불러오는 중입니다.' : '등록된 공지사항이 없습니다.', style: const TextStyle(fontSize: 18, color: AppColors.textSecondary)),
              )
            else
              _shelf(years, byYear, narrow),
          ]),
        ),
        if (years.isNotEmpty) _folder(_picked ?? years.first, byYear[_picked ?? years.first]!, narrow),
      ]),
    );
  }

  Widget _shelf(List<int> years, Map<int, List<Notice>> byYear, bool narrow) {
    final open = _picked ?? years.first;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final height = narrow ? 150.0 : 230.0;
    return InView(
      duration: const Duration(milliseconds: 1300),
      builder: (_, t) => SizedBox(
        height: height + 28,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final (i, y) in years.indexed)
              SlideTransition(
                position: part(t, (i * 0.1).clamp(0, 0.5), (i * 0.1).clamp(0, 0.5) + 0.5, Curves.easeOutBack)
                    .drive(Tween(begin: const Offset(0, 1.2), end: Offset.zero)),
                child: Semantics(
                  selected: y == open,
                  child: Pressable(
                    label: '$y년 서류 ${byYear[y]!.length}건',
                    onTap: () => setState(() => _picked = y),
                    builder: (_, active) => AnimatedContainer(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutBack,
                      width: (narrow ? 80 : 168) * scale,
                      height: height + (y == open ? 26 : active ? 14 : 0),
                      margin: EdgeInsets.only(right: narrow ? 6 : 8),
                      padding: EdgeInsets.all(narrow ? 10 : 18),
                      decoration: BoxDecoration(
                        color: _colorOf(y),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Container(
                          color: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: narrow ? 8 : 14),
                          child: Column(children: [
                            Text('$y', style: TextStyle(fontSize: narrow ? 22 : 42, height: 1.2, letterSpacing: -0.5, fontWeight: FontWeight.w700)),
                            Text('${byYear[y]!.length}건', style: TextStyle(fontSize: narrow ? 16 : 18, height: 1.4)),
                          ]),
                        ),
                        const Spacer(),
                        // 서류철을 잡아 빼는 구멍
                        Center(
                          child: Container(
                            width: narrow ? 24 : 40,
                            height: narrow ? 24 : 40,
                            decoration: BoxDecoration(
                              color: y == open ? _colorOf(y) : AppColors.ink,
                              shape: BoxShape.circle,
                              border: Border.all(color: _inkOf(y), width: narrow ? 3 : 4),
                            ),
                          ),
                        ),
                        SizedBox(height: narrow ? 4 : 10),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _folder(int year, List<Notice> notices, bool narrow) => TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: _colorOf(year)),
        duration: const Duration(milliseconds: 320),
        builder: (_, color, child) => ColoredBox(color: color!, child: child),
        child: Wrapped(
          top: narrow ? 24 : 40,
          bottom: narrow ? 48 : 88,
          child: InView(
            key: ValueKey(year),
            duration: const Duration(milliseconds: 1000),
            builder: (_, t) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final (i, n) in notices.indexed)
                RiseIn(
                  t: part(t, (i * 0.1).clamp(0, 0.5), (i * 0.1).clamp(0, 0.5) + 0.5, Curves.easeOutBack),
                  distance: 56,
                  child: _Paper(notice: n, onTap: () => widget.onOpen(n)),
                ),
            ]),
          ),
        ),
      );
}

/// 서류 한 장. 첨부파일은 글을 열지 않고 바로 받는다.
class _Paper extends StatelessWidget {
  final Notice notice;
  final VoidCallback onTap;
  const _Paper({required this.notice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final fresh = notice.isNew && DateTime.now().difference(notice.createdAt).inDays < 30;
    final about = Pressable(
      label: '${notice.title}, ${notice.category}, ${dateText(notice.createdAt)}',
      onTap: onTap,
      builder: (_, active) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        KoText(notice.title.trim(),
            style: TextStyle(
                fontSize: narrow ? 20 : 24,
                height: 1.4,
                letterSpacing: -0.4,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.blue : AppColors.ink)),
        const SizedBox(height: 6),
        Wrap(spacing: 10, children: [
          if (fresh)
            const Text('새 글', style: TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w700, color: Color(0xFFB3261E))),
          Text('${notice.category}  ${dateText(notice.createdAt)}',
              style: const TextStyle(fontSize: 16, height: 1.5, color: AppColors.textSecondary)),
        ]),
      ]),
    );
    final files = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, url) in notice.fileUrls.indexed)
        _File(name: i < notice.fileNames.length ? notice.fileNames[i] : '파일 ${i + 1}', onTap: () => openUrl(url)),
    ]);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.fromLTRB(narrow ? 18 : 32, narrow ? 18 : 26, narrow ? 18 : 32, narrow ? 14 : 22),
      color: Colors.white,
      child: notice.fileUrls.isEmpty
          ? about
          : narrow
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [about, const SizedBox(height: 10), files])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 6, child: about),
                  const SizedBox(width: 40),
                  Expanded(flex: 5, child: files),
                ]),
    );
  }
}

class _File extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const _File({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        label: '$name 내려받기',
        onTap: onTap,
        builder: (_, active) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AnimatedSlide(
              offset: Offset(0, active ? 0.18 : 0),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: const Icon(Icons.download_rounded, size: 26, color: AppColors.blue),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: KoText(name,
                  style: TextStyle(
                      fontSize: 18,
                      height: 1.45,
                      color: AppColors.blue,
                      decorationColor: AppColors.blue,
                      decoration: active ? TextDecoration.underline : null)),
            ),
          ]),
        ),
      );
}
