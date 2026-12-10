import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SalonApp());

class SalonApp extends StatelessWidget {
  const SalonApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elin’s dame og herrefrisør',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0B0D),
        primaryColor: const Color(0xFFD4AF37),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFD4AF37), secondary: Color(0xFFD4AF37), surface: Color(0xFF16161A)),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0B0B0D), elevation: 0, centerTitle: true),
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
  late TabController _tab;
  String _filter = 'ALLE';
  String _galFilter = 'ALLE';
  String adminPin = '1234';
  String salonName = 'Elin’s dame og herrefrisør';
  String salonAddress = 'Kleppe / Jæren';
  String salonPhone = '+47 400 00 000';
  String openingHours = 'Man - Fre: 09:00 - 18:00\nLørdag: 10:00 - 15:00\nSøndag: Stengt';

  List<Map<String, String>> services = [
    {'n': 'Herreklipp', 'cat': 'HERRE', 'pr': '', 'img': 'assets/images/m1.jpg'},
    {'n': 'Skjeggtrim & Fade', 'cat': 'HERRE', 'pr': '', 'img': 'assets/images/m2.jpg'},
    {'n': 'VIP Klipp & Styling', 'cat': 'HERRE', 'pr': '', 'img': 'assets/images/m3.jpg'},
    {'n': 'Dameklipp & Styling', 'cat': 'DAME', 'pr': '', 'img': 'assets/images/w1.jpg'},
    {'n': 'Farge & Kur', 'cat': 'DAME', 'pr': '', 'img': 'assets/images/w2.jpg'},
    {'n': 'Ungdomsklipp (13-18 år)', 'cat': 'UNGDOM', 'pr': '', 'img': 'assets/images/u1.jpg'},
    {'n': 'Ungdom Skin Fade', 'cat': 'UNGDOM', 'pr': '', 'img': 'assets/images/u2.jpg'},
    {'n': 'Barneklipp', 'cat': 'BARN', 'pr': '', 'img': 'assets/images/k1.jpg'},
    {'n': 'Barneklipp & Design', 'cat': 'BARN', 'pr': '', 'img': 'assets/images/k2.jpg'},
  ];

  List<Map<String, String>> bookings = [];
  final List<String> hairImages = [
    'assets/images/m1.jpg', 'assets/images/m2.jpg', 'assets/images/m3.jpg',
    'assets/images/w1.jpg', 'assets/images/w2.jpg', 'assets/images/u1.jpg',
    'assets/images/u2.jpg', 'assets/images/k1.jpg', 'assets/images/k2.jpg'
  ];
  final List<String> natureImages = [
    'assets/images/n1.jpg', 'assets/images/n2.jpg', 'assets/images/n3.jpg', 'assets/images/n4.jpg'
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      adminPin = p.getString('adminPin') ?? adminPin;
      salonName = p.getString('salonName_v4') ?? salonName;
      salonAddress = p.getString('salonAddress') ?? salonAddress;
      salonPhone = p.getString('salonPhone') ?? salonPhone;
      openingHours = p.getString('openingHours') ?? openingHours;
      if (p.getString('services_v4') != null) {
        services = (jsonDecode(p.getString('services_v4')!) as List).map((e) => Map<String, String>.from(e)).toList();
      }
      if (p.getString('bookings') != null) {
        bookings = (jsonDecode(p.getString('bookings')!) as List).map((e) => Map<String, String>.from(e)).toList();
      }
    });
  }

  Future<void> _saveData() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('adminPin', adminPin);
    await p.setString('salonName_v4', salonName);
    await p.setString('salonAddress', salonAddress);
    await p.setString('salonPhone', salonPhone);
    await p.setString('openingHours', openingHours);
    await p.setString('services_v4', jsonEncode(services));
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
          backgroundColor: const Color(0xFF16161A),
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
        backgroundColor: const Color(0xFF16161A),
        title: const Text('Admin Innlogging', style: TextStyle(color: Color(0xFFD4AF37))),
        content: TextField(controller: pinC, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'PIN-kode')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
            onPressed: () {
              if (pinC.text == adminPin) { Navigator.pop(ctx); _openPanel(); }
              else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feil PIN!'))); }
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
                const TabBar(indicatorColor: Color(0xFFD4AF37), labelColor: Color(0xFFD4AF37), tabs: [Tab(text: 'Bestillinger'), Tab(text: 'Priser & Tjenester'), Tab(text: 'Innstillinger')]),
                Expanded(
                  child: TabBarView(
                    children: [
                      bookings.isEmpty ? const Center(child: Text('Ingen bestillinger.')) : ListView.builder(
                        itemCount: bookings.length,
                        itemBuilder: (_, i) => ListTile(
                          title: Text('${bookings[i]['c']} (${bookings[i]['p']})'),
                          subtitle: Text('${bookings[i]['s']} • ${bookings[i]['d']} ${bookings[i]['pr']!.isNotEmpty ? "• ${bookings[i]['pr']}" : ""}'),
                          trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() => bookings.removeAt(i)); setP(() {}); _saveData(); }),
                        ),
                      ),
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
                              icon: const Icon(Icons.add),
                              label: const Text('Legg til ny tjeneste'),
                              onPressed: () => _serviceDlg(null, setP),
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: services.length,
                              itemBuilder: (_, i) => ListTile(
                                leading: ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset(services[i]['img']!, width: 44, height: 44, fit: BoxFit.cover)),
                                title: Text(services[i]['n']!),
                                subtitle: Text('${services[i]['cat']} • Pris: ${services[i]['pr']!.isEmpty ? "Ikke satt" : services[i]['pr']}'),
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
    final s = idx != null ? services[idx] : {'n': '', 'cat': 'HERRE', 'pr': '', 'img': hairImages[0]};
    final nC = TextEditingController(text: s['n']), prC = TextEditingController(text: s['pr']);
    String cat = s['cat']!, img = hairImages.contains(s['img']) ? s['img']! : hairImages[0];
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: const Color(0xFF16161A),
          title: Text(idx != null ? 'Rediger tjeneste & pris' : 'Ny tjeneste', style: const TextStyle(color: Color(0xFFD4AF37))),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nC, decoration: const InputDecoration(labelText: 'Navn')),
                TextField(controller: prC, decoration: const InputDecoration(labelText: 'Pris (f.eks. 450 kr)')),
                DropdownButton<String>(value: cat, items: ['HERRE', 'DAME', 'UNGDOM', 'BARN'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setD(() => cat = v!)),
                DropdownButton<String>(value: img, items: hairImages.asMap().entries.map((e) => DropdownMenuItem(value: e.value, child: Text('Stil ${e.key + 1}'))).toList(), onChanged: (v) => setD(() => img = v!)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
              onPressed: () {
                if (nC.text.isEmpty) return;
                final it = {'n': nC.text, 'cat': cat, 'pr': prC.text.trim(), 'img': img};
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
        title: Text(salonName, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [IconButton(icon: const Icon(Icons.admin_panel_settings, color: Color(0xFFD4AF37)), onPressed: _admin)],
        bottom: TabBar(controller: _tab, indicatorColor: const Color(0xFFD4AF37), labelColor: const Color(0xFFD4AF37), tabs: const [Tab(text: 'Tjenester'), Tab(text: 'Galleri'), Tab(text: 'Om oss'), Tab(text: 'Info')]),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                child: Row(
                  children: ['ALLE', 'HERRE', 'DAME', 'UNGDOM', 'BARN'].map((f) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _filter == f ? Colors.black : Colors.white)),
                      selected: _filter == f,
                      selectedColor: const Color(0xFFD4AF37),
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  )).toList(),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final pr = list[i]['pr'] ?? '';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16161A),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF26262C)),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                            child: Image.asset(list[i]['img']!, width: 92, height: 92, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(list[i]['n']!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                if (pr.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(pr, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 14)),
                                ],
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4AF37),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              ),
                              onPressed: () => _book(list[i]['n']!, pr),
                              child: const Text('Bestill', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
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
                      label: Text(gf, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _galFilter == gf ? Colors.black : Colors.white)),
                      selected: _galFilter == gf,
                      selectedColor: const Color(0xFFD4AF37),
                      onSelected: (_) => setState(() => _galFilter = gf),
                    ),
                  )).toList(),
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (_) {
                    final gList = _galFilter == 'FRISYRER' ? hairImages : _galFilter == 'NATUR & HAV' ? natureImages : [...hairImages, ...natureImages];
                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10),
                      itemCount: gList.length,
                      itemBuilder: (_, i) => ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(gList[i], fit: BoxFit.cover)),
                    );
                  },
                ),
              ),
            ],
          ),
          Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.content_cut, size: 54, color: Color(0xFFD4AF37)), const SizedBox(height: 16), Text(salonName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))), const SizedBox(height: 10), const Text('Profesjonell hårklipp og styling for dame, herre, ungdom og barn.', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.5))]))),
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(leading: const Icon(Icons.access_time, color: Color(0xFFD4AF37)), title: const Text('Åpningstider'), subtitle: Text(openingHours)),
              const Divider(),
              ListTile(leading: const Icon(Icons.location_on, color: Color(0xFFD4AF37)), title: const Text('Adresse'), subtitle: Text(salonAddress)),
              const Divider(),
              ListTile(leading: const Icon(Icons.phone, color: Color(0xFFD4AF37)), title: const Text('Telefon'), subtitle: Text(salonPhone)),
            ],
          ),
        ],
      ),
    );
  }
}
