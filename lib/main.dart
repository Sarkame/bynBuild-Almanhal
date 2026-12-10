import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

// ───────────────────────── الألوان ─────────────────────────
const navy = Color(0xFF0A1F6E);
const blue = Color(0xFF1E6FE0);
const gold = Color(0xFFF2B705);

const whatsappNumber = '251925399360';
const whatsappDisplay = '+251 92 539 9360';

// ───────────────────────── البيانات ─────────────────────────
class Cat {
  final String id, name;
  final IconData icon;
  const Cat(this.id, this.name, this.icon);
}

class Book {
  final String id, title, author, file, cat;
  const Book(this.id, this.title, this.author, this.file, this.cat);
  String get asset => 'assets/books/$file';
}

const cats = [Cat('aqeeda', 'العقيدة', Icons.mosque)];

const books = [
  Book('iman_masail', 'مجموع مسائل الإيمان', 'محمود نور عثمان', 'b01.pdf', 'aqeeda'),
  Book('usul_thalatha', 'الأصول الثلاثة', 'محمد بن عبد الوهاب', 'b02.pdf', 'aqeeda'),
  Book('kashf_shubuhat', 'كشف الشبهات', 'محمد بن عبد الوهاب', 'b03.pdf', 'aqeeda'),
  Book('wajibat', 'الواجبات المتحتمات المعرفة على كل مسلم ومسلمة', 'محمد بن عبد الوهاب', 'b04.pdf', 'aqeeda'),
  Book('bayan_itiqad', 'بيان اعتقاد أهل السنة والجماعة', '', 'b05.pdf', 'aqeeda'),
  Book('tajammu', 'التجمع البشري', '', 'b06.pdf', 'aqeeda'),
  Book('iman_aghla', 'الإيمان أغلى من الحياة', '', 'b07.pdf', 'aqeeda'),
  Book('manhaj_haraka', 'دروس في منهج الحركة الإسلامية', '', 'b08.pdf', 'aqeeda'),
  Book('hukm_la_ilaha', 'حكم من قال لا إله إلا الله', '', 'b09.pdf', 'aqeeda'),
  Book('duroos_tawheed', 'دروس في التوحيد', '', 'b10.pdf', 'aqeeda'),
];

Book? bookById(String? id) {
  for (final b in books) {
    if (b.id == id) return b;
  }
  return null;
}

String catName(String id) => cats.firstWhere((c) => c.id == id).name;

String countText(int n) {
  if (n == 1) return 'كتاب واحد';
  if (n == 2) return 'كتابان';
  if (n <= 10) return '$n كتب';
  return '$n كتاباً';
}

