import 'package:flutter/material.dart';

import '../home/chrome.dart';
import '../home/hero.dart';
import '../home/motion.dart';
import '../home/sections.dart';
import '../theme/app_theme.dart';
import 'page_parts.dart';

// 2026년도 장애인단체육성 공모사업(With-us)의 진행 기록.
// 사업 일지, 결과보고, 회의록, 리플렛에서 옮겼다. 참여자 이름과 얼굴은 공개하지 않는다.

class _Photo {
  final String file;
  final String label;
  const _Photo(this.file, this.label);
  String get path => 'assets/images/withus/$file.jpg';
}

class _Record {
  final int month;

  /// 한눈에 보기 표에 쓰는 짧은 날짜.
  final String short;
  final String date;
  final String title;
  final String place;
  final String? people;
  final String text;
  final List<_Photo> photos;
  const _Record(this.month, this.short, this.date, this.title,
      {required this.place, this.people, required this.text, this.photos = const []});
}

class _Program {
  final String name;
  final int plan;
  final Color color;
  final Color ink;
  final String lead;
  final List<_Record> records;
  const _Program(this.name, this.plan, this.color, this.ink, this.lead, this.records);
}

const _programs = [
  _Program('요리나눔교실', 9, AppColors.orange, AppColors.ink, '제철 음식과 명절 음식을 함께 만들어 먹고 나누었습니다.', [
    _Record(4, '10일', '4월 10일', '삼계탕과 녹두죽',
        place: '협회 쉐프교실 교육장',
        people: '참여자 22명',
        text: '치아와 소화를 생각해 부드럽게 삶은 삼계탕과 찹쌀 녹두죽을 만들어 포장해 드렸습니다. 한 해 일정을 안내하고, 먹고 싶은 음식과 가고 싶은 곳을 여쭈었습니다.',
        photos: [_Photo('cook1a', '교육장에서 현수막을 펼치고 찍은 단체 사진'), _Photo('cook1b', '종이봉투에 담아 포장한 삼계탕과 죽')]),
    _Record(4, '28일', '4월 28일', '쑥과 칡으로 만든 떡국과 전',
        place: '협회 쉐프교실 교육장',
        people: '참여자 20명',
        text: '손질한 재료를 나누어 드리고 강사의 순서에 따라 쑥떡국, 칡떡국과 전을 만들었습니다. 손이 불편한 분은 봉사자가 함께 요리했습니다.',
        photos: [_Photo('cook2a', '재료 꾸러미가 놓인 탁자에 둘러선 참여자들'), _Photo('cook2b', '강사와 함께 팬에 요리하는 참여자들')]),
    _Record(6, '4일', '6월 4일', '꼬막비빔밥과 월미바다열차',
        place: '협회 쉐프교실 교육장, 월미도',
        people: '참여자 20명',
        text: '재료를 나누어 씻고 썰어 꼬막비빔밥과 반찬, 과일을 차렸습니다. 식사 뒤에는 바다열차를 타고 문화해설을 들었습니다.',
        photos: [_Photo('cook3a', '꼬막비빔밥 재료와 과일 접시'), _Photo('cook3b', '월미도 국립인천해양박물관 앞 단체 사진')]),
    _Record(7, '24일', '7월 24일', '중복맞이 삼계탕과 야채튀김',
        place: '협회 쉐프교실 교육장',
        people: '참여자 26명, 수어통역 2명, 봉사자 2명',
        text: '삼계탕, 야채튀김, 과일을 차려 함께 먹고, 여름철 음식 보관에서 조심할 점을 나누었습니다.',
        photos: [_Photo('cook4a', '교육장에 모여 식사하는 참여자들'), _Photo('cook4b', '쟁반에 담긴 야채튀김')]),
    _Record(7, '25일', '7월 25일', '중복맞이 삼계탕, 과일, 튀김',
        place: '협회 교육장', text: '전날에 이어 삼계탕과 과일, 튀김으로 중복 음식을 나누었습니다.'),
    _Record(8, '28일', '8월 28일', '무더위에 챙겨 먹는 건강식',
        place: '논현동 샤브샤브 식당',
        people: '참여자 20명',
        text: '더위로 교육장에서 요리하기 어려워 식당에서 진행했습니다. 야채와 두부, 국수를 골라 담아 1인 냄비에 직접 끓여 먹었습니다.',
        photos: [_Photo('cook6a', '진열대에서 야채를 고르는 참여자들'), _Photo('cook6b', '탁자에 앉아 샤브샤브를 먹는 참여자들')]),
    _Record(9, '22일', '9월 22일', '추석 명절 음식 (첫째 날)',
        place: '협회 쉐프교실 교육장',
        people: '참여자 17명, 봉사자 5명',
        text: '조를 나누어 동태전, 동그랑땡, 꼬치전, 나물, 갈비를 만들었습니다. 한 분이 세 봉투씩 가져가 명절에 드실 수 있게 했습니다.',
        photos: [_Photo('cook7a', '쟁반마다 가득 담긴 명절 전'), _Photo('cook7b', '전을 부치는 봉사자와 참여자')]),
    _Record(9, '23일', '9월 23일', '추석 명절 음식 (둘째 날)',
        place: '협회 쉐프교실 교육장',
        people: '참여자 21명, 봉사자 5명',
        text: '전날과 같은 음식을 다른 참여자들과 만들었습니다. 몸이 불편해 요리가 어려운 분은 봉사자가 도왔고, 음식을 더 넉넉히 싸 드렸습니다.'),
    _Record(12, '7일', '12월 7일', '한 해를 돌아보는 만찬과 평가회',
        place: '협회 교육장',
        people: '참여자와 봉사자 29명',
        text: '마지막 시간으로 모든 참여자가 한자리에 모였습니다. 수육, 연어, 새우와 반찬을 나누며 한 해 사업을 돌아보았습니다.',
        photos: [_Photo('cook9a', '수육, 연어, 새우로 차린 만찬'), _Photo('cook9b', '음식을 접시에 담는 참여자들')]),
  ]),
  _Program('인천 문화투어', 4, AppColors.blue, Colors.white, '혼자 나서기 어려운 분들을 차로 모시고 우리 고장을 둘러보았습니다.', [
    _Record(4, '14일', '4월 14일', '자유공원 벚꽃 나들이',
        place: '자유공원, 근처 카페',
        people: '참여자 20명',
        text: '이동이 어려운 분은 집 앞에서부터 차로 모셨습니다. 벚꽃길을 걷고 카페에서 이야기를 나눈 뒤 도시락을 드리고 댁까지 모셔다 드렸습니다.',
        photos: [_Photo('incheon1a', '활짝 핀 벚꽃 아래 단체 사진'), _Photo('incheon1b', '자유공원에서 현수막을 펼치고 찍은 단체 사진')]),
    _Record(6, '1일', '6월 1일', '강화 석모도와 교동도',
        place: '석모도 미네랄 온천, 교동 대룡시장, 전망대',
        people: '참여자와 봉사자 43명',
        text: '45인승 버스와 휠체어용 승합차, 두 대로 이동했습니다. 온천을 체험하고 시장에서 밴댕이회덮밥을 먹은 뒤, 전망대에서 북한 땅을 바라보았습니다.',
        photos: [_Photo('incheon2a', '강화에서 현수막을 펼치고 찍은 단체 사진'), _Photo('incheon2b', '전망대 영상실에 앉은 참여자들')]),
    _Record(8, '3일', '8월 3일', '송도 솔찬공원과 케이슨24',
        place: '송도 솔찬공원 일대',
        people: '참여자 20명, 봉사자 5명',
        text: '더위를 피해 식당에서 먼저 모여 영상으로 송도를 알아보고, 차로 해안도로와 복합문화공간을 둘러보았습니다.',
        photos: [_Photo('incheon3a', '송도 식당 앞에서 현수막을 펼치고 찍은 단체 사진'), _Photo('incheon3b', '송도 솔찬공원 바닷가 산책로')]),
    _Record(10, '26일', '10월 26일', '소래포구의 가을',
        place: '소래 어시장, 해안도로, 전망대',
        people: '참여자 25명',
        text: '세 팀으로 나누어 차량과 전철로 이동했습니다. 어시장을 둘러보고 해물칼국수를 먹은 뒤, 단풍 든 해안도로를 걸어 새우타워까지 보았습니다.'),
  ]),
  _Program('전국 힐링여행', 4, AppColors.green, AppColors.ink, '2박 3일 여행을 두 번 다녀왔습니다.', [
    _Record(5, '17~19일', '5월 17~19일', '전북 임실과 남원',
        place: '붕어섬, 임실치즈테마파크, 광한루원, 오수견 마을',
        people: '참여자 16명, 봉사자 10명',
        text: '출렁다리를 건너 붕어섬 꽃밭을 걷고, 치즈테마파크와 광한루원을 견학했습니다. 저녁에는 전문상담사와 마음을 나누는 시간을 가졌습니다.',
        photos: [_Photo('nation1a', '붕어섬 출렁다리 앞 단체 사진'), _Photo('nation1b', '임실치즈테마파크 잔디밭에 앉은 참여자들')]),
    _Record(9, '6~8일', '9월 6~8일', '강원 고성과 속초',
        place: '송지호 해변, 통일전망타워, 6.25전쟁체험전시관, 속초 시장',
        people: '참여자 22명, 봉사자 8명',
        text: '해변에서 일출을 보고 통일전망타워와 전쟁체험전시관을 견학했습니다. 청각장애 어르신들이 발달장애, 지체장애 참여자의 이동을 도왔습니다.',
        photos: [_Photo('nation2a', '송지호 해변에서 현수막을 펼치고 찍은 단체 사진'), _Photo('nation2b', '6.25전쟁체험전시관 앞 단체 사진')]),
  ]),
  _Program('해외 문화체험', 1, AppColors.purple, Colors.white, '일본 홋카이도 시미즈에 머물며 현지 생활과 장애인 시설을 만났습니다.', [
    _Record(9, '9/29~10/3', '9월 29일~10월 3일', '일본 홋카이도 시미즈',
        place: '시미즈 전망대, 오비히로, 장애인 직업시설 ‘민탈’',
        people: '참여자 9명, 인솔자와 봉사자 6명',
        text: '4박 5일 동안 장애인 직업시설을 방문하고, 한국 음식을 만들어 현지 주민과 나누었습니다. 청각장애 참여자가 휠체어를 밀고 발달장애 참여자가 짐을 맡는 등 서로 도우며 여행했습니다.',
        photos: [
          _Photo('japan1a', '휠체어를 밀며 산책하는 참여자들'),
          _Photo('japan1b', '시미즈 전망대 표지판 앞에서 손을 든 참여자들'),
          _Photo('japan1c', '메밀국수로 점심을 먹는 참여자들'),
        ]),
  ]),
];

