
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color teal = Color(0xFF0A746E);
const Color tealDark = Color(0xFF00796B);
const Color mint = Color(0xFFEAF7F6);
const Color orange = Color(0xFFF27121);
const Color ink = Color(0xFF1A1A1A);
const Color muted = Color(0xFF777777);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TghyatiApp());
}

class TghyatiApp extends StatefulWidget {
  const TghyatiApp({super.key});
  @override
  State<TghyatiApp> createState() => _TghyatiAppState();
}

class _TghyatiAppState extends State<TghyatiApp> {
  int index = 0;
  final store = AppStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تغطيتي',
      locale: const Locale('ar'),
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white, foregroundColor: ink, elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: const Color(0xFFF7F8F8),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE8E8E8))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: teal, width: 1.4)),
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: AnimatedBuilder(
          animation: store,
          builder: (context, _) => MainShell(
            store: store,
            index: index,
            onTab: (v) => setState(() => index = v),
          ),
        ),
      ),
    );
  }
}

class AppStore extends ChangeNotifier {
  List<Map<String, dynamic>> orders = [];
  List<Map<String, dynamic>> tickets = [];
  String name = '';
  String phone = '';
  bool loaded = false;

  Future<void> load() async {
    if (loaded) return;
    final p = await SharedPreferences.getInstance();
    orders = _decode(p.getString('orders'));
    tickets = _decode(p.getString('tickets'));
    name = p.getString('name') ?? '';
    phone = p.getString('phone') ?? '';
    loaded = true;
    notifyListeners();
  }

  List<Map<String, dynamic>> _decode(String? raw) {
    if (raw == null) return [];
    try { return (jsonDecode(raw) as List).map((e) => Map<String,dynamic>.from(e)).toList(); }
    catch (_) { return []; }
  }

  Future<void> saveOrder(Map<String, dynamic> order) async {
    orders.insert(0, order);
    final p = await SharedPreferences.getInstance();
    await p.setString('orders', jsonEncode(orders));
    notifyListeners();
  }

  Future<void> saveTicket(Map<String, dynamic> ticket) async {
    tickets.insert(0, ticket);
    final p = await SharedPreferences.getInstance();
    await p.setString('tickets', jsonEncode(tickets));
    notifyListeners();
  }

  Future<void> saveProfile(String n, String ph) async {
    name = n; phone = ph;
    final p = await SharedPreferences.getInstance();
    await p.setString('name', n);
    await p.setString('phone', ph);
    notifyListeners();
  }
}