String norm(String s) => s
    .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[إأآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .toLowerCase()
    .trim();

// ───────────────────────── الحالة ─────────────────────────
class AppState extends ChangeNotifier {
  SharedPreferences? _p;
  ThemeMode themeMode = ThemeMode.light;
  bool horizontal = false, singlePage = false, night = false, resume = true;
  List<String> favs = [];
  String? lastBook;

  Future<void> init() async {
    final p = _p = await SharedPreferences.getInstance();
    themeMode = ThemeMode.values[(p.getInt('theme') ?? 1).clamp(0, 2)];
    horizontal = p.getBool('horizontal') ?? false;
    singlePage = p.getBool('single') ?? false;
    night = p.getBool('night') ?? false;
    resume = p.getBool('resume') ?? true;
    lastBook = p.getString('last');
    favs = (p.getStringList('favs') ?? []).where((i) => bookById(i) != null).toList();
  }

  int page(String id) => _p?.getInt('pg_$id') ?? 1;
  void setPage(String id, int n) => _p?.setInt('pg_$id', n);

  void refresh() => notifyListeners();

  void setLast(String id) {
    lastBook = id;
    _p?.setString('last', id);
    notifyListeners();
  }

  void setTheme(ThemeMode m) {
    themeMode = m;
    _p?.setInt('theme', m.index);
    notifyListeners();
  }

  void setFlag(String key, bool v) {
    switch (key) {
      case 'horizontal':
        horizontal = v;
        break;
      case 'single':
        singlePage = v;
        break;
      case 'night':
        night = v;
        break;
      case 'resume':
        resume = v;
        break;
    }
    _p?.setBool(key, v);
    notifyListeners();
  }

  void toggleFav(String id) {
    favs.contains(id) ? favs.remove(id) : favs.add(id);
    _p?.setStringList('favs', favs);
    notifyListeners();
  }

  void clearFavs() {
    favs = [];
    _p?.setStringList('favs', favs);
    notifyListeners();
  }

  void clearProgress() {
    final p = _p;
    if (p != null) {
      for (final k in p.getKeys().where((k) => k.startsWith('pg_')).toList()) {
        p.remove(k);
      }
      p.remove('last');
    }
    lastBook = null;
    notifyListeners();
  }
}

final app = AppState();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.init();
  runApp(const App());
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: blue,
    brightness: b,
    primary: dark ? const Color(0xFF9DBBFF) : navy,
    onPrimary: dark ? const Color(0xFF002A78) : Colors.white,
    secondary: gold,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF0B1020) : const Color(0xFFF3F6FF),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF111A3A) : navy,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      indicatorColor: Color(0x55F2B705),
      labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => MaterialApp(
          title: 'مكتبة المنهل الإسلامية',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: app.themeMode,
          home: const Shell(),
        ),
      );
}

// ───────────────────────── عناصر مشتركة ─────────────────────────
RoundedRectangleBorder cardShape(BuildContext c) => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: Theme.of(c).colorScheme.outlineVariant),
    );

Future<void> openBook(BuildContext context, Book b) async {
  await Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderPage(b)));
  app.refresh();
}

class Cover extends StatelessWidget {
  const Cover({super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 46,
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [navy, blue],
          ),
        ),
        child: const Icon(Icons.menu_book_rounded, color: gold, size: 26),
      );
}

class BookTile extends StatelessWidget {
  final Book b;
  const BookTile(this.b, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final fav = app.favs.contains(b.id);
          final pg = app.page(b.id);
          final sub = [
            if (b.author.isNotEmpty) b.author,
            if (pg > 1) 'وصلت إلى صفحة $pg',
          ].join(' • ');
          return Card(
            elevation: 0,
            margin: const EdgeInsets.symmetric(vertical: 5),
            shape: cardShape(context),
            child: ListTile(
              onTap: () => openBook(context, b),
              contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 4, top: 6, bottom: 6),
              leading: const Cover(),
              title: Text(b.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: sub.isEmpty ? null : Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                tooltip: fav ? 'إزالة من المحفوظات' : 'حفظ الكتاب',
                icon: Icon(fav ? Icons.bookmark : Icons.bookmark_border, color: fav ? gold : null),
                onPressed: () => app.toggleFav(b.id),
              ),
            ),
          );
        },
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState(this.icon, this.text, {super.key});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.outline, fontSize: 15)),
          ]),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
        child: Text(text, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
      );
}

// ───────────────────────── الهيكل ─────────────────────────
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onSearch: () => setState(() => _i = 1)),
      const SearchPage(),
      const SettingsPage(),
      const AboutPage(),
      const ContactPage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'البحث'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'الإعدادات'),
          NavigationDestination(icon: Icon(Icons.info_outline), selectedIcon: Icon(Icons.info_rounded), label: 'من نحن'),
          NavigationDestination(icon: Icon(Icons.support_agent_outlined), selectedIcon: Icon(Icons.support_agent), label: 'تواصل'),
        ],
      ),
    );
  }
}

