import 'dart:html' as html;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'hero.dart';
import 'motion.dart';
import 'sections.dart';

const menuNames = ['협회소개', '공지사항', '활동갤러리', '보도자료', '후원하기', '공모사업'];
const menuColors = [AppColors.yellow, AppColors.orange, AppColors.purple, AppColors.green, AppColors.blue, AppColors.teal];

void openUrl(String url) => html.window.open(url, '_blank');

class SiteHeader extends StatelessWidget {
  /// 0은 메인, 1부터 메뉴 순서.
  final int current;
  final void Function(int page) onNavigate;
  final bool bigText;
  final VoidCallback onToggleText;

  const SiteHeader({
    super.key,
    required this.current,
    required this.onNavigate,
    required this.bigText,
    required this.onToggleText,
  });

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    const name = TextStyle(height: 1.2, letterSpacing: -0.8, fontWeight: FontWeight.w700, color: AppColors.ink);
    final logo = Pressable(
      label: '사단법인 인천장애인능력개발협회 처음 화면으로',
      onTap: () => onNavigate(0),
      builder: (_, active) => ExcludeSemantics(
        child: FittedBox(
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AnimatedRotation(
              turns: active ? -0.03 : 0,
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              child: Image.asset('assets/images/symbol.png', height: narrow ? 58 : 84),
            ),
            SizedBox(width: narrow ? 12 : 20),
            if (narrow)
              Text('(사)인천장애인\n능력개발협회', style: name.copyWith(fontSize: 24))
            else
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('사단법인', style: TextStyle(fontSize: 20, height: 1.3, color: AppColors.ink)),
                Text('인천장애인능력개발협회', style: name.copyWith(fontSize: 40, letterSpacing: -1.4)),
              ]),
          ]),
        ),
      ),
    );
    final size = Pressable(
      onTap: onToggleText,
      builder: (_, active) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(horizontal: narrow ? 10 : 20, vertical: narrow ? 10 : 13),
        decoration: BoxDecoration(
          color: bigText || active ? AppColors.ink : Colors.white,
          border: Border.all(color: AppColors.ink, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(bigText ? (narrow ? '원래대로' : '글자 원래대로') : '글자 크게',
            style: TextStyle(
                fontSize: narrow ? 17 : 20, fontWeight: FontWeight.w700, color: bigText || active ? Colors.white : AppColors.ink)),
      ),
    );

    return ColoredBox(
      color: Colors.white,
      child: Column(children: [
        Wrapped(
          top: narrow ? 14 : 22,
          bottom: narrow ? 8 : 12,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: logo),
            const SizedBox(width: 16),
            size,
          ]),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (i, name) in menuNames.indexed)
            Expanded(
              child: _MenuTab(name: name, color: menuColors[i], current: current == i + 1, onTap: () => onNavigate(i + 1)),
            ),
        ]),
      ]),
    );
  }
}

/// 화면 폭을 여섯으로 나눈 색 메뉴. 지금 보는 메뉴는 공지사항 서류철처럼 위로 솟는다.
class _MenuTab extends StatelessWidget {
  final String name;
  final Color color;
  final bool current;
  final VoidCallback onTap;
  const _MenuTab({required this.name, required this.color, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final ink = const [AppColors.purple, AppColors.blue, AppColors.teal].contains(color) ? Colors.white : AppColors.ink;
    return Semantics(
      selected: current,
      child: Pressable(
        label: name,
        onTap: onTap,
        builder: (_, active) => Padding(
          padding: EdgeInsets.only(top: narrow ? 8 : 12),
          child: AnimatedContainer(
            duration: Duration(milliseconds: reduceMotion ? 1 : 320),
            curve: Curves.easeOutBack,
            color: color,
            padding: EdgeInsets.fromLTRB(4, (narrow ? 10 : 16) + (current ? 8 : active ? 4 : 0), 4, narrow ? 8 : 12),
            child: ExcludeSemantics(
              child: Column(children: [
                // 글자가 긴 메뉴가 줄어들어도 칸 높이는 모두 같게 둔다.
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(narrow ? 20 : 25) * 1.25 * (narrow ? 2 : 1),
                  child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    // 좁은 화면에서는 '협회 / 소개'처럼 두 줄로 크게 쓴다.
                    narrow ? '${name.substring(0, 2)}\n${name.substring(2)}' : name,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: narrow ? 20 : 25, height: 1.25, letterSpacing: -0.4, fontWeight: FontWeight.w700, color: ink),
                  ),
                  ),
                ),
                const SizedBox(height: 5),
                // 밑줄이 왼쪽에서 오른쪽으로 그어진다.
                TweenAnimationBuilder<double>(
                  tween: Tween(end: active || current ? 1 : 0),
                  duration: Duration(milliseconds: reduceMotion ? 1 : 280),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, child) =>
                      Transform(alignment: Alignment.centerLeft, transform: Matrix4.diagonal3Values(v, 1, 1), child: child),
                  child: Container(width: narrow ? 40 : 110, height: 4, color: ink),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class SiteFooter extends StatelessWidget {
  final String? user;
  final VoidCallback onLogin;
  final VoidCallback onSignup;
  final VoidCallback onLogout;
  final VoidCallback onBlog;
  final VoidCallback onTaxOffice;

  /// 검색에서도 들어올 수 있는 소개 페이지(web/ 아래 HTML)를 연다.
  final ValueChanged<String> onPage;

  const SiteFooter({
    super.key,
    required this.user,
    required this.onLogin,
    required this.onSignup,
    required this.onLogout,
    required this.onBlog,
    required this.onTaxOffice,
    required this.onPage,
  });

  @override
  Widget build(BuildContext context) {
    Widget link(String text, VoidCallback onTap) => Pressable(
          onTap: onTap,
          builder: (_, active) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(text,
                style: TextStyle(
                    fontSize: 16,
                    color: active ? AppColors.blue : AppColors.textSecondary,
                    decoration: TextDecoration.underline)),
          ),
        );
    const plain = TextStyle(fontSize: 16, height: 1.6, color: AppColors.textSecondary);

    return ColoredBox(
      color: Colors.white,
      child: Wrapped(
        top: 28,
        bottom: 36,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 28, crossAxisAlignment: WrapCrossAlignment.center, children: [
            link('협회 안내', () => onPage('/association')),
            link('꿈땅 안내', () => onPage('/ggumdang')),
            link('인천개항', () => onPage('/gaehang')),
            link('블로그', onBlog),
            link('국세청', onTaxOffice),
            if (user == null) ...[
              link('로그인', onLogin),
              link('회원가입', onSignup),
            ] else ...[
              Text(user!, style: plain),
              link('로그아웃', onLogout),
            ],
          ]),
          const SizedBox(height: 10),
          const KoText('(사)인천장애인능력개발협회  인천 제물포구 월미문화로 95, 3층  010-9114-5923', style: plain),
        ]),
      ),
    );
  }
}
