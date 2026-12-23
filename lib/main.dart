import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'config/admin_config.dart';
import 'models/notice_model.dart';
import 'models/gallery_model.dart';
import 'models/press_release_model.dart';
import 'theme/app_theme.dart';
import 'home/chrome.dart';
import 'home/hero.dart';
import 'home/motion.dart';
import 'home/sections.dart';
import 'home/timetable.dart';
import 'home/video_dialog.dart';
import 'pages/about_page.dart';
import 'pages/donation_page.dart';
import 'pages/gallery_page.dart';
import 'pages/notice_page.dart';
import 'pages/page_parts.dart';
import 'pages/press_page.dart';
import 'pages/withus_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    ),
    _loadFonts(),
  ]);
  runApp(const MyApp());
}

// 글자가 깨져 보이지 않게 글꼴까지 받은 뒤 화면을 띄운다. 그동안은 web/index.html의 #cover가 보인다.
Future<void> _loadFonts() async {
  try {
    await (FontLoader('OnGothic')
          ..addFont(rootBundle.load('assets/fonts/KoddiUDOnGothic-Regular.woff'))
          ..addFont(rootBundle.load('assets/fonts/KoddiUDOnGothic-Bold.woff')))
        .load();
  } catch (e) {
    debugPrint('글꼴 로드 오류: $e');
  }
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '인천장애인능력개발협회 | 장애인평생교육시설 꿈땅, 인천개항', // web/index.html의 제목과 같아야 검색 결과에 그대로 나온다.
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const LandingPage(),
    );
  }
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  // /withus 주소(vercel.json)로 들어오면 공모사업 화면을 바로 연다.
  int _currentPage = Uri.base.queryParameters['p'] == 'withus' ? 6 : 0;
  bool _isLoggedIn = false;
  String _loggedInUser = '';
  List<Notice> _notices = [];
  Notice? _selectedNotice;
  List<Gallery> _galleryItems = [];
  Gallery? _selectedGallery;
  List<PressRelease> _pressReleases = [];
  PressRelease? _selectedPressRelease;
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();
  List<ClassVideo> _videos = [];
  bool _bigText = false;
  final GlobalKey _timetableKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadDataFromSupabase();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final session = supabase.auth.currentSession;
    if (session != null) {
      setState(() { _isLoggedIn = true; _loggedInUser = session.user.email ?? ''; });
    }
  }

  Future<void> _loadDataFromSupabase() async {
    await Future.wait([_loadNotices(), _loadGallery(), _loadPressReleases(), _loadVideos()]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadVideos() async {
    final videos = await ClassVideo.load();
    setState(() => _videos = videos);
  }

  void _call() => launchUrl(Uri.parse('tel:010-9114-5923'));

  void _playVideo(String id, String title) {
    showDialog(context: context, builder: (_) => VideoDialog(id: id, title: title));
  }

  void _scrollToTimetable() {
    final target = _timetableKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, duration: Duration(milliseconds: reduceMotion ? 1 : 900), curve: Curves.easeInOutCubic);
    }
  }

  void _openNotice(Notice n) {
    _selectedNotice = n;
    _navigateTo(7);
  }

  Widget _buildPage() {
    switch (_currentPage) {
      case 1:
        return const AboutPage();
      case 2:
        return NoticePage(notices: _notices, loading: _isLoading, onOpen: _openNotice, onWrite: _isAdmin ? _showWriteNoticeDialog : null);
      case 3:
        return GalleryPage(
          videos: _videos,
          items: _galleryItems,
          onOpen: (g) { _selectedGallery = g; _navigateTo(8); },
          onWrite: _isAdmin ? _showWriteGalleryDialog : null,
        );
      case 4:
        return PressPage(
          releases: _pressReleases,
          loading: _isLoading,
          onOpen: (p) { _selectedPressRelease = p; _navigateTo(9); },
          onWrite: _isAdmin ? _showWritePressReleaseDialog : null,
        );
      case 5:
        return DonationPage(notices: _notices, onCall: _call, onOpen: _openNotice);
      case 6:
        return const WithUsPage();
      case 7:
        final n = _selectedNotice!;
        return ArticleView(
          backLabel: '공지사항 목록', onBack: () => _navigateTo(2),
          title: n.title, date: n.createdAt, author: n.author, content: n.content, fileUrls: n.fileUrls, fileNames: n.fileNames,
          onDelete: _isAdmin ? () => _deleteItem('notices', n.id, () { _navigateTo(2); _loadNotices(); }) : null,
        );
      case 8:
        final g = _selectedGallery!;
        return ArticleView(
          backLabel: '활동갤러리', onBack: () => _navigateTo(3),
          title: g.title, date: g.createdAt, author: g.author, content: g.description ?? '', fileUrls: g.imageUrls,
          onDelete: _isAdmin ? () => _deleteItem('gallery', g.id, () { _navigateTo(3); _loadGallery(); }) : null,
        );
      default:
        final p = _selectedPressRelease!;
        return ArticleView(
          backLabel: '보도자료 목록', onBack: () => _navigateTo(4),
          title: p.title, date: p.createdAt, author: p.author, content: p.content, fileUrls: p.fileUrls, fileNames: p.fileNames,
          onDelete: _isAdmin ? () => _deleteItem('press_releases', p.id, () { _navigateTo(4); _loadPressReleases(); }) : null,
        );
    }
  }

  void _openTrainStory() {
    final matches = _pressReleases.where((p) => p.title.contains('해피트레인'));
    if (matches.isEmpty) return _navigateTo(4);
    _selectedPressRelease = matches.first;
    _navigateTo(9);
  }

  /// 상세 화면에서도 해당 메뉴가 선택된 것으로 표시한다.
  int get _currentMenu => switch (_currentPage) { 7 => 2, 8 => 3, 9 => 4, _ => _currentPage };

  Future<void> _loadNotices() async {
    try {
      final response = await supabase.from('notices').select().order('created_at', ascending: false);
      setState(() => _notices = (response as List).map((n) => Notice.fromJson(n)).toList());
    } catch (e) { debugPrint('공지사항 로드 오류: $e'); }
  }

  Future<void> _loadGallery() async {
    try {
      final response = await supabase.from('gallery').select().order('created_at', ascending: false);
      setState(() => _galleryItems = (response as List).map((g) => Gallery.fromJson(g)).toList());
    } catch (e) { debugPrint('갤러리 로드 오류: $e'); }
  }

  Future<void> _loadPressReleases() async {
    try {
      final response = await supabase.from('press_releases').select().order('created_at', ascending: false);
      setState(() => _pressReleases = (response as List).map((p) => PressRelease.fromJson(p)).toList());
    } catch (e) { debugPrint('보도자료 로드 오류: $e'); }
  }

  bool get _isAdmin => AdminConfig.isAdmin(_loggedInUser);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _navigateTo(int page) {
    setState(() { _currentPage = page; });
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: _bigText ? media.copyWith(textScaler: const TextScaler.linear(1.25)) : media,
      child: Scaffold(
      body: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  SiteHeader(
                    current: _currentMenu,
                    onNavigate: _navigateTo,
                    bigText: _bigText,
                    onToggleText: () => setState(() => _bigText = !_bigText),
                  ),
                  if (_currentPage == 0) ...[
                    HomeHero(
                      onCall: _call,
                      onTimetable: _scrollToTimetable,
                      onIntroVideo: () => _playVideo('Ff21gFHq1GI', '협회 소개 영상'),
                    ),
                    ColoredBox(color: Colors.white, child: Column(children: [
                      TimetableSection(key: _timetableKey, onMore: () => _navigateTo(1)),
                      if (_videos.isNotEmpty) VideosSection(videos: _videos, onPlay: _playVideo, onOpen: openUrl),
                      TrainSection(
                        onRead: _openTrainStory,
                        onWatch: () => _playVideo('W_5fM0122Is', '희망내일(Rail) 해피트레인'),
                      ),
                      NoticesSection(
                        notices: _notices,
                        loading: _isLoading,
                        onOpen: _openNotice,
                        onAll: () => _navigateTo(2),
                      ),
                      VisitSection(
                        onCall: _call,
                        onMap: () => openUrl('https://map.naver.com/p/search/${Uri.encodeComponent('인천 제물포구 월미문화로 95')}'),
                      ),
                    ])),
                  ] else
                    KeyedSubtree(key: ValueKey(_currentPage), child: _buildPage()),
                  SiteFooter(
                    user: _isLoggedIn ? _loggedInUser : null,
                    onLogin: _showLoginDialog,
                    onSignup: _showSignupDialog,
                    onLogout: () async {
                      await supabase.auth.signOut();
                      setState(() { _isLoggedIn = false; _loggedInUser = ''; });
                    },
                    onBlog: () => openUrl('https://blog.naver.com/icaofd'),
                    onPage: (path) => launchUrl(Uri.base.resolve(path), webOnlyWindowName: '_self'),
                    onTaxOffice: () => openUrl('https://www.nts.go.kr/'),
                  ),
                ],
              ),
            ),
      ),
    );
  }

  Color _getCategoryColor(String c) {
    switch (c) { case '공지': return AppColors.categoryNotice; case '교육': return AppColors.categoryEducation; case '행사': return AppColors.categoryEvent; default: return AppColors.textMuted; }
  }

  // ═══════════════════════════════════════════
  //  DELETE HELPER
  // ═══════════════════════════════════════════
  Future<void> _deleteItem(String table, String id, VoidCallback onSuccess) async {
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('삭제 확인'), content: const Text('정말 삭제하시겠습니까?'), actions: [
      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
      TextButton(onPressed: () => Navigator.pop(ctx, true), style: TextButton.styleFrom(foregroundColor: AppColors.error), child: const Text('삭제')),
    ]));
    if (confirmed == true) {
      try {
        await supabase.from(table).delete().eq('id', id);
        if (mounted) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('삭제되었습니다.'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); onSuccess(); }
      } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('삭제 실패: $e'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }
    }
  }

  // ═══════════════════════════════════════════
  //  DIALOGS
  // ═══════════════════════════════════════════
  void _showLoginDialog() {
    final ec = TextEditingController(); final pc = TextEditingController(); bool loading = false;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(width: 400, padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: LinearGradient(colors: [AppColors.secondary, AppColors.secondaryDark]), shape: BoxShape.circle, boxShadow: AppShadows.glow(AppColors.secondary)), child: const Icon(Icons.lock, color: Colors.white, size: 28)),
        const SizedBox(height: 20), const Text('로그인', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const SizedBox(height: 24),
        _dlgField(ec, '이메일', Icons.email, false), const SizedBox(height: 12),
        _dlgField(pc, '비밀번호', Icons.lock, true, onSubmit: () async { await _handleLogin(ec.text, pc.text, ctx, ss, (v) { loading = v; }); }),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('계정이 없으신가요? ', style: TextStyle(fontSize: 13, color: AppColors.textMuted)), TextButton(onPressed: () { Navigator.of(ctx).pop(); _showSignupDialog(); }, child: const Text('회원가입', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.secondary)))]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.of(ctx).pop(), style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), side: const BorderSide(color: AppColors.border)), child: const Text('취소', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)))),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(onPressed: loading ? null : () async { await _handleLogin(ec.text, pc.text, ctx, ss, (v) { ss(() { loading = v; }); }); },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
            child: loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('로그인', style: TextStyle(fontWeight: FontWeight.w700)))),
        ]),
      ])))));
  }

  void _showSignupDialog() {
    final ec = TextEditingController(); final pc = TextEditingController(); final cc = TextEditingController(); bool loading = false;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(width: 400, padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: LinearGradient(colors: [AppColors.secondary, AppColors.secondaryDark]), shape: BoxShape.circle, boxShadow: AppShadows.glow(AppColors.secondary)), child: const Icon(Icons.person_add, color: Colors.white, size: 28)),
        const SizedBox(height: 20), const Text('회원가입', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const SizedBox(height: 24),
        _dlgField(ec, '이메일', Icons.email, false), const SizedBox(height: 12),
        _dlgField(pc, '비밀번호 (최소 6자)', Icons.lock, true), const SizedBox(height: 12),
        _dlgField(cc, '비밀번호 확인', Icons.lock_outline, true),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('이미 계정이 있으신가요? ', style: TextStyle(fontSize: 13, color: AppColors.textMuted)), TextButton(onPressed: () { Navigator.of(ctx).pop(); _showLoginDialog(); }, child: const Text('로그인', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.secondary)))]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.of(ctx).pop(), style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), side: const BorderSide(color: AppColors.border)), child: const Text('취소', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)))),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(onPressed: loading ? null : () async { await _handleSignup(ec.text, pc.text, cc.text, ctx, ss, (v) { ss(() { loading = v; }); }); },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
            child: loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('가입하기', style: TextStyle(fontWeight: FontWeight.w700)))),
        ]),
      ])))));
  }

  void _showWriteNoticeDialog() {
    final tc = TextEditingController(); final cc = TextEditingController(); final nc = TextEditingController(text: '관리자');
    String cat = '공지'; List<PlatformFile> files = [];
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(width: 540, padding: const EdgeInsets.all(32), child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: LinearGradient(colors: [AppColors.secondary, AppColors.secondaryDark]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.edit, color: Colors.white, size: 20)), const SizedBox(width: 12), const Text('공지사항 작성', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))]),
        const SizedBox(height: 24),
        const Text('분류', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)), const SizedBox(height: 8),
        Row(children: ['공지', '교육', '행사'].map((c) { final sel = c == cat; return Padding(padding: const EdgeInsets.only(right: 8), child: InkWell(onTap: () => ss(() => cat = c), child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: sel ? _getCategoryColor(c) : _getCategoryColor(c).withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: _getCategoryColor(c))), child: Text(c, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: sel ? Colors.white : _getCategoryColor(c)))))); }).toList()),
        const SizedBox(height: 16), _dlgField(nc, '작성자 닉네임', Icons.person, false), const SizedBox(height: 12), _dlgField(tc, '제목', Icons.title, false), const SizedBox(height: 12),
        TextField(controller: cc, maxLines: 8, decoration: InputDecoration(labelText: '내용', alignLabelWithHint: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.secondary, width: 2)))),
        const SizedBox(height: 16),
        Row(children: [const Text('파일 첨부', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), const SizedBox(width: 6), Text('(최대 5개)', style: TextStyle(fontSize: 11, color: AppColors.textMuted))]),
        const SizedBox(height: 8),
        InkWell(onTap: () async { final r = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.any); if (r != null) ss(() { if (files.length + r.files.length <= 5) files.addAll(r.files); }); },
          child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.cloud_upload_outlined, color: AppColors.secondary, size: 20), SizedBox(width: 8), Text('파일 선택', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.secondary))]))),
        ...files.asMap().entries.map((e) => Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
          child: Row(children: [Icon(_getFileIcon(e.value.extension ?? ''), size: 16, color: AppColors.secondary), const SizedBox(width: 6), Expanded(child: Text(e.value.name, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)), Text(_formatFileSize(e.value.size), style: const TextStyle(fontSize: 11, color: AppColors.textMuted)), const SizedBox(width: 6), InkWell(onTap: () => ss(() => files.removeAt(e.key)), child: const Icon(Icons.close, size: 16, color: AppColors.error))]))),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.of(ctx).pop(), style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), side: const BorderSide(color: AppColors.border)), child: const Text('취소', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)))),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(onPressed: () async {
            if (tc.text.isEmpty || cc.text.isEmpty) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('제목과 내용을 입력해주세요.'), backgroundColor: AppColors.error)); return; }
            try {
              final user = supabase.auth.currentUser; if (user == null) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('로그인이 필요합니다.'), backgroundColor: AppColors.error)); return; }
              List<String> urls = [], names = [];
              for (var f in files) { try { if (f.bytes == null) continue; final ts = DateTime.now().millisecondsSinceEpoch; final safe = f.name.replaceAll(RegExp(r'[^\w\s\.-]'), '').replaceAll(RegExp(r'\s+'), '_'); final p = '${user.id}/$ts-$safe'; await supabase.storage.from('notice-files').uploadBinary(p, f.bytes!); urls.add(supabase.storage.from('notice-files').getPublicUrl(p)); names.add(f.name); } catch (_) {} }
              final resp = await supabase.from('notices').insert({'title': tc.text, 'content': cc.text, 'author': nc.text.isNotEmpty ? nc.text : '관리자', 'author_id': user.id, 'category': cat, 'views': 0, 'is_new': true, 'file_urls': urls, 'file_names': names}).select();
              if (resp.isNotEmpty) { setState(() => _notices.insert(0, Notice.fromJson(resp.first))); Navigator.of(ctx).pop(); ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: const Text('공지사항이 등록되었습니다.'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }
            } catch (e) { ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('등록 실패: $e'), backgroundColor: AppColors.error)); }
          }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
            child: const Text('등록', style: TextStyle(fontWeight: FontWeight.w700)))),
        ]),
      ]))))));
  }

  void _showWriteGalleryDialog() {
    final tc = TextEditingController(); final dc = TextEditingController();
    List<PlatformFile> images = [];
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(width: 540, padding: const EdgeInsets.all(32), child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: LinearGradient(colors: [AppColors.orange, AppColors.orange.withOpacity(0.7)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.add_photo_alternate, color: Colors.white, size: 20)), const SizedBox(width: 12), const Text('갤러리 등록', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))]),
        const SizedBox(height: 24),
        _dlgField(tc, '제목', Icons.title, false), const SizedBox(height: 12),
        TextField(controller: dc, maxLines: 4, decoration: InputDecoration(labelText: '설명 (선택)', alignLabelWithHint: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.secondary, width: 2)))),
        const SizedBox(height: 16),
        const Text('이미지 첨부', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), const SizedBox(height: 8),
        InkWell(onTap: () async { final r = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.image); if (r != null) ss(() { if (images.length + r.files.length <= 10) images.addAll(r.files); }); },
          child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.image_outlined, color: AppColors.secondary, size: 20), SizedBox(width: 8), Text('이미지 선택 (최대 10장)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.secondary))]))),
        if (images.isNotEmpty) ...[const SizedBox(height: 8), Wrap(spacing: 6, runSpacing: 6, children: images.asMap().entries.map((e) => Chip(label: Text(e.value.name, style: const TextStyle(fontSize: 11)), deleteIcon: const Icon(Icons.close, size: 14), onDeleted: () => ss(() => images.removeAt(e.key)))).toList())],
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.of(ctx).pop(), style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), side: const BorderSide(color: AppColors.border)), child: const Text('취소', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)))),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(onPressed: () async {
            if (tc.text.isEmpty) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('제목을 입력해주세요.'), backgroundColor: AppColors.error)); return; }
            if (images.isEmpty) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('이미지를 1장 이상 첨부해주세요.'), backgroundColor: AppColors.error)); return; }
            try {
              final user = supabase.auth.currentUser; if (user == null) return;
              List<String> urls = [];
              for (var f in images) { try { if (f.bytes == null) continue; final ts = DateTime.now().millisecondsSinceEpoch; final safe = f.name.replaceAll(RegExp(r'[^\w\s\.-]'), '').replaceAll(RegExp(r'\s+'), '_'); final p = '${user.id}/$ts-$safe'; await supabase.storage.from('gallery-images').uploadBinary(p, f.bytes!); urls.add(supabase.storage.from('gallery-images').getPublicUrl(p)); } catch (_) {} }
              final resp = await supabase.from('gallery').insert({'title': tc.text, 'description': dc.text, 'author': '관리자', 'author_id': user.id, 'image_urls': urls}).select();
              if (resp.isNotEmpty) { setState(() => _galleryItems.insert(0, Gallery.fromJson(resp.first))); Navigator.of(ctx).pop(); ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: const Text('갤러리가 등록되었습니다.'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }
            } catch (e) { ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('등록 실패: $e'), backgroundColor: AppColors.error)); }
          }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
            child: const Text('등록', style: TextStyle(fontWeight: FontWeight.w700)))),
        ]),
      ]))))));
  }

  void _showWritePressReleaseDialog() {
    final tc = TextEditingController(); final cc = TextEditingController();
    List<PlatformFile> files = [];
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(width: 540, padding: const EdgeInsets.all(32), child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: LinearGradient(colors: [AppColors.accent, AppColors.accent.withOpacity(0.7)]), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.newspaper, color: Colors.white, size: 20)), const SizedBox(width: 12), const Text('보도자료 작성', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))]),
        const SizedBox(height: 24),
        _dlgField(tc, '제목', Icons.title, false), const SizedBox(height: 12),
        TextField(controller: cc, maxLines: 8, decoration: InputDecoration(labelText: '내용', alignLabelWithHint: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.secondary, width: 2)))),
        const SizedBox(height: 16),
        Row(children: [const Text('파일 첨부', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), const SizedBox(width: 6), Text('(선택, 최대 5개)', style: TextStyle(fontSize: 11, color: AppColors.textMuted))]),
        const SizedBox(height: 8),
        InkWell(onTap: () async { final r = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.any); if (r != null) ss(() { if (files.length + r.files.length <= 5) files.addAll(r.files); }); },
          child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.cloud_upload_outlined, color: AppColors.secondary, size: 20), SizedBox(width: 8), Text('파일 선택', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.secondary))]))),
        ...files.asMap().entries.map((e) => Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
          child: Row(children: [Icon(_getFileIcon(e.value.extension ?? ''), size: 16, color: AppColors.secondary), const SizedBox(width: 6), Expanded(child: Text(e.value.name, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)), Text(_formatFileSize(e.value.size), style: const TextStyle(fontSize: 11, color: AppColors.textMuted)), const SizedBox(width: 6), InkWell(onTap: () => ss(() => files.removeAt(e.key)), child: const Icon(Icons.close, size: 16, color: AppColors.error))]))),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.of(ctx).pop(), style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), side: const BorderSide(color: AppColors.border)), child: const Text('취소', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)))),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(onPressed: () async {
            if (tc.text.isEmpty || cc.text.isEmpty) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('제목과 내용을 입력해주세요.'), backgroundColor: AppColors.error)); return; }
            try {
              final user = supabase.auth.currentUser; if (user == null) return;
              List<String> urls = [], names = [];
              for (var f in files) { try { if (f.bytes == null) continue; final ts = DateTime.now().millisecondsSinceEpoch; final safe = f.name.replaceAll(RegExp(r'[^\w\s\.-]'), '').replaceAll(RegExp(r'\s+'), '_'); final p = '${user.id}/$ts-$safe'; await supabase.storage.from('press-files').uploadBinary(p, f.bytes!); urls.add(supabase.storage.from('press-files').getPublicUrl(p)); names.add(f.name); } catch (_) {} }
              final resp = await supabase.from('press_releases').insert({'title': tc.text, 'content': cc.text, 'author': '관리자', 'author_id': user.id, 'file_urls': urls, 'file_names': names}).select();
              if (resp.isNotEmpty) { setState(() => _pressReleases.insert(0, PressRelease.fromJson(resp.first))); Navigator.of(ctx).pop(); ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: const Text('보도자료가 등록되었습니다.'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }
            } catch (e) { ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('등록 실패: $e'), backgroundColor: AppColors.error)); }
          }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
            child: const Text('등록', style: TextStyle(fontWeight: FontWeight.w700)))),
        ]),
      ]))))));
  }

  Widget _dlgField(TextEditingController c, String label, IconData icon, bool obscure, {VoidCallback? onSubmit}) {
    return TextField(controller: c, obscureText: obscure, keyboardType: obscure ? null : TextInputType.emailAddress, onSubmitted: onSubmit != null ? (_) => onSubmit() : null,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: AppColors.secondary, size: 20), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.secondary, width: 2)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)));
  }

  Future<void> _handleLogin(String email, String pw, BuildContext ctx, StateSetter ss, Function(bool) setL) async {
    if (email.isEmpty || pw.isEmpty) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('이메일과 비밀번호를 입력해주세요.'), backgroundColor: AppColors.error)); return; }
    setL(true);
    try {
      final r = await supabase.auth.signInWithPassword(email: email, password: pw);
      if (r.user != null) { setState(() { _isLoggedIn = true; _loggedInUser = r.user!.email ?? ''; }); Navigator.of(ctx).pop(); ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('환영합니다, ${r.user!.email}님!'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }
    } on AuthException catch (e) { ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('로그인 실패: ${e.message}'), backgroundColor: AppColors.error));
    } catch (e) { ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('오류: $e'), backgroundColor: AppColors.error));
    } finally { setL(false); }
  }

  Future<void> _handleSignup(String email, String pw, String confirm, BuildContext ctx, StateSetter ss, Function(bool) setL) async {
    if (email.isEmpty || pw.isEmpty || confirm.isEmpty) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('모든 필드를 입력해주세요.'), backgroundColor: AppColors.error)); return; }
    if (pw != confirm) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('비밀번호가 일치하지 않습니다.'), backgroundColor: AppColors.error)); return; }
    if (pw.length < 6) { ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('비밀번호는 최소 6자 이상이어야 합니다.'), backgroundColor: AppColors.error)); return; }
    setL(true);
    try {
      final r = await supabase.auth.signUp(email: email, password: pw);
      if (r.user != null) { Navigator.of(ctx).pop(); ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('회원가입 완료! 로그인해주세요.'), backgroundColor: AppColors.success, duration: Duration(seconds: 3))); Future.delayed(const Duration(milliseconds: 500), _showLoginDialog); }
    } on AuthException catch (e) { ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('회원가입 실패: ${e.message}'), backgroundColor: AppColors.error));
    } catch (e) { ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('오류: $e'), backgroundColor: AppColors.error));
    } finally { setL(false); }
  }

  // ═══════════════════════════════════════════
  //  UTILITY
  // ═══════════════════════════════════════════
  IconData _getFileIcon(String ext) {
    switch (ext.toLowerCase()) { case 'pdf': return Icons.picture_as_pdf; case 'doc': case 'docx': return Icons.description; case 'xls': case 'xlsx': return Icons.table_chart; case 'jpg': case 'jpeg': case 'png': case 'gif': return Icons.image; case 'zip': case 'rar': return Icons.folder_zip; default: return Icons.insert_drive_file; }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