// ───────────────────────── الرئيسية ─────────────────────────
class HomePage extends StatelessWidget {
  final VoidCallback onSearch;
  const HomePage({super.key, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final last = bookById(app.lastBook);
          final favBooks = app.favs.map(bookById).whereType<Book>().toList();
          return ListView(padding: EdgeInsets.zero, children: [
            Container(
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 18, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [navy, Color(0xFF1A47B8)]),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(children: [
                Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset('assets/logo.png', width: 66, height: 66),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('مكتبة المنهل الإسلامية', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('كتبك الشرعية بين يديك، دون حاجة للإنترنت', style: TextStyle(color: Color(0xFFD6E2FF), fontSize: 13)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 18),
                InkWell(
                  onTap: onSearch,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: const Row(children: [
                      Icon(Icons.search_rounded, color: navy),
                      SizedBox(width: 10),
                      Text('ابحث عن كتاب...', style: TextStyle(color: Color(0xFF6B7488), fontSize: 15)),
                    ]),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (last != null) ...[
                  const SectionTitle('تابع القراءة'),
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: cardShape(context),
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: ListTile(
                      onTap: () => openBook(context, last),
                      leading: const Cover(),
                      title: Text(last.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(app.page(last.id) > 1 ? 'صفحة ${app.page(last.id)}' : 'ابدأ القراءة'),
                      trailing: const Icon(Icons.play_circle_fill_rounded, size: 34, color: gold),
                    ),
                  ),
                ],
                const SectionTitle('الأقسام'),
                for (final c in cats)
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: cardShape(context),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryPage(c))),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(16)),
                            child: Icon(c.icon, color: gold, size: 30),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(c.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(countText(books.where((b) => b.cat == c.id).length)),
                            ]),
                          ),
                          const Icon(Icons.chevron_left_rounded),
                        ]),
                      ),
                    ),
                  ),
                if (favBooks.isNotEmpty) ...[
                  const SectionTitle('الكتب المحفوظة'),
                  for (final b in favBooks) BookTile(b),
                ],
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

class CategoryPage extends StatelessWidget {
  final Cat cat;
  const CategoryPage(this.cat, {super.key});
  @override
  Widget build(BuildContext context) {
    final list = books.where((b) => b.cat == cat.id).toList();
    return Scaffold(
      appBar: AppBar(title: Text(cat.name)),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [for (final b in list) BookTile(b)],
      ),
    );
  }
}

// ───────────────────────── البحث ─────────────────────────
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _c = TextEditingController();
  String _q = '';

  List<Book> get _results {
    final t = norm(_q).split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (t.isEmpty) return books;
    return books.where((b) {
      final h = norm('${b.title} ${b.author} ${catName(b.cat)}');
      return t.every(h.contains);
    }).toList();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = _results;
    return Scaffold(
      appBar: AppBar(title: const Text('البحث في المكتبة')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
          child: TextField(
            controller: _c,
            onChanged: (v) => setState(() => _q = v),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'اسم الكتاب أو المؤلف أو القسم',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _q.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _c.clear();
                        setState(() => _q = '');
                      },
                    ),
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(_q.trim().isEmpty ? 'كل الكتب (${res.length})' : 'نتائج البحث: ${res.length}', style: TextStyle(color: Theme.of(context).colorScheme.outline)),
          ),
        ),
        Expanded(
          child: res.isEmpty
              ? const EmptyState(Icons.search_off_rounded, 'لا توجد كتب مطابقة لبحثك')
              : ListView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 14), children: [for (final b in res) BookTile(b)]),
        ),
      ]),
    );
  }
}

// ───────────────────────── القارئ ─────────────────────────
const _identity = ColorFilter.matrix(<double>[1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0]);
const _invert = ColorFilter.matrix(<double>[-1, 0, 0, 0, 255, 0, -1, 0, 0, 255, 0, 0, -1, 0, 255, 0, 0, 0, 1, 0]);