class MainShell extends StatefulWidget {
  final AppStore store;
  final int index;
  final ValueChanged<int> onTab;
  const MainShell({super.key, required this.store, required this.index, required this.onTab});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() { super.initState(); widget.store.load(); }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(store: widget.store, go: widget.onTab),
      ServicesPage(onBook: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingPage(store: widget.store)))),
      OrdersPage(store: widget.store),
      const EventsPage(),
      AccountPage(store: widget.store),
    ];
    return Scaffold(
      body: SafeArea(bottom: false, child: IndexedStack(index: widget.index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.index,
        onDestinationSelected: widget.onTab,
        backgroundColor: Colors.white,
        indicatorColor: mint,
        height: 70,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: teal), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view, color: teal), label: 'الخدمات'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment, color: teal), label: 'طلباتي'),
          NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event, color: teal), label: 'الفعاليات'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: teal), label: 'حسابي'),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final AppStore store;
  final ValueChanged<int> go;
  const HomePage({super.key, required this.store, required this.go});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  final search = TextEditingController();
  final serviceNames = ['التغطية الإعلامية','التصوير الفوتوغرافي','تصوير الفيديو','التصميم الجرافيكي'];
  final serviceIcons = [Icons.article_outlined, Icons.camera_alt_outlined, Icons.videocam_outlined, Icons.palette_outlined];
  final serviceDesc = ['تغطية المؤتمرات والفعاليات والمناسبات','تصوير احترافي للأفراد والمؤسسات','تصوير وإنتاج المقاطع المرئية','تصميم الإعلانات والهويات البصرية'];

  @override
  Widget build(BuildContext context) {
    final q = search.text.trim();
    final filtered = List.generate(4, (i) => i).where((i) => q.isEmpty || serviceNames[i].contains(q) || serviceDesc[i].contains(q)).toList();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [tealDark, teal], begin: Alignment.topRight, end: Alignment.bottomLeft),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 54, height: 54, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)), child: const Icon(Icons.camera, color: teal, size: 31)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('تغطيتي', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
                Text('منبر الإعلاميين الشباب', style: TextStyle(color: Colors.white.withOpacity(.85), fontSize: 13)),
              ])),
              IconButton(onPressed: () => _info(context, 'الإشعارات', 'لا توجد إشعارات جديدة حالياً.'), icon: const Icon(Icons.notifications_none, color: Colors.white)),
              IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SupportPage(store: widget.store))), icon: const Icon(Icons.headset_mic_outlined, color: Colors.white)),
            ]),
            const SizedBox(height: 22),
            const Text('مرحباً بك في تغطيتي', style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 12),
            const Text('حدثك يستحق التوثيق!', style: TextStyle(color: Colors.white, fontSize: 31, fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            const Text('اطلب خدماتك الإعلامية بكل سهولة.', style: TextStyle(color: Colors.white, fontSize: 17)),
            const SizedBox(height: 23),
            TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث عن خدمة تريدها...',
                prefixIcon: const Icon(Icons.search, color: teal),
                suffixIcon: search.text.isEmpty ? null : IconButton(onPressed: () { search.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
                fillColor: Colors.white,
                hintStyle: const TextStyle(color: muted),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionTitle('اكتشف خدماتنا', action: 'عرض الكل', onTap: () => widget.go(1)),
            const SizedBox(height: 14),
            GridView.builder(
              itemCount: filtered.length, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .92),
              itemBuilder: (_, j) {
                final i = filtered[j];
                return ServiceCard(title: serviceNames[i], desc: serviceDesc[i], icon: serviceIcons[i], onTap: () => widget.go(1));
              },
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(19),
              decoration: BoxDecoration(color: const Color(0xFFFFF0E5), borderRadius: BorderRadius.circular(24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.event_available, color: orange, size: 38),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                    Text('لديك مناسبة قادمة؟', style: TextStyle(color: Color(0xFF92502A), fontWeight: FontWeight.bold)),
                    SizedBox(height: 5),
                    Text('احجز فريقك الإعلامي الآن', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: ink)),
                    Text('نصل إليك أينما كنت.', style: TextStyle(color: muted)),
                  ])),
                ]),
                const SizedBox(height: 17),
                SizedBox(width: double.infinity, child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: orange, padding: const EdgeInsets.symmetric(vertical: 15)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingPage(store: widget.store))),
                  child: const Text('ابدأ الحجز', style: TextStyle(fontSize: 16)),
                )),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('اكتشف المزيد', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.65,
              children: [
                MoreCard('خريطة التغطيات', Icons.map_outlined, () => _info(context, 'خريطة التغطيات', 'ستظهر مواقع التغطيات المعتمدة عند توفر بياناتها.')),
                MoreCard('الفعاليات القادمة', Icons.calendar_month_outlined, () => widget.go(3)),
                MoreCard('شارك تغطيتك', Icons.photo_library_outlined, () => _info(context, 'شارك تغطيتك', 'يمكنك إرسال التغطيات عبر مركز خدمة العملاء لحين تفعيل رفع الوسائط.')),
                MoreCard('انضم كمقدم خدمة', Icons.work_outline, () => _info(context, 'مقدم خدمة', 'للتسجيل كمقدم خدمة، تواصل مع إدارة منبر الإعلاميين الشباب عبر خدمة العملاء.')),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE5E5E5)), borderRadius: BorderRadius.circular(22)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: const [Expanded(child: Text('هل تحتاج إلى مساعدة؟', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold))), Icon(Icons.headset_mic_outlined, color: teal, size: 30)]),
                const SizedBox(height: 9),
                const Text('فريق خدمة العملاء جاهز لاستقبال استفساراتك ومساعدتك.', style: TextStyle(color: muted, height: 1.5)),
                const SizedBox(height: 14),
                SizedBox(width: double.infinity, child: OutlinedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SupportPage(store: widget.store))),
                  child: const Text('تواصل مع خدمة العملاء'),
                )),
              ]),
            ),
          ]),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title; final String? action; final VoidCallback? onTap;
  const SectionTitle(this.title, {super.key, this.action, this.onTap});
  @override Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold))),
    if (action != null) TextButton(onPressed: onTap, child: Text(action!, style: const TextStyle(color: teal))),
  ]);
}

