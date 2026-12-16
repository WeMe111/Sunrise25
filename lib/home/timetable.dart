import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'hero.dart';
import 'motion.dart';
import 'sections.dart';

enum _Kind {
  language('말과 글', AppColors.orange, AppColors.ink),
  sports('운동', AppColors.green, AppColors.ink),
  arts('음악과 미술', AppColors.purple, Colors.white),
  life('생활과 취미', AppColors.yellow, AppColors.ink),
  mind('마음 돌봄', AppColors.blue, Colors.white);

  final String label;
  final Color color;
  final Color ink;
  const _Kind(this.label, this.color, this.ink);
}

class _Lesson {
  final String name;
  final String time;
  final _Kind kind;

  /// 특정 달에만 표시된 수업.
  final String? month;
  const _Lesson(this.name, this.time, this.kind, [this.month]);
}

const _days = ['월', '화', '수', '목', '금', '토'];

/// 2026년 성인장애인 평생교육시설 꿈땅 시간표. 시간대마다 월요일부터 토요일 순서.
const _table = <(String, List<List<_Lesson>>)>[
  ('오전', [
    [_Lesson('쉐프교실', '9:00~13:00', _Kind.life)],
    [_Lesson('e스포츠 1반', '9:00~12:00', _Kind.life), _Lesson('바리스타', '11:00~13:00', _Kind.life)],
    [_Lesson('기초한글', '9:00~11:00', _Kind.language), _Lesson('에세이', '11:00~13:00', _Kind.language)],
    [_Lesson('기초회화', '9:00~11:00', _Kind.language)],
    [_Lesson('수영', '9:00~13:00', _Kind.sports)],
    [_Lesson('수영', '8:00~12:00', _Kind.sports)],
  ]),
  ('오후', [
    [
      _Lesson('노래교실', '13:00~14:00', _Kind.arts),
      _Lesson('악기교실', '13:00~14:00', _Kind.arts, '6월'),
      _Lesson('볼링', '14:00~17:00', _Kind.sports),
    ],
    [_Lesson('건강체조', '14:00~15:00', _Kind.sports), _Lesson('e스포츠 2반', '15:00~18:00', _Kind.life)],
    [_Lesson('미술 2', '14:00~15:00', _Kind.arts), _Lesson('영화산책', '15:00~18:00', _Kind.life)],
    [_Lesson('인지행동치료', '14:00~15:00', _Kind.mind)],
    [_Lesson('토탈공예', '13:30~14:30', _Kind.arts), _Lesson('영어', '14:30~15:30', _Kind.language)],
    [],
  ]),
  ('저녁', [
    [_Lesson('천아트', '19:00~20:00', _Kind.arts)],
    [],
    [],
    [_Lesson('우쿨렐레', '19:00~20:00', _Kind.arts, '6월')],
    [],
    [],
  ]),
];

class TimetableSection extends StatefulWidget {
  final VoidCallback onMore;
  const TimetableSection({super.key, required this.onMore});

  @override
  State<TimetableSection> createState() => _TimetableSectionState();
}