class ReaderPage extends StatefulWidget {
  final Book book;
  const ReaderPage(this.book, {super.key});
  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final _c = PdfViewerController();
  final _tc = TextEditingController();
  PdfTextSearchResult? _res;
  bool _search = false, _ready = false;
  int _pages = 0, _page = 1;
  String? _err;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => app.setLast(widget.book.id));
  }

  @override
  void dispose() {
    _res?.removeListener(_tick);
    _tc.dispose();
    super.dispose();
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  void _doSearch(String q) {
    q = q.trim();
    if (q.isEmpty) return;
    _res?.removeListener(_tick);
    _res?.clear();
    final r = _c.searchText(q);
    r.addListener(_tick);
    setState(() => _res = r);
  }

  void _closeSearch() {
    _res?.removeListener(_tick);
    _res?.clear();
    _tc.clear();
    setState(() {
      _res = null;
      _search = false;
    });
  }

  Future<void> _goto() async {
    final t = TextEditingController();
    final n = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('الانتقال إلى صفحة'),
        content: TextField(
          controller: t,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: '1 - $_pages'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, int.tryParse(t.text.trim())), child: const Text('انتقال')),
        ],
      ),
    );
    t.dispose();
    if (n != null && n >= 1 && n <= _pages) _c.jumpToPage(n);
  }

  Widget _bottom() {
    final r = _res;
    final cs = Theme.of(context).colorScheme;
    Widget content;
    if (_search && r != null) {
      final String status;
      if (!r.isSearchCompleted) {
        status = 'جارٍ البحث...';
      } else if (!r.hasResult) {
        status = 'لا توجد نتائج';
      } else {
        status = 'النتيجة ${r.currentInstanceIndex} من ${r.totalInstanceCount}';
      }
      content = Row(children: [
        const SizedBox(width: 16),
        Expanded(child: Text(status, style: const TextStyle(fontWeight: FontWeight.w600))),
        IconButton(icon: const Icon(Icons.keyboard_arrow_up_rounded), onPressed: r.hasResult ? r.previousInstance : null),
        IconButton(icon: const Icon(Icons.keyboard_arrow_down_rounded), onPressed: r.hasResult ? r.nextInstance : null),
      ]);
    } else {
      content = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(icon: const Icon(Icons.navigate_before_rounded), onPressed: _ready ? _c.previousPage : null),
        Text(_ready ? 'صفحة $_page من $_pages' : '...', style: const TextStyle(fontWeight: FontWeight.w600)),
        IconButton(icon: const Icon(Icons.navigate_next_rounded), onPressed: _ready ? _c.nextPage : null),
      ]);
    }
    return Material(
      color: cs.surface,
      elevation: 6,
      child: SafeArea(top: false, child: SizedBox(height: 50, child: content)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.book;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final fav = app.favs.contains(b.id);
        return Scaffold(
          appBar: AppBar(
            title: _search
                ? TextField(
                    controller: _tc,
                    autofocus: true,
                    cursorColor: Colors.white,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(hintText: 'بحث داخل الكتاب...', hintStyle: TextStyle(color: Colors.white60), border: InputBorder.none),
                    onSubmitted: _doSearch,
                  )
                : Text(b.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17)),
            actions: _search
                ? [IconButton(icon: const Icon(Icons.close_rounded), onPressed: _closeSearch)]
                : [
                    IconButton(tooltip: 'بحث', icon: const Icon(Icons.search_rounded), onPressed: _ready ? () => setState(() => _search = true) : null),
                    IconButton(tooltip: 'انتقال لصفحة', icon: const Icon(Icons.pin_outlined), onPressed: _ready ? _goto : null),
                    IconButton(
                      tooltip: 'الوضع الليلي',
                      icon: Icon(app.night ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                      onPressed: () => app.setFlag('night', !app.night),
                    ),
                    IconButton(
                      tooltip: 'حفظ',
                      icon: Icon(fav ? Icons.bookmark : Icons.bookmark_border, color: fav ? gold : null),
                      onPressed: () => app.toggleFav(b.id),
                    ),
                  ],
          ),
          body: Stack(children: [
            ColorFiltered(
              colorFilter: app.night ? _invert : _identity,
              child: SfPdfViewer.asset(
                b.asset,
                controller: _c,
                canShowScrollHead: true,
                enableDoubleTapZooming: true,
                pageSpacing: 4,
                pageLayoutMode: app.singlePage ? PdfPageLayoutMode.single : PdfPageLayoutMode.continuous,
                scrollDirection: app.horizontal ? PdfScrollDirection.horizontal : PdfScrollDirection.vertical,
                onDocumentLoaded: (d) {
                  final saved = app.page(b.id);
                  setState(() {
                    _pages = d.document.pages.count;
                    _ready = true;
                  });
                  if (app.resume && saved > 1 && saved <= _pages) _c.jumpToPage(saved);
                },
                onDocumentLoadFailed: (d) => setState(() => _err = 'تعذّر فتح الكتاب'),
                onPageChanged: (d) {
                  app.setPage(b.id, d.newPageNumber);
                  setState(() => _page = d.newPageNumber);
                },
              ),
            ),
            if (!_ready && _err == null) const Center(child: CircularProgressIndicator()),
            if (_err != null) EmptyState(Icons.error_outline_rounded, _err!),
          ]),
          bottomNavigationBar: _bottom(),
        );
      },
    );
  }
}