class ServiceCard extends StatelessWidget {
  final String title, desc; final IconData icon; final VoidCallback onTap;
  const ServiceCard({super.key, required this.title, required this.desc, required this.icon, required this.onTap});
  @override Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(22), onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFE5E5E5)), borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 55, height: 55, decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(17)), child: Icon(icon, color: teal, size: 29)),
        const Spacer(),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ink)),
        const SizedBox(height: 7),
        Text(desc, style: const TextStyle(fontSize: 12.5, color: muted, height: 1.45), maxLines: 2, overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}

class MoreCard extends StatelessWidget {
  final String title; final IconData icon; final VoidCallback onTap;
  const MoreCard(this.title, this.icon, this.onTap, {super.key});
  @override Widget build(BuildContext context) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFFF3F3F3), borderRadius: BorderRadius.circular(18)),
      child: Row(children: [Icon(icon, color: teal, size: 25), const SizedBox(width: 9), Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)))]),
    ),
  );
}

class ServicesPage extends StatelessWidget {
  final VoidCallback onBook;
  const ServicesPage({super.key, required this.onBook});
  static const items = [
    ['التغطية الإعلامية','تغطية المؤتمرات والفعاليات والمناسبات',Icons.article_outlined],
    ['التصوير الفوتوغرافي','تصوير احترافي للأفراد والمؤسسات',Icons.camera_alt_outlined],
    ['تصوير الفيديو','تصوير وإنتاج المقاطع المرئية',Icons.videocam_outlined],
    ['التصميم الجرافيكي','تصميم الإعلانات والهويات البصرية',Icons.palette_outlined],
    ['المونتاج والإنتاج','تحرير الفيديو وإخراج المواد المرئية',Icons.movie_edit_outlined],
    ['التعليق الصوتي','تسجيل التعليق الصوتي والإعلانات',Icons.mic_none_outlined],
  ];
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('خدماتنا', style: TextStyle(fontWeight: FontWeight.bold))),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('اختر الخدمة الإعلامية التي تحتاج إليها، ثم أرسل طلبك للحصول على التفاصيل وعرض السعر.', style: TextStyle(color: muted, height: 1.6)),
      const SizedBox(height: 16),
      ...items.map((e) => Card(
        elevation: 0, margin: const EdgeInsets.only(bottom: 11), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: const BorderSide(color: Color(0xFFEAEAEA))),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          leading: CircleAvatar(backgroundColor: mint, child: Icon(e[2] as IconData, color: teal)),
          title: Text(e[0] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(e[1] as String),
          trailing: const Icon(Icons.chevron_left, color: teal),
          onTap: onBook,
        ),
      )),
      const SizedBox(height: 10),
      FilledButton.icon(onPressed: onBook, icon: const Icon(Icons.add), label: const Text('اطلب خدمة')),
    ]),
  );
}

class BookingPage extends StatefulWidget {
  final AppStore store;
  const BookingPage({super.key, required this.store});
  @override State<BookingPage> createState() => _BookingPageState();
}
class _BookingPageState extends State<BookingPage> {
  final form = GlobalKey<FormState>();
  final event = TextEditingController();
  final location = TextEditingController();
  final details = TextEditingController();
  final name = TextEditingController();
  final phone = TextEditingController();
  String service = 'التغطية الإعلامية';
  DateTime? date;
  bool saving = false;
  final services = ['التغطية الإعلامية','التصوير الفوتوغرافي','تصوير الفيديو','التصميم الجرافيكي','المونتاج والإنتاج','التعليق الصوتي','فريق إعلامي متكامل'];

