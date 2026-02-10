import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const SofrasofraPazarApp());

class SofrasofraPazarApp extends StatelessWidget {
  const SofrasofraPazarApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFFFFB300),
    ),
    home: const PazarYeriAnaSayfa(),
  );
}

class PazarYeriAnaSayfa extends StatefulWidget {
  const PazarYeriAnaSayfa({super.key});
  @override
  State<PazarYeriAnaSayfa> createState() => _PazarYeriAnaSayfaState();
}

class _PazarYeriAnaSayfaState extends State<PazarYeriAnaSayfa> {
  String seciliKategori = "Ev Yemekleri";
  final List<String> kategoriler = const [
    "Ev Yemekleri",
    "Çikolata & Tatlı",
    "Süt Ürünleri",
    "Turşu & Reçel",
    "Bahçe Ürünleri",
    "Baharat & Sos",
    "Mutfak Eşyaları",
  ];

  // Dükkan verileri ve onlara özel başlangıç yorumları
  final List<Map<String, dynamic>> tumSefler = [
    {
      "ad": "Şef Elif'in Mutfağı",
      "brans": "Ev Yemekleri",
      "resim":
          "https://images.unsplash.com/photo-1556910103-1c02745aae4d?w=500",
      "yorumlar": ["Mantısı efsane!", "Anne eli değmiş gibi."],
      "tel": "905000000000",
    },
    {
      "ad": "Artizan Çikolata Atölyesi",
      "brans": "Çikolata & Tatlı",
      "resim":
          "https://images.unsplash.com/photo-1515516089376-88db1e26e9c0?w=500",
      "yorumlar": ["Bitter çikolatası harika."],
      "tel": "905000000000",
    },
    {
      "ad": "Mandıradan Taze",
      "brans": "Süt Ürünleri",
      "resim":
          "https://images.unsplash.com/photo-1528750997573-59b89d56f4f7?w=500",
      "yorumlar": ["Manda sütü çok kaymaklı."],
      "tel": "905000000000",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtrelenmisSefler = tumSefler
        .where((sef) => sef["brans"] == seciliKategori)
        .toList();
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "SOFRASOFRA PAZAR",
          style: TextStyle(
            color: Color(0xFFFFB300),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: kategoriler.length,
                itemBuilder: (context, index) {
                  bool isActive = seciliKategori == kategoriler[index];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => seciliKategori = kategoriler[index]),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFFFFB300).withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFFFB300),
                          width: isActive ? 2.5 : 0.8,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          kategoriler[index],
                          style: TextStyle(
                            color: isActive
                                ? const Color(0xFFFFB300)
                                : Colors.white70,
                            fontSize: 11,
                            fontWeight: isActive
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: filtrelenmisSefler.length,
              itemBuilder: (context, index) =>
                  _dukkanKart(context, filtrelenmisSefler[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dukkanKart(BuildContext context, Map<String, dynamic> sef) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DukkanDetaySayfasi(sefVerisi: sef),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(25),
              ),
              child: Image.network(
                sef["resim"],
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            ListTile(
              title: Text(
                sef["ad"],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                sef["brans"],
                style: const TextStyle(color: Color(0xFFFFB300), fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DukkanDetaySayfasi extends StatefulWidget {
  final Map<String, dynamic> sefVerisi;
  const DukkanDetaySayfasi({super.key, required this.sefVerisi});
  @override
  State<DukkanDetaySayfasi> createState() => _DukkanDetaySayfasiState();
}

class _DukkanDetaySayfasiState extends State<DukkanDetaySayfasi> {
  final TextEditingController _siparisController = TextEditingController();
  final TextEditingController _yorumController = TextEditingController();

  // Gerçek WhatsApp Ateşleme Motoru
  Future<void> _whatsappGonder(String mesaj) async {
    final String tel = widget.sefVerisi["tel"];
    final Uri url = Uri.parse(
      "https://wa.me/$tel?text=${Uri.encodeComponent(mesaj)}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("WhatsApp başlatılamadı!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.rate_review,
              color: Color(0xFFFFB300),
              size: 28,
            ),
            onPressed: () => _yorumPenceresi(context),
          ),
          const SizedBox(width: 10),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                widget.sefVerisi["resim"],
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.sefVerisi["ad"],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "SİPARİŞ NOTUNUZ (ŞEFE ÖZEL)",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _siparisController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Örn: 2 porsiyon mantı, acısız olsun...",
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      if (_siparisController.text.isNotEmpty) {
                        String mesaj =
                            "Merhaba ${widget.sefVerisi["ad"]}! Sofrasofra'dan siparişim var:\n\n${_siparisController.text}";
                        _whatsappGonder(mesaj);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Lütfen önce sipariş notunuzu yazın!",
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFB300),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      "WHATSAPP İLE SİPARİŞİ TAMAMLA",
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    "MÜŞTERİ YORUMLARI (YAYINDA)",
                    style: TextStyle(
                      color: Color(0xFFFFB300),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Column(
                    children: (widget.sefVerisi["yorumlar"] as List)
                        .map(
                          (y) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Text(
                              y,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _yorumPenceresi(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1C),
        title: const Text(
          "DENEYİMİNİ MÜHÜRLE",
          style: TextStyle(color: Color(0xFFFFB300)),
        ),
        content: TextField(
          controller: _yorumController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: "Yorumunuzu buraya yazın...",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İPTAL"),
          ),
          ElevatedButton(
            onPressed: () {
              if (_yorumController.text.isNotEmpty) {
                setState(() {
                  widget.sefVerisi["yorumlar"].insert(0, _yorumController.text);
                  _yorumController.clear();
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB300),
            ),
            child: const Text("YAYINLA", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}