class _TimetableSectionState extends State<TimetableSection> {
  _Kind? _kind;
  final int _today = DateTime.now().weekday - 1; // 일요일은 6이라 어느 요일에도 해당하지 않는다.
  late int _day = _today < 6 ? _today : 0;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return Wrapped(
      top: narrow ? 56 : 88,
      bottom: narrow ? 60 : 96,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeading('2026년 꿈땅 시간표'),
        const SizedBox(height: 10),
        const KoText('성인장애인 평생교육시설 꿈땅에서 월요일부터 토요일까지 수업합니다. 관심 있는 분야를 누르면 그 수업만 보입니다.',
            style: TextStyle(fontSize: 18, height: 1.65, color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        Wrap(spacing: 10, runSpacing: 10, children: [
          FilterChipButton(label: '전체 수업', selected: _kind == null, onTap: () => setState(() => _kind = null)),
          for (final k in _Kind.values)
            FilterChipButton(
              label: k.label,
              dot: k.color,
              selected: _kind == k,
              onTap: () => setState(() => _kind = _kind == k ? null : k),
            ),
        ]),
        const SizedBox(height: 28),
        InView(duration: const Duration(milliseconds: 1500), builder: (_, t) => narrow ? _narrow(t) : _wide(t)),
        const SizedBox(height: 28),
        const KoText('직업현장훈련은 월요일부터 금요일까지, 오전 9시부터 오후 3시까지 따로 운영합니다.',
            style: TextStyle(fontSize: 18, height: 1.65, color: AppColors.ink)),
        TextLink('협회가 하는 일 모두 보기', onTap: widget.onMore),
      ]),
    );
  }

  Widget _card(_Lesson lesson, Animation<double> t) {
    final dim = _kind != null && lesson.kind != _kind;
    return ScaleTransition(
      scale: t,
      child: AnimatedScale(
        scale: dim ? 0.94 : 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: dim ? 0.16 : 1,
          duration: const Duration(milliseconds: 260),
          child: _LessonCard(lesson),
        ),
      ),
    );
  }

  Widget _wide(Animation<double> t) => Column(children: [
        Row(children: [
          const SizedBox(width: 64),
          for (var d = 0; d < 6; d++)
            Expanded(child: Center(child: _DayLabel(day: _days[d], today: d == _today, t: part(t, 0.5, 1, Curves.bounceOut)))),
        ]),
        const SizedBox(height: 10),
        for (final (r, (slot, days)) in _table.indexed)
          Container(
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.ink, width: 2))),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  width: 64,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: Text(slot, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                for (var d = 0; d < 6; d++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      constraints: const BoxConstraints(minHeight: 84),
                      decoration: BoxDecoration(
                        color: days[d].isEmpty ? const Color(0xFFF5F5F5) : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        for (final (i, l) in days[d].indexed) ...[
                          if (i > 0) const SizedBox(height: 6),
                          Expanded(child: _card(l, part(t, r * 0.14 + d * 0.07, r * 0.14 + d * 0.07 + 0.35, Curves.easeOutBack))),
                        ],
                      ]),
                    ),
                  ),
              ]),
            ),
          ),
      ]);

  Widget _narrow(Animation<double> t) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          for (var d = 0; d < 6; d++) ...[
            if (d > 0) const SizedBox(width: 6),
            Expanded(
              child: Pressable(
                label: '${_days[d]}요일${d == _today ? ', 오늘' : ''}',
                onTap: () => setState(() => _day = d),
                builder: (_, __) => AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  height: 60 * MediaQuery.textScalerOf(context).scale(1),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: d == _day ? AppColors.ink : const Color(0xFFF1F1F1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(_days[d],
                        style: TextStyle(
                            fontSize: 20, height: 1.2, fontWeight: FontWeight.w700, color: d == _day ? Colors.white : AppColors.ink)),
                    if (d == _today)
                      Text('오늘', style: TextStyle(fontSize: 13, height: 1.3, color: d == _day ? AppColors.yellow : AppColors.ink)),
                  ]),
                ),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(_day),
            tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 600),
            builder: (_, v, __) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final (slot, days) in _table)
                if (days[_day].isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 8),
                    child: Text(slot, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                  for (final l in days[_day])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _card(l, part(AlwaysStoppedAnimation(v), 0, 1, Curves.easeOutBack)),
                    ),
                ],
            ]),
          ),
        ),
      ]);
}

class _LessonCard extends StatelessWidget {
  final _Lesson lesson;
  const _LessonCard(this.lesson);

  @override
  Widget build(BuildContext context) {
    final ink = lesson.kind.ink;
    final name = Wrap(spacing: 8, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
      KoText(lesson.name, style: TextStyle(fontSize: 19, height: 1.35, fontWeight: FontWeight.w700, color: ink)),
      if (lesson.month != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
          child: Text(lesson.month!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink)),
        ),
    ]);
    final time = Text(lesson.time, style: TextStyle(fontSize: 16, height: 1.4, color: ink));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(color: lesson.kind.color, borderRadius: BorderRadius.circular(8)),
      child: isNarrow(context)
          ? Row(children: [Expanded(child: name), const SizedBox(width: 12), time])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, time]),
    );
  }
}

class _DayLabel extends StatelessWidget {
  final String day;
  final bool today;
  final Animation<double> t;
  const _DayLabel({required this.day, required this.today, required this.t});

  @override
  Widget build(BuildContext context) {
    if (!today) return Text(day, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700));
    return AnimatedBuilder(
      animation: t,
      builder: (_, child) => Opacity(
        opacity: t.value.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, -36 * (1 - t.value)), child: child),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(20)),
        child: Text('오늘 $day', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }
}

/// 하나를 고르는 알약 모양 버튼.
class FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? dot;
  final VoidCallback onTap;
  const FilterChipButton({super.key, required this.label, required this.selected, required this.onTap, this.dot});

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        child: Pressable(
          onTap: onTap,
          builder: (_, active) => AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? AppColors.ink : (active ? const Color(0xFFEDEDED) : Colors.white),
              border: Border.all(color: AppColors.ink, width: 2),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (dot != null) ...[
                Container(width: 16, height: 16, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
                const SizedBox(width: 8),
              ],
              Text(label,
                  style: TextStyle(
                      fontSize: 17, height: 1.35, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.ink)),
            ]),
          ),
        ),
      );
}
