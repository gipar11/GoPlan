
import 'package:flutter/material.dart';

import '../data/data_destinasi.dart';
import '../data/penyimpanan_lokal.dart';
import 'rencana_ai_screen.dart';

class DetailDestinasiScreen extends StatefulWidget {
  final String namaDestinasi;
  final Map<String, dynamic>? dataDestinasi;

  const DetailDestinasiScreen({super.key, this.namaDestinasi = 'Taman Sari', this.dataDestinasi});

  @override
  State<DetailDestinasiScreen> createState() =>
      _DetailDestinasiScreenState();
}

class _DetailDestinasiScreenState
    extends State<DetailDestinasiScreen> {
  static const Color background = Color(0xFFFFF5F7);
  static const Color primary = Color(0xFF0B4A6F);
  static const Color accent = Color(0xFFFF6B5A);
  static const Color muted = Color(0xFF858585);
  static const Color softPink = Color(0xFFFFE9ED);

  int _selectedTabIndex = 0;
  bool _isSaved = false;

  final List<String> _tabs = [
    'Ikhtisar',
    'Atraksi',
    'Aktivitas',
  ];

  @override
  Widget build(BuildContext context) {
    final data = widget.dataDestinasi ?? DataDestinasi.detail[widget.namaDestinasi];

    if (data == null) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          foregroundColor: primary,
          elevation: 0,
          title: const Text('Destinasi tidak tersedia'),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Informasi detail destinasi ini belum tersedia. Coba pilih destinasi lain.',
              textAlign: TextAlign.center,
              style: TextStyle(color: primary),
            ),
          ),
        ),
      );
    }

    final ukuranLayar = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 115),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHero(data),

                Transform.translate(
                  offset: const Offset(0, -25),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.fromLTRB(
                      20, 22, 20, 25,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(27),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.07),
                          blurRadius: 22,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // LOKASI
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: accent,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                data['lokasi'] ?? '',
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 5),

                        // NAMA DESTINASI
                        Text(
                          widget.namaDestinasi,
                          style: const TextStyle(
                            color: primary,
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            letterSpacing: -0.7,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // INFORMASI KUNJUNGAN
                        _buildVisitInformation(data),

                        const SizedBox(height: 21),

                        // TAB MENU
                        _buildTabs(),

                        const SizedBox(height: 22),

                        // KONTEN TAB
                        _buildTabContent(data, ukuranLayar),

                        const SizedBox(height: 22),

                        // TIPS DESTINASI
                        _buildTips(data),

                        const SizedBox(height: 23),

                        // ATRAKSI POPULER
                        _buildPopularAttractions(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // TOMBOL AKSI BAGIAN BAWAH
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomAction(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage(String imagePath) {
    final path = imagePath.trim();
    final isNetworkImage =
        path.startsWith('https://') || path.startsWith('http://');

    Widget placeholder() {
      return Container(
        color: softPink,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: primary,
          size: 45,
        ),
      );
    }

    if (path.isEmpty) return placeholder();

    if (isNetworkImage) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder(),
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => placeholder(),
    );
  }

  // FOTO UTAMA
  Widget _buildHero(Map<String, dynamic> data) {
    return SizedBox(
      height: 310,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildHeroImage(data['gambar']?.toString() ?? ''),

          // GRADASI FOTO
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.25),
                  Colors.transparent,
                  Colors.black.withOpacity(0.12),
                ],
              ),
            ),
          ),

          // TOMBOL KEMBALI
          Positioned(
            top: 0,
            left: 18,
            child: SafeArea(
              child: _buildCircleButton(
                icon: Icons.arrow_back,
                onTap: () => Navigator.pop(context),
              ),
            ),
          ),

          // TOMBOL FAVORIT
          Positioned(
            top: 0,
            right: 18,
            child: SafeArea(
              child: _buildCircleButton(
                icon: _isSaved
                    ? Icons.favorite
                    : Icons.favorite_border,
                iconColor: _isSaved ? accent : primary,
                onTap: _simpanDestinasi,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = primary,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            color: iconColor,
            size: 21,
          ),
        ),
      ),
    );
  }

  // SIMPAN FAVORIT
  Future<void> _simpanDestinasi() async {
    await PenyimpananLokal.tambahBookmark(
      widget.namaDestinasi,
    );

    if (!mounted) return;

    setState(() {
      _isSaved = !_isSaved;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isSaved
              ? '${widget.namaDestinasi} disimpan!'
              : 'Status favorit diperbarui.',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: primary,
      ),
    );
  }

  // INFORMASI TIKET, JAM, DURASI
  Widget _buildVisitInformation(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 13,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildInfoItem(
              Icons.confirmation_number_outlined,
              data['tiket'] ?? 'Cek tarif resmi',
              'Tiket',
            ),
          ),
          _buildDivider(),
          Expanded(
            child: _buildInfoItem(
              Icons.access_time,
              data['jam'] ?? 'Cek jadwal resmi',
              'Jam buka',
            ),
          ),
          _buildDivider(),
          Expanded(
            child: _buildInfoItem(
              Icons.directions_walk,
              data['durasi'] ?? 'Menyesuaikan',
              'Durasi',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          color: primary,
          size: 19,
        ),
        const SizedBox(height: 7),
        Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: primary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 38,
      color: Colors.black.withOpacity(0.08),
    );
  }

  // TAB MENU
  Widget _buildTabs() {
    return Row(
      children: List.generate(
        _tabs.length,
        (index) {
          final selected = _selectedTabIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 7),
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 5,
                ),
                decoration: BoxDecoration(
                  color: selected ? primary : const Color(0xFFF3F4F4),
                  borderRadius: BorderRadius.circular(25),
                ),
                alignment: Alignment.center,
                child: Text(
                  _tabs[index],
                  style: TextStyle(
                    color: selected ? Colors.white : primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // KONTEN TAB
  Widget _buildTabContent(
    Map<String, dynamic> data,
    double screenWidth,
  ) {
    if (_selectedTabIndex == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang ${widget.namaDestinasi}',
            style: const TextStyle(
              color: primary,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data['deskripsi'] ?? '',
            style: const TextStyle(
              color: muted,
              fontSize: 13,
              height: 1.65,
            ),
          ),
        ],
      );
    }

    if (_selectedTabIndex == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Atraksi destinasi',
            style: TextStyle(
              color: primary,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Jelajahi tempat-tempat menarik di sekitar destinasi ini.',
            style: TextStyle(
              color: muted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          _buildPopularAttractions(),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aktivitas wisata',
          style: TextStyle(
            color: primary,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Nikmati pengalaman menjelajahi destinasi dan lingkungan sekitarnya.',
          style: TextStyle(
            color: muted,
            fontSize: 13,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  // KARTU TIPS
  Widget _buildTips(Map<String, dynamic> data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: softPink,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: accent,
            size: 23,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              data['tips'] ?? 'Persiapkan perjalanan sebelum berkunjung.',
              style: const TextStyle(
                color: primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ATRAKSI POPULER YANG DISESUAIKAN DENGAN WILAYAH DESTINASI
  Widget _buildPopularAttractions() {
    final List<Map<String, String>> attractions;
    final nama = widget.namaDestinasi.toLowerCase();

    if (nama.contains('sumatera') ||
        nama.contains('gadang') ||
        nama.contains('toba')) {
      attractions = [
        {
          'name': 'Jam Gadang',
          'image': 'lib/assets/images/jam_gadang.jpg',
        },
        {
          'name': 'Rumah Gadang',
          'image': 'lib/assets/images/rumah_gadang.jpg',
        },
        {
          'name': 'Danau Toba',
          'image': 'lib/assets/images/danau_toba.jpg',
        },
      ];
    } else if (nama.contains('bali') || nama.contains('ubud')) {
      attractions = [
        {'name': 'Ubud', 'image': 'lib/assets/images/ubud.jpg'},
      ];
    } else if (nama.contains('papua') || nama.contains('raja ampat')) {
      attractions = [
        {'name': 'Raja Ampat', 'image': 'lib/assets/images/raja_ampat.jpg'},
      ];
    } else if (nama.contains('labuan')) {
      attractions = [
        {
          'name': 'Labuan Bajo',
          'image': 'lib/assets/images/labuan_bajo.jpg',
        },
      ];
    } else {
      attractions = [
        {'name': 'Bromo', 'image': 'lib/assets/images/bromo.jpg'},
        {
          'name': 'Taman Sari',
          'image': 'lib/assets/images/taman_sari.jpg',
        },
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Destinasi terkait',
          style: TextStyle(
            color: primary,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 112,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: attractions
                .map(
                  (item) => _buildAttractionCard(
                    item['name']!,
                    item['image']!,
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAttractionCard(
    String title,
    String imagePath,
  ) {
    return Container(
      width: 125,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
          onError: (_, __) {},
        ),
      ),
      child: Container(
        alignment: Alignment.bottomLeft,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.75),
            ],
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  // BOTTOM ACTION BAR
  // Tombol tambah dihapus karena fungsinya sama dengan favorit.
  // Tombol utama langsung membuka formulir Rencana AI dengan destinasi terisi.
  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 49,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RencanaAiScreen(
                    initialDestination: widget.namaDestinasi,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Rencanakan di sini',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 17),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