// ───────────────────────── الإعدادات ─────────────────────────
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _confirm(BuildContext context, String title, String body, VoidCallback onYes) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('تأكيد')),
        ],
      ),
    );
    if (ok == true) onYes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => ListView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 24), children: [
          const SectionTitle('المظهر'),
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: cardShape(context),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('داكن')),
                    ButtonSegment(value: ThemeMode.system, label: Text('النظام')),
                  ],
                  selected: {app.themeMode},
                  onSelectionChanged: (s) => app.setTheme(s.first),
                ),
              ),
            ),
          ),
          const SectionTitle('القراءة'),
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: cardShape(context),
            child: Column(children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('الوضع الليلي للقراءة'),
                subtitle: const Text('عكس ألوان الصفحات لراحة العين'),
                value: app.night,
                onChanged: (v) => app.setFlag('night', v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.history_rounded),
                title: const Text('استئناف القراءة تلقائياً'),
                subtitle: const Text('فتح الكتاب عند آخر صفحة وصلت إليها'),
                value: app.resume,
                onChanged: (v) => app.setFlag('resume', v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.swap_horiz_rounded),
                title: const Text('التمرير الأفقي'),
                subtitle: const Text('بدلاً من التمرير العمودي'),
                value: app.horizontal,
                onChanged: (v) => app.setFlag('horizontal', v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.crop_portrait_rounded),
                title: const Text('عرض صفحة واحدة'),
                subtitle: const Text('بدلاً من العرض المتصل للصفحات'),
                value: app.singlePage,
                onChanged: (v) => app.setFlag('single', v),
              ),
            ]),
          ),
          const SectionTitle('إدارة الكتب'),
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: cardShape(context),
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.bookmarks_outlined),
                title: const Text('الكتب المحفوظة'),
                subtitle: Text(app.favs.isEmpty ? 'لا توجد كتب محفوظة' : countText(app.favs.length)),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavedPage())),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.bookmark_remove_outlined),
                title: const Text('إزالة كل المحفوظات'),
                enabled: app.favs.isNotEmpty,
                onTap: () => _confirm(context, 'إزالة المحفوظات', 'هل تريد إزالة جميع الكتب من المحفوظات؟', app.clearFavs),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restart_alt_rounded),
                title: const Text('مسح تقدّم القراءة'),
                subtitle: const Text('يعيد جميع الكتب إلى الصفحة الأولى'),
                onTap: () => _confirm(context, 'مسح تقدّم القراءة', 'سيتم حذف آخر صفحة وصلت إليها في كل الكتب.', app.clearProgress),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          Center(child: Text('الإصدار 1.0.0 • جميع الكتب تعمل دون إنترنت', style: TextStyle(color: Theme.of(context).colorScheme.outline, fontSize: 12))),
        ]),
      ),
    );
  }
}

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الكتب المحفوظة')),
        body: ListenableBuilder(
          listenable: app,
          builder: (context, _) {
            final list = app.favs.map(bookById).whereType<Book>().toList();
            if (list.isEmpty) return const EmptyState(Icons.bookmarks_outlined, 'لم تحفظ أي كتاب بعد.\nاضغط على أيقونة الإشارة بجانب الكتاب لحفظه.');
            return ListView(padding: const EdgeInsets.all(14), children: [for (final b in list) BookTile(b)]);
          },
        ),
      );
}

