import 'package:flutter/material.dart';

void main() => runApp(const ElinsFrisorApp());

class ElinsFrisorApp extends StatelessWidget {
  const ElinsFrisorApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Elin's Frisør - Jæren",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFD4AF37),
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFD4AF37), surface: Color(0xFF1A1A1A)),
        useMaterial3: true,
      ),
      home: const SalonHomeScreen(),
    );
  }
}

class SalonHomeScreen extends StatefulWidget {
  const SalonHomeScreen({super.key});
  @override
  State<SalonHomeScreen> createState() => _SalonHomeScreenState();
}

class _SalonHomeScreenState extends State<SalonHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filter = 'ALLE';
  List<Map<String, String>> bookings = [];

  final List<Map<String, String>> services = [
    {'name': 'Herreklipp & Styling', 'sub': 'Klassisk klipp med saks og maskin', 'time': '30 min', 'price': '450 kr', 'cat': 'HERRE', 'img': 'https://unsplash.com'},
    {'name': 'Skin Fade / Taper Fade', 'sub': 'Sømløs overgang fra 0 mm med presis finish', 'time': '45 min', 'price': '500 kr', 'cat': 'HERRE', 'img': 'https://unsplash.com'},
    {'name': 'Skjeggtrim & Knivbarbering', 'sub': 'Forming av skjegg og varme omslag', 'time': '25 min', 'price': '280 kr', 'cat': 'HERRE', 'img': 'https://unsplash.com'},
    {'name': 'Kombi: Herreklipp + Skjegg', 'sub': 'Full pakke med klipp, fade og skjegg', 'time': '55 min', 'price': '680 kr', 'cat': 'HERRE', 'img': 'https://unsplash.com'},
    {'name': 'Barneklipp (under 12 år)', 'sub': 'Stilig klipp for barn og ungdom', 'time': '25 min', 'price': '350 kr', 'cat': 'HERRE', 'img': 'https://unsplash.com'},
    {'name': 'Dameklipp, Vask & Føn', 'sub': 'Skreddersydd klipp inkl. vask og føn', 'time': '45 min', 'price': '690 kr', 'cat': 'DAME', 'img': 'https://unsplash.com'},
    {'name': 'Langt hår & Layers', 'sub': 'Oppklipping for volum og bevegelse', 'time': '60 min', 'price': '790 kr', 'cat': 'DAME', 'img': 'https://unsplash.com'},
    {'name': 'Bob / Kort Dameklipp', 'sub': 'Moderne klipp for kort eller skulderlangt hår', 'time': '50 min', 'price': '720 kr', 'cat': 'DAME', 'img': 'https://unsplash.com'},
    {'name': 'Pannelugg / Stuss', 'sub': 'Oppfriskning av lugg eller slitte tupper', 'time': '20 min', 'price': '250 kr', 'cat': 'DAME', 'img': 'https://unsplash.com'},
  ];

  final List<Map<String, String>> catalog = [
    {'name': 'Mid Skin Fade', 'cat': 'HERRE', 'tag': 'HERRE • POPULÆR', 'desc': 'Skarp fade på sidene med tekstur på toppen.', 'price': '500 kr', 'time': '45 min', 'img': 'https://unsplash.com'},
    {'name': 'Textured Lob & Layers', 'cat': 'DAME', 'tag': 'DAME • MODERNE', 'desc': 'Skulderlang oppklippet frisyre med naturlig fall.', 'price': '720 kr', 'time': '50 min', 'img': 'https://unsplash.com'},
    {'name': 'Classic Scissor Cut', 'cat': 'HERRE', 'tag': 'HERRE • KLASSISK', 'desc': 'Naturlig og tidløs klipp utført med saks.', 'price': '450 kr', 'time': '30 min', 'img': 'https://unsplash.com'},
    {'name': 'Long Layered Blowout', 'cat': 'DAME', 'tag': 'DAME • VOLUM', 'desc': 'Myke etasjer i langt hår kombinert med glansfull føn.', 'price': '790 kr', 'time': '60 min', 'img': 'https://unsplash.com'},
    {'name': 'Textured French Crop', 'cat': 'HERRE', 'tag': 'HERRE • TREND', 'desc': 'Kort, strukturert topp med skarp pannelugg.', 'price': '500 kr', 'time': '45 min', 'img': 'https://unsplash.com'},
    {'name': 'Curtain Bangs & Waves', 'cat': 'DAME', 'tag': 'DAME • ELEGANT', 'desc': 'Gardinslugg som rammer inn ansiktet med myke bølger.', 'price': '690 kr', 'time': '45 min', 'img': 'https://unsplash.com'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  void _book(String name, String price, String time) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    DateTime date = DateTime.now().add(const Duration(days: 1));
    TimeOfDay tod = const TimeOfDay(hour: 10, minute: 0);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          title: Text('Bestill: $name', style: const TextStyle(color: Color(0xFFD4AF37))),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Pris: $price • Tid: $time'),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Ditt navn', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Telefon (+47)', border: OutlineInputBorder())),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Dato: ${date.day}.${date.month}.${date.year}'),
                  trailing: const Icon(Icons.calendar_today, color: Color(0xFFD4AF37)),
                  onTap: () async {
                    final p = await showDatePicker(context: ctx, initialDate: date, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 60)));
                    if (p != null) setS(() => date = p);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Tid: ${tod.format(ctx)}'),
                  trailing: const Icon(Icons.access_time, color: Color(0xFFD4AF37)),
                  onTap: () async {
                    final p = await showTimePicker(context: ctx, initialTime: tod);
                    if (p != null) setS(() => tod = p);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
              onPressed: () {
                if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty) return;
                setState(() => bookings.add({'c': nameCtrl.text, 'p': phoneCtrl.text, 's': name, 'pr': price, 'd': '${date.day}.${date.month} kl ${tod.format(ctx)}'}));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Time bekreftet!'), backgroundColor: Colors.green));
              },
              child: const Text('Bekreft'),
            ),
          ],
        ),
      ),
    );
  }

  void _admin() {
    final pin = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Admin PIN', style: TextStyle(color: Color(0xFFD4AF37))),
        content: TextField(controller: pin, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'PIN (1234)')),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
            onPressed: () {
              if (pin.text == '1234') {
                Navigator.pop(ctx);
                showModalBottomSheet(
                  context: context,
                  backgroundColor: const Color(0xFF141414),
                  builder: (_) => ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text('Bestillinger', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
                      const Divider(),
                      if (bookings.isEmpty) const Text('Ingen bestillinger ennå.'),
                      ...bookings.map((b) => ListTile(title: Text('${b['c']} (${b['p']})'), subtitle: Text('${b['s']} • ${b['d']}'), trailing: Text(b['pr']!))),
                    ],
                  ),
                );
              }
            },
            child: const Text('Logg inn'),
          )
        ],
      ),
    );
  }

  Widget _serviceList(String cat) {
    final list = services.where((s) => s['cat'] == cat).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final s = list[i];
        return Card(
          color: const Color(0xFF1A1A1A),
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              SizedBox(width: 95, height: 105, child: Image.network(s['img']!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.content_cut, color: Color(0xFFD4AF37)))),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(s['sub']!, style: const TextStyle(color: Colors.grey, fontSize: 12), maxLines: 2),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${s['price']} • ${s['time']}', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13)),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 12)),
                            onPressed: () => _book(s['name']!, s['price']!, s['time']!),
                            child: const Text('Bestill', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _catalogTab() {
    final list = _filter == 'ALLE' ? catalog : catalog.where((c) => c['cat'] == _filter).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['ALLE', 'HERRE', 'DAME'].map((f) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(f == 'ALLE' ? 'Alle' : (f == 'HERRE' ? 'Herre' : 'Dame')),
                selected: _filter == f,
                selectedColor: const Color(0xFFD4AF37),
                labelStyle: TextStyle(color: _filter == f ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                onSelected: (_) => setState(() => _filter = f),
              ),
            )).toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final c = list[i];
              return Card(
                color: const Color(0xFF1A1A1A),
                margin: const EdgeInsets.only(bottom: 16),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 200, width: double.infinity, child: Image.network(c['img']!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.content_cut, size: 40))),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c['tag']!, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11, fontWeight: FontWeight.bold)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(c['name']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text(c['price']!, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(c['desc']!, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
                              onPressed: () => _book(c['name']!, c['price']!, c['time']!),
                              child: const Text('Velg denne frisyren & Bestill', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF141414),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Elin's Frisør", style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            Text("Herre & Damefrisør • Sentralt på Jæren", style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [IconButton(icon: const Icon(Icons.admin_panel_settings, color: Color(0xFFD4AF37)), onPressed: _admin)],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFFD4AF37),
          labelColor: const Color(0xFFD4AF37),
          tabs: const [Tab(text: 'HERREFRISØR'), Tab(text: 'DAMEFRISØR'), Tab(text: 'KATALOG'), Tab(text: 'OM OSS')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _serviceList('HERRE'),
          _serviceList('DAME'),
          _catalogTab(),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Elin's Frisør - Jæren", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
                SizedBox(height: 10),
                Text("Profesjonell herre- og damefrisør sentralt på Jæren (4352 Kleppe).\n\nÅpningstider:\nMan - Fre: 09:00 - 18:00\nLørdag: 10:00 - 15:00", style: TextStyle(height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