  @override void initState() {
    super.initState();
    name.text = widget.store.name; phone.text = widget.store.phone;
  }
  @override void dispose() { event.dispose(); location.dispose(); details.dispose(); name.dispose(); phone.dispose(); super.dispose(); }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    if (date == null) { _snack(context, 'يرجى تحديد تاريخ المناسبة'); return; }
    setState(() => saving = true);
    final id = 'TG-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    await widget.store.saveProfile(name.text.trim(), phone.text.trim());
    await widget.store.saveOrder({
      'id': id, 'event': event.text.trim(), 'service': service,
      'location': location.text.trim(), 'details': details.text.trim(),
      'name': name.text.trim(), 'phone': phone.text.trim(),
      'date': date!.toIso8601String(), 'status': 'تم استلام الطلب',
      'created': DateTime.now().toIso8601String(),
    });
    if (!mounted) return;
    setState(() => saving = false);
    Navigator.pop(context);
    _snack(context, 'تم حفظ طلبك على هذا الجهاز. رقم الطلب: $id');
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حجز خدمة إعلامية', style: TextStyle(fontWeight: FontWeight.bold))),
    body: Form(key: form, child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('تفاصيل المناسبة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text('أدخل بياناتك وسنتيح لك حفظ الطلب ومراجعته من قسم طلباتي.', style: TextStyle(color: muted)),
      const SizedBox(height: 20),
      _field('اسم العميل', name, required: true),
      _field('رقم الهاتف', phone, required: true, keyboard: TextInputType.phone),
      _field('اسم المناسبة', event, required: true),
      DropdownButtonFormField<String>(
        value: service, decoration: const InputDecoration(labelText: 'الخدمة المطلوبة'),
        items: services.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
        onChanged: (v) => setState(() => service = v!),
      ),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        onPressed: () async {
          final d = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 1)), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 730)));
          if (d != null) setState(() => date = d);
        },
        icon: const Icon(Icons.calendar_month), label: Text(date == null ? 'حدد تاريخ المناسبة' : '${date!.year}/${date!.month}/${date!.day}'),
      ),
      const SizedBox(height: 14),
      _field('موقع المناسبة', location, required: true),
      _field('تفاصيل ومتطلبات إضافية', details, maxLines: 4, required: false),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: saving ? null : submit,
        style: FilledButton.styleFrom(backgroundColor: orange, padding: const EdgeInsets.symmetric(vertical: 16)),
        child: saving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('إرسال طلب الحجز'),
      ),
      const SizedBox(height: 12),
      const Text('تنبيه: يُحفظ الطلب محلياً على جهازك في هذه النسخة التجريبية، ولا يُرسل إلى فريق المنبر تلقائياً.', style: TextStyle(color: muted, fontSize: 12)),
    ])),
  );
}

Widget _field(String label, TextEditingController c, {bool required = false, TextInputType keyboard = TextInputType.text, int maxLines = 1}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: c, keyboardType: keyboard, maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: (v) => required && (v == null || v.trim().isEmpty) ? 'هذا الحقل مطلوب' : null,
    ),
  );
}

class OrdersPage extends StatelessWidget {
  final AppStore store;
  const OrdersPage({super.key, required this.store});
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('طلباتي', style: TextStyle(fontWeight: FontWeight.bold))),
    body: store.orders.isEmpty ? const EmptyState(icon: Icons.assignment_outlined, title: 'لا توجد طلبات حتى الآن', body: 'ستظهر هنا طلبات الخدمات والحجوزات التي تنشئها من التطبيق.') :
    ListView.builder(padding: const EdgeInsets.all(16), itemCount: store.orders.length, itemBuilder: (_, i) {
      final o = store.orders[i];
      final d = DateTime.tryParse(o['date'] ?? '');
      return Card(
        elevation: 0, margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: const BorderSide(color: Color(0xFFE8E8E8))),
        child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(o['event'] ?? 'طلب خدمة', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17))), Chip(label: Text(o['status'] ?? 'جديد'), backgroundColor: mint)]),
          Text(o['service'] ?? '', style: const TextStyle(color: teal, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('رقم الطلب: ${o['id']}'),
          Text('التاريخ: ${d == null ? 'غير محدد' : '${d.year}/${d.month}/${d.day}'}'),
          Text('الموقع: ${o['location'] ?? ''}'),
        ])),
      );
    }),
  );
}

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});
  @override Widget build(BuildContext context) => const Scaffold(
    appBar: AppBar(title: Text('الفعاليات', style: TextStyle(fontWeight: FontWeight.bold))),
    body: EmptyState(icon: Icons.event_available_outlined, title: 'لا توجد فعاليات منشورة', body: 'ستظهر هنا الفعاليات والتغطيات القادمة بعد اعتمادها وإضافتها من إدارة المنصة.'),
  );
}