class WithUsPage extends StatefulWidget {
  const WithUsPage({super.key});

  @override
  State<WithUsPage> createState() => _WithUsPageState();
}

class _WithUsPageState extends State<WithUsPage> {
  final Map<_Record, GlobalKey> _keys = {
    for (final p in _programs)
      for (final r in p.records) r: GlobalKey(),
  };

  void _show(_Record r) {
    final target = _keys[r]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target,
        alignment: 0.05, duration: Duration(milliseconds: reduceMotion ? 1 : 600), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Colors.white,
        child: Column(children: [
          const _Intro(),
          _Overview(onShow: _show),
          const _Facts(),
          const _Preparation(),
          for (final p in _programs) _ProgramSection(program: p, keys: _keys),
          const _Review(),
        ]),
      );
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return ColoredBox(
      color: AppColors.teal,
      child: Wrapped(
        top: narrow ? 36 : 64,
        bottom: narrow ? 36 : 60,
        child: const Align(
          alignment: Alignment.centerLeft,
          child: PageTitle(
            '장애인단체육성\n공모사업',
            lead: '2026년 인천광역시 보조금으로 운영한 ‘With-us 독거장애인 자립지원 프로그램’의 진행 기록입니다.',
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── 한눈에 보기 ─────────────────────────

/// 계획한 횟수와 실제로 진행한 날짜. 날짜를 누르면 그날의 기록으로 내려간다.
class _Overview extends StatelessWidget {
  final ValueChanged<_Record> onShow;
  const _Overview({required this.onShow});

  static const _months = [4, 5, 6, 7, 8, 9, 10, 11, 12];

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final plan = _programs.fold(0, (n, p) => n + p.plan);
    final done = _programs.fold(0, (n, p) => n + p.records.length);

    return Wrapped(
      top: narrow ? 44 : 72,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionHeading(done == plan ? '계획한 $plan회를 모두 진행했습니다' : '계획한 $plan회 가운데 $done회를 진행했습니다'),
        const SizedBox(height: 12),
        const KoText('날짜를 누르면 그날의 사진과 내용을 볼 수 있습니다.', style: TextStyle(fontSize: 18, height: 1.6, color: AppColors.textSecondary)),
        SizedBox(height: narrow ? 20 : 32),
        if (narrow) ..._list() else _table(),
      ]),
    );
  }

  Widget _count(_Program p) => Text.rich(
        TextSpan(children: [
          TextSpan(text: '계획 ${p.plan}회, '),
          TextSpan(text: '진행 ${p.records.length}회', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
        ]),
        style: const TextStyle(fontSize: 17, height: 1.5, color: AppColors.textSecondary),
      );

  Widget _table() {
    const line = BorderSide(color: AppColors.border);
    Widget month(Widget child) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: child));

    return Column(children: [
      Container(
        padding: const EdgeInsets.only(bottom: 10),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.ink, width: 3))),
        child: Row(children: [
          const SizedBox(width: 220),
          for (final m in _months)
            month(Text('$m월', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        ]),
      ),
      for (final p in _programs)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(border: Border(bottom: line)),
          child: Row(children: [
            SizedBox(
              width: 220,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: const TextStyle(fontSize: 21, height: 1.4, fontWeight: FontWeight.w700)),
                _count(p),
              ]),
            ),
            for (final m in _months)
              month(Column(children: [
                for (final r in p.records)
                  if (r.month == m)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: _DateButton(text: r.short, record: r, program: p, onTap: () => onShow(r), fill: true),
                    ),
              ])),
          ]),
        ),
    ]);
  }

  List<Widget> _list() => [
        for (final p in _programs)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: const TextStyle(fontSize: 22, height: 1.4, fontWeight: FontWeight.w700)),
              _count(p),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final r in p.records) _DateButton(text: r.date, record: r, program: p, onTap: () => onShow(r)),
              ]),
            ]),
          ),
      ];
}

