import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const EliasBarberApp());

class EliasBarberApp extends StatelessWidget {
  const EliasBarberApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elin’s dame og herrefrisør',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E0E10),
        primaryColor: const Color(0xFFD4AF37),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFD4AF37), secondary: Color(0xFFD4AF37), surface: Color(0xFF18181C)),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0E0E10), elevation: 0, centerTitle: true),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filter = 'ALLE';
  String _galFilter = 'ALLE';
  final List<String> natureImages = ['assets/images/n1.jpg', 'assets/images/n2.jpg', 'assets/images/n3.jpg', 'assets/images/n4.jpg'];
  String adminPin = '1234';
  String salonName = 'Elin’s dame og herrefrisør';
  String salonAddress = 'Storgata 12, 4340 Bryne';
  String salonPhone = '+47 400 00 000';
  String openingHours = 'Man - Fre: 09:00 - 18:00\nLørdag: 10:00 - 15:00\nSøndag: Stengt';

  List<Map<String, String>> services = [
    {'n': 'Herreklipp', 'cat': 'HERRE', 't': '30 min', 'pr': '', 'img': 'assets/images/m1.jpg'},
    {'n': 'Skjeggtrim & Fade', 'cat': 'HERRE', 't': '45 min', 'pr': '', 'img': 'assets/images/m2.jpg'},
    {'n': 'VIP Klipp & Vask', 'cat': 'HERRE', 't': '60 min', 'pr': '', 'img': 'assets/images/m3.jpg'},
    {'n': 'Dameklipp & Styling', 'cat': 'DAME', 't': '60 min', 'pr': '', 'img': 'assets/images/w1.jpg'},
    {'n': 'Farge & Kur', 'cat': 'DAME', 't': '90 min', 'pr': '', 'img': 'assets/images/w2.jpg'},
    {'n': 'Barneklipp (Gutt/Jente)', 'cat': 'BARN', 't': '30 min', 'pr': '', 'img': 'assets/images/k1.jpg'},
    {'n': 'Barneklipp & Design', 'cat': 'BARN', 't': '40 min', 'pr': '', 'img': 'assets/images/k2.jpg'},
    {'n': 'Ungdomsklipp (13-18 år)', 'cat': 'UNGDOM', 't': '35 min', 'pr': '', 'img': 'assets/images/u1.jpg'},
    {'n': 'Ungdom Skin Fade', 'cat': 'UNGDOM', 't': '45 min', 'pr': '', 'img': 'assets/images/u2.jpg'},
    {'n': 'Ungdomsklipp (13-18 år)', 'cat': 'UNGDOM', 't': '35 min', 'pr': '', 'img': 'assets/images/u1.jpg'},
    {'n': 'Ungdom Skin Fade', 'cat': 'UNGDOM', 't': '45 min', 'pr': '', 'img': 'assets/images/u2.jpg'},
  ];
  List<Map<String, String>> bookings = [];
  final List<String> availableImages = ['assets/images/m1.jpg', 'assets/images/m2.jpg', 'assets/images/m3.jpg', 'assets/images/w1.jpg', 'assets/images/w2.jpg', 'assets/images/k1.jpg', 'assets/images/k2.jpg', 'assets/images/u1.jpg', 'assets/images/u2.jpg'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      adminPin = p.getString('adminPin') ?? adminPin;
      salonName = p.getString('salonName_v2') ?? salonName;
      salonAddress = p.getString('salonAddress') ?? salonAddress;
      salonPhone = p.getString('salonPhone') ?? salonPhone;
      openingHours = p.getString('openingHours') ?? openingHours;
      if (p.getString('services_v3') != null) {
        services = (jsonDecode(p.getString('services_v3')!) as List).map((e) => Map<String, String>.from(e)).toList();
      }
      if (p.getString('bookings') != null) {
        bookings = (jsonDecode(p.getString('bookings')!) as List).map((e) => Map<String, String>.from(e)).toList();
      }
    });
  }

  Future<void> _saveData() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('adminPin', adminPin);
    await p.setString('salonName_v2', salonName);
    await p.setString('salonAddress', salonAddress);
    await p.setString('salonPhone', salonPhone);
    await p.setString('openingHours', openingHours);
    await p.setString('services_v3', jsonEncode(services));
    await p.setString('bookings', jsonEncode(bookings));
  }
  void _book(String name, String price) {
    final nC = TextEditingController(), pC = TextEditingController();
    DateTime d = DateTime.now().add(const Duration(days: 1));
    TimeOfDay t = const TimeOfDay(hour: 12, minute: 0);
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: const Color(0xFF18181C),
          title: Text('Bestill: $name', style: const TextStyle(color: Color(0xFFD4AF37))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nC, decoration: const InputDecoration(labelText: 'Navn')),
              TextField(controller: pC, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Telefon')),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Dato: ${d.day}.${d.month}.${d.year}'),
                onTap: () async {
                  final pk = await showDatePicker(context: ctx, initialDate: d, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 60)));
                  if (pk != null) setD(() => d = pk);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Tid: ${t.format(ctx)}'),
                onTap: () async {
                  final pk = await showTimePicker(context: ctx, initialTime: t);
                  if (pk != null) setD(() => t = pk);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
              onPressed: () {
                if (nC.text.isEmpty || pC.text.isEmpty) return;
                setState(() => bookings.add({'c': nC.text, 'p': pC.text, 's': name, 'pr': price, 'd': '${d.day}.${d.month} kl ${t.format(ctx)}'}));
                _saveData();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Time bestilt!')));
              },
              child: const Text('Bekreft'),
            ),
          ],
        ),
      ),
    );
  }
  void _admin() {
    final pinC = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF18181C),
        title: const Text('Admin Innlogging', style: TextStyle(color: Color(0xFFD4AF37))),
        content: TextField(controller: pinC, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'PIN-kode')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
            onPressed: () {
              if (pinC.text == adminPin) {
                Navigator.pop(ctx);
                _openPanel();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feil PIN!')));
              }
            },
            child: const Text('Logg inn'),
          ),
        ],
      ),
    );
  }

  void _openPanel() {
    final nC = TextEditingController(text: salonName), aC = TextEditingController(text: salonAddress), pC = TextEditingController(text: salonPhone), hC = TextEditingController(text: openingHours), pinC = TextEditingController(text: adminPin);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121215),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setP) => DefaultTabController(
          length: 3,
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.85,
            child: Column(
              children: [
                const Padding(padding: EdgeInsets.all(12), child: Text('ADMIN KONTROLLPANEL', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37)))),
                const TabBar(indicatorColor: Color(0xFFD4AF37), labelColor: Color(0xFFD4AF37), tabs: [Tab(text: 'Bestillinger'), Tab(text: 'Tjenester'), Tab(text: 'Innstillinger')]),
                Expanded(
                  child: TabBarView(
                    children: [
                      bookings.isEmpty
                          ? const Center(child: Text('Ingen bestillinger.'))
                          : ListView.builder(
                              itemCount: bookings.length,
                              itemBuilder: (_, i) => ListTile(
                                title: Text('${bookings[i]['c']} (${bookings[i]['p']})'),
                                subtitle: Text('${bookings[i]['s']} • ${bookings[i]['d']} • ${bookings[i]['pr']}'),
                                trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() => bookings.removeAt(i)); setP(() {}); _saveData(); }),
                              ),
                            ),
                      Column(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
                            onPressed: () => _serviceDlg(null, setP),
                            child: const Text('+ Ny tjeneste'),
                          ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: services.length,
                              itemBuilder: (_, i) => ListTile(
                                leading: Image.asset(services[i]['img']!, width: 40, height: 40, fit: BoxFit.cover),
                                title: Text(services[i]['n']!),
                                subtitle: Text('${services[i]['cat']} • ${services[i]['t']} • ${services[i]['pr']}'),
                                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                  IconButton(icon: const Icon(Icons.edit, color: Color(0xFFD4AF37)), onPressed: () => _serviceDlg(i, setP)),
                                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() => services.removeAt(i)); setP(() {}); _saveData(); }),
                                ]),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextField(controller: pinC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Endre Admin PIN')),
                            TextField(controller: nC, decoration: const InputDecoration(labelText: 'Salongnavn')),
                            TextField(controller: aC, decoration: const InputDecoration(labelText: 'Adresse')),
                            TextField(controller: pC, decoration: const InputDecoration(labelText: 'Telefon')),
                            TextField(controller: hC, maxLines: 3, decoration: const InputDecoration(labelText: 'Åpningstider')),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
                              onPressed: () {
                                setState(() {
                                  if (pinC.text.isNotEmpty) adminPin = pinC.text;
                                  salonName = nC.text; salonAddress = aC.text; salonPhone = pC.text; openingHours = hC.text;
                                });
                                _saveData();
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lagret!')));
                              },
                              child: const Text('LAGRE ALT'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  void _serviceDlg(int? idx, StateSetter setP) {
    final s = idx != null ? services[idx] : {'n': '', 'cat': 'HERRE', 't': '30 min', 'pr': '', 'img': availableImages[0]};
    final nC = TextEditingController(text: s['n']), tC = TextEditingController(text: s['t']), prC = TextEditingController(text: s['pr']);
    String cat = s['cat']!, img = availableImages.contains(s['img']) ? s['img']! : availableImages[0];
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: const Color(0xFF18181C),
          title: Text(idx != null ? 'Rediger' : 'Ny tjeneste'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nC, decoration: const InputDecoration(labelText: 'Navn')),
                TextField(controller: tC, decoration: const InputDecoration(labelText: 'Tid')),
                TextField(controller: prC, decoration: const InputDecoration(labelText: 'Pris')),
                DropdownButton<String>(value: cat, items: ['HERRE', 'DAME', 'UNGDOM', 'BARN'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setD(() => cat = v!)),
                DropdownButton<String>(value: img, items: availableImages.asMap().entries.map((e) => DropdownMenuItem(value: e.value, child: Text('Bilde ${e.key + 1}'))).toList(), onChanged: (v) => setD(() => img = v!)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
            ElevatedButton(
              onPressed: () {
                if (nC.text.isEmpty) return;
                final it = {'n': nC.text, 'cat': cat, 't': tC.text, 'pr': prC.text, 'img': img};
                setState(() => idx != null ? services[idx] = it : services.add(it));
                setP(() {});
                _saveData();
                Navigator.pop(ctx);
              },
              child: const Text('Lagre'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filter == 'ALLE' ? services : services.where((s) => s['cat'] == _filter).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(salonName, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.admin_panel_settings, color: Color(0xFFD4AF37)), onPressed: _admin)],
        bottom: TabBar(controller: _tabController, indicatorColor: const Color(0xFFD4AF37), labelColor: const Color(0xFFD4AF37), tabs: const [Tab(text: 'Tjenester'), Tab(text: 'Galleri'), Tab(text: 'Om oss'), Tab(text: 'Info')]),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: ['ALLE', 'HERRE', 'DAME', 'UNGDOM', 'BARN'].map((f) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
                  child: ChoiceChip(label: Text(f), selected: _filter == f, selectedColor: const Color(0xFFD4AF37), onSelected: (_) => setState(() => _filter = f)),
                )).toList(),
              )),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: list.length,
                  itemBuilder: (_, i) => Card(
                    color: const Color(0xFF18181C),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        Image.asset(list[i]['img']!, height: 105, width: double.infinity, fit: BoxFit.cover),
                        ListTile(
                          title: Text(list[i]['n']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${list[i]['t']} • ${list[i]['pr']}', style: const TextStyle(color: Color(0xFFD4AF37))),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
                            onPressed: () => _book(list[i]['n']!, list[i]['pr']!),
                            child: const Text('Bestill'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: ['ALLE', 'FRISYRER', 'NATUR & HAV'].map((gf) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(gf),
                      selected: _galFilter == gf,
                      selectedColor: const Color(0xFFD4AF37),
                      labelStyle: TextStyle(color: _galFilter == gf ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                      onSelected: (_) => setState(() => _galFilter = gf),
                    ),
                  )).toList(),
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (_) {
                    final gList = _galFilter == 'FRISYRER'
                        ? availableImages
                        : _galFilter == 'NATUR & HAV'
                            ? natureImages
                            : [...availableImages, ...natureImages];
                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10),
                      itemCount: gList.length,
                      itemBuilder: (_, i) => ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(gList[i], fit: BoxFit.cover),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Center(child: Padding(padding: const EdgeInsets.all(20), child: Text('Velkommen til $salonName\nProfesjonell hårklipp og styling.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)))),
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(leading: const Icon(Icons.access_time, color: Color(0xFFD4AF37)), title: const Text('Åpningstider'), subtitle: Text(openingHours)),
              ListTile(leading: const Icon(Icons.location_on, color: Color(0xFFD4AF37)), title: const Text('Adresse'), subtitle: Text(salonAddress)),
              ListTile(leading: const Icon(Icons.phone, color: Color(0xFFD4AF37)), title: const Text('Telefon'), subtitle: Text(salonPhone)),
            ],
          ),
        ],
      ),
    );
  }
}