class AccountPage extends StatefulWidget {
  final AppStore store;
  const AccountPage({super.key, required this.store});
  @override State<AccountPage> createState() => _AccountPageState();
}
class _AccountPageState extends State<AccountPage> {
  late TextEditingController name, phone;
  @override void initState() { super.initState(); name = TextEditingController(text: widget.store.name); phone = TextEditingController(text: widget.store.phone); }
  @override void dispose() { name.dispose(); phone.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حسابي', style: TextStyle(fontWeight: FontWeight.bold))),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const CircleAvatar(radius: 38, backgroundColor: mint, child: Icon(Icons.person, color: teal, size: 42)),
      const SizedBox(height: 18),
      const Text('بياناتك الشخصية', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      _field('الاسم', name), _field('رقم الهاتف', phone, keyboard: TextInputType.phone),
      FilledButton(onPressed: () async { await widget.store.saveProfile(name.text.trim(), phone.text.trim()); if (context.mounted) _snack(context, 'تم حفظ بياناتك على الجهاز'); }, child: const Text('حفظ البيانات')),
      const SizedBox(height: 24),
      ListTile(leading: const Icon(Icons.headset_mic_outlined, color: teal), title: const Text('خدمة العملاء'), trailing: const Icon(Icons.chevron_left), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SupportPage(store: widget.store)))),
      const ListTile(leading: Icon(Icons.info_outline, color: teal), title: Text('عن تغطيتي'), subtitle: Text('منصة الخدمات الإعلامية – منبر الإعلاميين الشباب')),
      const ListTile(leading: Icon(Icons.privacy_tip_outlined, color: teal), title: Text('الخصوصية'), subtitle: Text('بيانات هذه النسخة محفوظة محلياً على الجهاز.')),
    ]),
  );
}

class SupportPage extends StatefulWidget {
  final AppStore store;
  const SupportPage({super.key, required this.store});
  @override State<SupportPage> createState() => _SupportPageState();
}
class _SupportPageState extends State<SupportPage> {
  final form = GlobalKey<FormState>();
  final subject = TextEditingController();
  final message = TextEditingController();
  String type = 'استفسار';
  bool sending = false;
  @override void dispose() { subject.dispose(); message.dispose(); super.dispose(); }
  Future<void> send() async {
    if (!form.currentState!.validate()) return;
    setState(() => sending = true);
    final id = 'CS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    await widget.store.saveTicket({'id': id, 'type': type, 'subject': subject.text.trim(), 'message': message.text.trim(), 'status': 'تم الحفظ محلياً', 'created': DateTime.now().toIso8601String()});
    if (!mounted) return;
    setState(() => sending = false);
    subject.clear(); message.clear();
    _snack(context, 'تم حفظ الاستفسار على الجهاز. الرقم: $id');
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('خدمة العملاء', style: TextStyle(fontWeight: FontWeight.bold))),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(18)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.support_agent, color: teal, size: 34),
        SizedBox(height: 8),
        Text('كيف يمكننا مساعدتك؟', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        Text('أرسل استفسارك أو ملاحظتك. في هذه النسخة يتم حفظ الرسالة محلياً ولا تصل إلى موظفي الدعم.', style: TextStyle(color: muted, height: 1.5)),
      ])),
      const SizedBox(height: 20),
      Form(key: form, child: Column(children: [
        DropdownButtonFormField<String>(value: type, decoration: const InputDecoration(labelText: 'نوع الطلب'), items: ['استفسار','شكوى','مشكلة حجز','مشكلة دفع','اقتراح','مشكلة تقنية'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => type = v!)),
        const SizedBox(height: 14),
        _field('عنوان الرسالة', subject, required: true),
        _field('اكتب رسالتك', message, required: true, maxLines: 5),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: sending ? null : send, child: sending ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال الاستفسار'))),
      ])),
      const SizedBox(height: 22),
      const Text('استفساراتك السابقة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      if (widget.store.tickets.isEmpty) const Text('لا توجد رسائل محفوظة.', style: TextStyle(color: muted)),
      ...widget.store.tickets.map((t) => Card(elevation: 0, child: ListTile(title: Text(t['subject'] ?? ''), subtitle: Text('${t['type']} • ${t['status']}'), trailing: Text(t['id'] ?? '', style: const TextStyle(fontSize: 10)))),
    ]),
  );
}

class EmptyState extends StatelessWidget {
  final IconData icon; final String title, body;
  const EmptyState({super.key, required this.icon, required this.title, required this.body});
  @override Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(30),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: teal, size: 58), const SizedBox(height: 15),
      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
      const SizedBox(height: 8), Text(body, style: const TextStyle(color: muted, height: 1.5), textAlign: TextAlign.center),
    ]),
  ));
}

void _info(BuildContext context, String title, String message) {
  showDialog(context: context, builder: (_) => AlertDialog(
    title: Text(title), content: Text(message),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))],
  ));
}
void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}