class _DateButton extends StatelessWidget {
  final String text;
  final _Record record;
  final _Program program;
  final VoidCallback onTap;

  /// 표 안에서 칸 폭을 가득 채운다.
  final bool fill;
  const _DateButton({required this.text, required this.record, required this.program, required this.onTap, this.fill = false});

  @override
  Widget build(BuildContext context) => Pressable(
        label: '${record.date} ${record.title} 기록 보기',
        onTap: onTap,
        builder: (_, active) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: fill ? double.infinity : null,
          constraints: const BoxConstraints(minHeight: 44),
          padding: EdgeInsets.symmetric(horizontal: fill ? 4 : 14, vertical: 9),
          color: active ? AppColors.ink : program.color,
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text,
                  style: TextStyle(fontSize: 18, height: 1.4, fontWeight: FontWeight.w700, color: active ? Colors.white : program.ink)),
            ),
          ),
        ),
      );
}

// ───────────────────────── 사업 개요 ─────────────────────────

class _Facts extends StatelessWidget {
  const _Facts();

  static const _rows = [
    ('사업 이름', 'With-us 독거장애인 자립지원 프로그램 (2026년도 장애인단체육성 공모사업)'),
    ('운영 단체', '사단법인 인천장애인능력개발협회'),
    ('재원', '인천광역시 보조금'),
    ('사업 기간', '2026년 3월 3일~12월 31일'),
    ('장소', '법인 교육장과 국내외 관광지'),
    ('모집 인원', '독거장애인 20명, 봉사자 10명'),
    ('참가비', '무료 (해외여행은 일부 본인 부담)'),
    ('참여 대상', '인천에 사는 65세 이상 장애인, 혼자 또는 부부만 사는 장애인, 사회활동이 월 1회 미만인 장애인, 지체·뇌병변 등으로 이동이 어려운 장애인, 혼자 사는 중년 장애인'),
  ];

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return Wrapped(
      top: narrow ? 56 : 96,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeading('사업 개요'),
        SizedBox(height: narrow ? 14 : 22),
        for (final (name, value) in _rows)
          _Pair(narrow: narrow, name: name, value: KoText(value, style: const TextStyle(fontSize: 19, height: 1.6))),
      ]),
    );
  }
}