// ───────────────────────── من نحن ─────────────────────────
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Widget _pillar(BuildContext context, IconData icon, String title, String body) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: cardShape(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: gold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text(body, style: const TextStyle(height: 1.6)),
              ]),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('من نحن')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Center(
            child: ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.asset('assets/logo.png', width: 120, height: 120)),
          ),
          const SizedBox(height: 14),
          const Center(child: Text('مكتبة المنهل الإسلامية', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
          const SizedBox(height: 6),
          Center(child: Text('مكتبة رقمية تجمع الكتب الشرعية بصيغة PDF للقراءة دون إنترنت', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.outline))),
          const SectionTitle('الجماعة الإسلامية'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [navy, Color(0xFF1A47B8)]),
            ),
            child: const Text(
              'الجماعة الإسلامية: هم المسلمون الذين يتمسكون بالقرآن الكريم والسنة النبوية الصحيحة، ويفهمون نصوصهما وفق ما فهمه وطبّقه السلف الصالح من الصحابة والتابعين وتابعيهم بإحسان.',
              style: TextStyle(color: Colors.white, fontSize: 16, height: 1.9, fontWeight: FontWeight.w500),
            ),
          ),
          const SectionTitle('أصول المنهج'),
          _pillar(context, Icons.menu_book_rounded, 'القرآن الكريم', 'التمسك بكتاب الله تعالى مصدراً أول للتلقي والاستدلال.'),
          _pillar(context, Icons.auto_stories_rounded, 'السنة النبوية الصحيحة', 'التمسك بما صحّ عن رسول الله ﷺ والعمل به.'),
          _pillar(context, Icons.groups_rounded, 'فهم السلف الصالح', 'فهم النصوص كما فهمها وطبّقها الصحابة والتابعون وتابعوهم بإحسان.'),
        ]),
      );
}

// ───────────────────────── تواصل معنا ─────────────────────────
class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  Future<void> _openWhatsApp(BuildContext context) async {
    final msg = Uri.encodeComponent('السلام عليكم ورحمة الله وبركاته');
    final uri = Uri.parse('https://wa.me/$whatsappNumber?text=$msg');
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر فتح واتساب. يمكنك نسخ الرقم والتواصل يدوياً.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تواصل معنا')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const SizedBox(height: 8),
          Center(child: ClipRRect(borderRadius: BorderRadius.circular(24), child: Image.asset('assets/logo.png', width: 96, height: 96))),
          const SizedBox(height: 16),
          const Center(child: Text('يسعدنا تواصلكم', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
          const SizedBox(height: 6),
          Center(child: Text('للاستفسار أو الاقتراح أو الإبلاغ عن ملاحظة', style: TextStyle(color: Theme.of(context).colorScheme.outline))),
          const SizedBox(height: 22),
          Card(
            elevation: 0,
            shape: cardShape(context),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                Row(children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(color: const Color(0xFF25D366), borderRadius: BorderRadius.circular(15)),
                    child: const Icon(Icons.chat_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('واتساب', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 2),
                      const Directionality(textDirection: TextDirection.ltr, child: Text(whatsappDisplay, style: TextStyle(fontSize: 16, letterSpacing: 0.5))),
                    ]),
                  ),
                ]),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
                    onPressed: () => _openWhatsApp(context),
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('مراسلة عبر واتساب', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(const ClipboardData(text: '+$whatsappNumber'));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ الرقم')));
                      }
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('نسخ الرقم'),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      );
}