class _Pair extends StatelessWidget {
  final bool narrow;
  final String name;
  final Widget value;
  const _Pair({required this.narrow, required this.name, required this.value});

  @override
  Widget build(BuildContext context) {
    final label = Text(name, style: const TextStyle(fontSize: 19, height: 1.6, fontWeight: FontWeight.w700));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: narrow
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [label, value])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 220, child: label), Expanded(child: value)]),
    );
  }
}

// ───────────────────────── 회차별 기록 ─────────────────────────

class _ProgramSection extends StatelessWidget {
  final _Program program;
  final Map<_Record, GlobalKey> keys;
  const _ProgramSection({required this.program, required this.keys});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final p = program;
    return Padding(
      padding: EdgeInsets.only(top: narrow ? 56 : 96),
      child: Column(children: [
        ColoredBox(
          color: p.color,
          child: Wrapped(
            top: narrow ? 20 : 28,
            bottom: narrow ? 20 : 28,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SectionHeading('${p.name} ${p.records.length}회', color: p.ink),
                const SizedBox(height: 6),
                KoText(p.lead, style: TextStyle(fontSize: 19, height: 1.6, color: p.ink)),
              ]),
            ),
          ),
        ),
        Wrapped(
          child: Column(children: [
            for (final (i, r) in p.records.indexed) _RecordRow(key: keys[r], record: r, number: i + 1, last: i == p.records.length - 1),
          ]),
        ),
      ]),
    );
  }
}

class _RecordRow extends StatelessWidget {
  final _Record record;
  final int number;
  final bool last;
  const _RecordRow({super.key, required this.record, required this.number, required this.last});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final r = record;
    const sub = TextStyle(fontSize: 18, height: 1.6, color: AppColors.textSecondary);

    final words = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$number회  ${r.date}', style: const TextStyle(fontSize: 19, height: 1.5, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Semantics(
        header: true,
        child: KoText(r.title, style: TextStyle(fontSize: narrow ? 25 : 29, height: 1.35, letterSpacing: -0.6, fontWeight: FontWeight.w700)),
      ),
      const SizedBox(height: 10),
      KoText(r.place, style: sub),
      if (r.people != null) KoText(r.people!, style: sub),
      const SizedBox(height: 12),
      KoText(r.text, style: const TextStyle(fontSize: 18, height: 1.75)),
    ]);
    final photos = Row(children: [
      for (final (i, photo) in r.photos.indexed) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(child: _PhotoButton(photo)),
      ],
    ]);

    return Container(
      padding: EdgeInsets.symmetric(vertical: narrow ? 30 : 40),
      decoration: last ? null : const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: narrow
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              words,
              if (r.photos.isNotEmpty) ...[const SizedBox(height: 18), photos],
            ])
          : r.photos.isEmpty
              ? Align(alignment: Alignment.centerLeft, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: words))
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 5, child: words),
              const SizedBox(width: 48),
              // 사진이 한 장이면 두 장일 때와 같은 크기로 둔다.
              Expanded(
                flex: 7,
                child: r.photos.length == 1
                    ? Row(children: [Expanded(child: photos), const SizedBox(width: 10), const Spacer()])
                    : photos,
              ),
            ]),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  final _Photo photo;
  const _PhotoButton(this.photo);

  @override
  Widget build(BuildContext context) => Pressable(
        label: '${photo.label} 크게 보기',
        onTap: () => showDialog(context: context, builder: (_) => _PhotoDialog(photo)),
        builder: (_, active) => AspectRatio(
          aspectRatio: 4 / 3,
          child: ClipRect(
            child: ColoredBox(
              color: AppColors.divider,
              child: AnimatedScale(
                scale: active ? 1.04 : 1,
                duration: Duration(milliseconds: reduceMotion ? 1 : 260),
                curve: Curves.easeOutCubic,
                child: Image.asset(photo.path, fit: BoxFit.cover, excludeFromSemantics: true),
              ),
            ),
          ),
        ),
      );
}

class _PhotoDialog extends StatelessWidget {
  final _Photo photo;
  const _PhotoDialog(this.photo);

  @override
  Widget build(BuildContext context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AspectRatio(aspectRatio: 4 / 3, child: Image.asset(photo.path, fit: BoxFit.cover, semanticLabel: photo.label)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                child: Row(children: [
                  Expanded(child: KoText(photo.label, style: const TextStyle(fontSize: 18, height: 1.5))),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('닫기', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.blue)),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}

// ───────────────────────── 준비와 소감 ─────────────────────────

class _Preparation extends StatelessWidget {
  const _Preparation();

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    const body = TextStyle(fontSize: 19, height: 1.7);
    final words = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading('사업 준비와 홍보'),
      SizedBox(height: narrow ? 14 : 22),
      _Pair(narrow: true, name: '3월 6일  1차 회의 (4명)', value: const KoText('참여자를 모집할 방법, 홍보 방법, 한 해 일정을 정했습니다.', style: body)),
      _Pair(
          narrow: true,
          name: '3월 13일  2차 회의 (5명)',
          value: const KoText('장애 당사자 두 분도 함께해 리플렛을 확정했습니다. 재료 손질이 어려운 분을 위해 재료 꾸러미를 준비하기로 했습니다.', style: body)),
      const SizedBox(height: 18),
      TextLink('사업 안내 리플렛 보기 (PDF)', onTap: () => openUrl('/withus-leaflet.pdf')),
    ]);
    const photo = _PhotoButton(_Photo('meeting', '사업을 준비하며 회의하는 모습'));

    return Wrapped(
      top: narrow ? 56 : 96,
      child: narrow
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [words, const SizedBox(height: 24), photo])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 7, child: words),
              const SizedBox(width: 48),
              const Expanded(flex: 5, child: photo),
            ]),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review();

  static const _items = [
    ('요리나눔교실', '혼자 사시는 분들이 명절에 제대로 된 음식을 먹게 되어 좋다고 하셨습니다. 내년에도 함께 명절 음식을 만들고 싶다는 말씀이 많았습니다.'),
    ('인천 문화투어', '인천에 40년, 50년을 살면서도 몰랐던 곳을 알게 되었다고 하셨습니다.'),
    ('전국 힐링여행', '집을 떠나는 것부터 부담이었는데, 일정을 몸 상태에 맞추어 주어 불편을 거의 느끼지 못했다고 하셨습니다.'),
    ('해외 문화체험', '장애가 서로 다른 참여자들이 휠체어와 짐을 나누어 맡아 끝까지 함께 다녔습니다. 이런 기회가 더 자주 있으면 좋겠다고 하셨습니다.'),
  ];

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return Wrapped(
      top: narrow ? 56 : 96,
      bottom: narrow ? 64 : 104,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeading('참여자들이 남긴 말씀'),
        SizedBox(height: narrow ? 14 : 22),
        for (final (name, text) in _items)
          _Pair(narrow: narrow, name: name, value: KoText(text, style: const TextStyle(fontSize: 19, height: 1.7))),
      ]),
    );
  }
}
