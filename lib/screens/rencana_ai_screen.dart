
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/gemini_service.dart';
import '../main.dart';
import 'hasil_jadwal_screen.dart';

class RencanaAiScreen extends StatefulWidget {
  final String? initialDestination;

  const RencanaAiScreen({
    super.key,
    this.initialDestination,
  });

  @override
  State<RencanaAiScreen> createState() => _RencanaAiScreenState();
}

class _RencanaAiScreenState extends State<RencanaAiScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  String _namaPengguna = 'Pengguna';
  String? _fotoProfilUrl;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _sky => _isDark ? const Color(0xFF101E29) : const Color(0xFFEAF4FB);
  Color get _ocean => _isDark ? const Color(0xFF70B9D8) : const Color(0xFF0B4A6F);
  Color get _coral => _isDark ? const Color(0xFFFF8B7D) : const Color(0xFFFF6B5A);
  Color get _coralSoft => _isDark ? const Color(0xFF493532) : const Color(0xFFFFF0ED);
  Color get _textMuted => _isDark ? const Color(0xFFA6B8C5) : const Color(0xFF7B8790);
  Color get _surface => _isDark ? const Color(0xFF1B2D3A) : Colors.white;
  // State Form
  late final TextEditingController _destinasiController;

  DateTime _tanggalMulai = DateTime(2026, 11, 12);
  DateTime _tanggalSelesai = DateTime(2026, 11, 14);
  int _jumlahOrang = 1;

  TimeOfDay _jamMulai = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _jamSelesai = const TimeOfDay(hour: 20, minute: 30);
  bool _aturJamBerbeda = false;

  List<Map<String, dynamic>> _jadwalPerHari = [];

  double _anggaran = 1500000;
  String _preferensiMenginap = 'Homestay / hostel · 2 malam';

  final TextEditingController _titikMulaiController =
      TextEditingController();

  final TextEditingController _kebutuhanKhususController =
      TextEditingController();

  final List<String> _minat = [
    'Budaya',
    'Kuliner',
    'Alam',
    'Sejarah',
    'Rekreasi populer'
  ];

  final List<String> _selectedMinat = ['Budaya', 'Kuliner'];

  final List<String> _tempo = ['Santai', 'Seimbang', 'Padat'];
  String _selectedTempo = 'Santai';

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _destinasiController = TextEditingController(
      text: widget.initialDestination ?? '',
    );
    _generateJadwal();
    _muatProfilPengguna();
  }

  Future<void> _muatProfilPengguna() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final metadata = user.userMetadata ?? {};
    final fallbackName = (metadata['full_name'] ?? metadata['name'] ??
            user.email?.split('@').first ?? 'Pengguna')
        .toString();

    try {
      final profile = await _supabase
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;
      final dbName = profile?['full_name']?.toString().trim();
      final avatar = profile?['avatar_url']?.toString().trim();
      setState(() {
        _namaPengguna = (dbName != null && dbName.isNotEmpty)
            ? dbName
            : fallbackName;
        _fotoProfilUrl = (avatar != null && avatar.isNotEmpty) ? avatar : null;
      });
    } catch (e) {
      debugPrint('Gagal memuat profil pada Rencana AI: $e');
      if (!mounted) return;
      setState(() => _namaPengguna = fallbackName);
    }
  }

  String get _inisialPengguna {
    final nama = _namaPengguna.trim();
    return nama.isEmpty ? 'P' : nama.substring(0, 1).toUpperCase();
  }

  void _generateJadwal() {
    int durasiHari =
        _tanggalSelesai.difference(_tanggalMulai).inDays + 1;

    _jadwalPerHari = List.generate(durasiHari, (index) {
      return {
        'tanggal': _tanggalMulai.add(Duration(days: index)),
        'jamMulai': const TimeOfDay(hour: 8, minute: 0),
        'jamSelesai': index == durasiHari - 1
            ? const TimeOfDay(hour: 16, minute: 0)
            : const TimeOfDay(hour: 20, minute: 30),
      };
    });
  }

  String _formatTanggal(DateTime date) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];

    return '${date.day} ${bulan[date.month - 1]} ${date.year}';
  }

  String _formatJam(TimeOfDay time) {
    final jam = time.hour.toString().padLeft(2, '0');
    final menit = time.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  Future<void> _pilihTanggal(bool isMulai) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: _ocean,
            secondary: _coral,
            surface: _surface,
          ),
        ),
        child: child!,
      ),
      initialDate: isMulai ? _tanggalMulai : _tanggalSelesai,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        if (isMulai) {
          _tanggalMulai = picked;

          if (_tanggalSelesai.isBefore(_tanggalMulai)) {
            _tanggalSelesai = _tanggalMulai;
          }
        } else {
          _tanggalSelesai = picked;
        }

        _generateJadwal();
      });
    }
  }

  Future<void> _pilihJam(bool isMulai) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isMulai ? _jamMulai : _jamSelesai,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          alwaysUse24HourFormat: true,
        ),
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: _ocean,
              secondary: _coral,
              surface: _surface,
            ),
          ),
          child: child!,
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        if (isMulai) {
          _jamMulai = picked;
        } else {
          _jamSelesai = picked;
        }
      });
    }
  }

  Future<void> _pilihJamHari(int index, bool isMulai) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isMulai
          ? _jadwalPerHari[index]['jamMulai']
          : _jadwalPerHari[index]['jamSelesai'],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          alwaysUse24HourFormat: true,
        ),
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: _ocean,
              secondary: _coral,
              surface: _surface,
            ),
          ),
          child: child!,
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        if (isMulai) {
          _jadwalPerHari[index]['jamMulai'] = picked;
        } else {
          _jadwalPerHari[index]['jamSelesai'] = picked;
        }
      });
    }
  }

  // =========================================
  // SUSUN RENCANA AI
  // =========================================

  Future<void> _susunRencanaAI() async {
    final destinasi = _destinasiController.text.trim();

    if (destinasi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan isi destinasi perjalanan terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    if (_selectedMinat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu minat perjalanan.'),
        ),
      );
      return;
    }

    final int durasiHari =
        _tanggalSelesai.difference(_tanggalMulai).inDays + 1;

    if (durasiHari < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal perjalanan tidak valid.'),
        ),
      );
      return;
    }

    // Konversi TimeOfDay menjadi teks HH:mm agar dapat dikirim sebagai JSON.
    // Jika pengaturan jam berbeda dimatikan, semua hari mengikuti jam global.
    final List<Map<String, dynamic>> jadwalUntukAI =
        List.generate(durasiHari, (index) {
      final tanggal = _tanggalMulai.add(Duration(days: index));

      final TimeOfDay mulai;
      final TimeOfDay selesai;

      if (_aturJamBerbeda && index < _jadwalPerHari.length) {
        mulai = _jadwalPerHari[index]['jamMulai'] as TimeOfDay;
        selesai = _jadwalPerHari[index]['jamSelesai'] as TimeOfDay;
      } else {
        mulai = _jamMulai;
        selesai = _jamSelesai;
      }

      return {
        'tanggal': _formatTanggal(tanggal),
        'jamMulai': _formatJam(mulai),
        'jamSelesai': _formatJam(selesai),
      };
    });

    // Kolom titik awal juga memuat transportasi, dipisahkan dengan tanda ·.
    final String keteranganTitikMulai =
        _titikMulaiController.text.trim();

    final List<String> bagianTitik =
        keteranganTitikMulai.split('·');

    final String titikMulai = bagianTitik.first.trim().isEmpty
        ? 'Tidak ditentukan'
        : bagianTitik.first.trim();

    final String transportasi = bagianTitik.length > 1 &&
            bagianTitik.skip(1).join('·').trim().isNotEmpty
        ? bagianTitik.skip(1).join('·').trim()
        : 'Tidak ditentukan';

    // Jumlah malam mengikuti durasi perjalanan.
    final int jumlahMalam = durasiHari - 1;

    final String preferensiMenginap =
        _preferensiMenginap.replaceAll(
      RegExp(r'\d+\s*malam'),
      '$jumlahMalam malam',
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(
          color: _ocean,
        ),
      ),
    );

    try {
      final hasil = await GeminiService.generateItinerary(
        destinasi: destinasi,
        tanggalMulai: _formatTanggal(_tanggalMulai),
        tanggalSelesai: _formatTanggal(_tanggalSelesai),
        jumlahHari: durasiHari,
        jumlahOrang: _jumlahOrang,
        anggaran: _anggaran,
        minat: List<String>.from(_selectedMinat),
        tempo: _selectedTempo,

        // Pengaturan waktu.
        jamMulai: _formatJam(_jamMulai),
        jamSelesai: _formatJam(_jamSelesai),
        jadwalPerHari: jadwalUntukAI,

        // Preferensi perjalanan.
        preferensiMenginap: preferensiMenginap,
        titikMulai: titikMulai,
        transportasi: transportasi,

        // Kebutuhan khusus.
        kebutuhanKhusus:
            _kebutuhanKhususController.text.trim().isEmpty
                ? 'Tidak ada kebutuhan khusus.'
                : _kebutuhanKhususController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HasilJadwalScreen(
            hasilItinerary: hasil,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }

  @override
  void dispose() {
    _destinasiController.dispose();
    _titikMulaiController.dispose();
    _kebutuhanKhususController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int durasiHari =
        _tanggalSelesai.difference(_tanggalMulai).inDays + 1;

    return Scaffold(
      backgroundColor: _sky,
      body: Stack(
        children: [
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Image.asset(
                'lib/assets/images/header.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    ColoredBox(color: _sky),
              ),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(color: _sky.withOpacity(0.88)),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
          children: [
            // ==========================================
            // 1. HEADER DENGAN GAMBAR PERJALANAN
            // ==========================================

            Stack(
              children: [
                // Background image
                Container(
                  height: 300,
                  width: double.infinity,
                  color: _ocean,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
                    child: Image.asset(
                      'lib/assets/images/header.jpg',
                      width: double.infinity,
                      height: 300,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      errorBuilder: (context, error, stackTrace) =>
                          ColoredBox(color: _ocean),
                    ),
                  ),
                ),

                // Overlay hijau transparan
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF0B4A6F).withOpacity(0.46),
                        const Color(0xFF0B4A6F).withOpacity(0.24),
                        const Color(0xFFEAF4FB).withOpacity(0.22),
                      ],
                    ),
                  ),
                ),

                // Konten header
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.38),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      Icons.arrow_back,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const MainNavigation(),
                                        ),
                                        (route) => false,
                                      );
                                    },
                                  ),
                                  const Spacer(),
                                  const Text(
                                    'Rencana AI',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: _surface,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _ocean.withOpacity(0.55),
                                        width: 1.5,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    alignment: Alignment.center,
                                    child: (_fotoProfilUrl != null)
                                        ? Image.network(
                                            _fotoProfilUrl!,
                                            width: 42,
                                            height: 42,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stack) =>
                                                Center(
                                              child: Text(
                                                _inisialPengguna,
                                                style: TextStyle(
                                                  color: _ocean,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          )
                                        : Text(
                                            _inisialPengguna,
                                            style: TextStyle(
                                              color: _ocean,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'CERITAKAN GAYA JALANMU',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white70,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Perjalananmu,\naturanmu.',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Isi preferensimu. AI bantu menyusun rute harian.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ==========================================
            // 2. KONTEN UTAMA
            // ==========================================

            Transform.translate(
              offset: const Offset(0, -40),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CARD PREFERENSI
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _surface.withOpacity(_isDark ? 0.96 : 0.90),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _ocean.withOpacity(_isDark ? 0.30 : 0.12),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _ocean.withOpacity(0.08),
                                blurRadius: 18,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _coralSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.auto_awesome,
                              color: _ocean,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _destinasiController.text.trim().isEmpty
                                      ? 'Rencana perjalanan'
                                      : 'Jelajah ${_destinasiController.text.trim()}',
                                  style: TextStyle(
                                    color: _ocean,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${_formatTanggal(_tanggalMulai)} - ${_formatTanggal(_tanggalSelesai)} · $durasiHari hari · $_jumlahOrang orang',
                                  style: TextStyle(
                                    color: _textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: Colors.grey,
                          ),
                        ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // SECTION 1
                    _buildSectionTitle('1', 'Mau ke mana & kapan?'),
                    const SizedBox(height: 16),

                    _buildInputLabel('Destinasi tujuan'),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TextField(
                        controller: _destinasiController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          icon: Icon(
                            Icons.location_on_outlined,
                            color: _ocean,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pilihTanggal(true),
                            child: _buildDateField(
                              'Tanggal mulai',
                              _formatTanggal(_tanggalMulai),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pilihTanggal(false),
                            child: _buildDateField(
                              'Tanggal selesai',
                              _formatTanggal(_tanggalSelesai),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '$durasiHari hari, ${durasiHari - 1} malam',
                      style: TextStyle(
                        fontSize: 12,
                        color: _ocean,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildInputLabel('Siapa yang ikut?'),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Peserta · $_jumlahOrang orang dewasa',
                            style: TextStyle(fontSize: 14),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.remove_circle_outline,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                                onPressed: () {
                                  if (_jumlahOrang > 1) {
                                    setState(() => _jumlahOrang--);
                                  }
                                },
                              ),
                              Text(
                                '$_jumlahOrang',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.add_circle_outline,
                                  color: _ocean,
                                  size: 20,
                                ),
                                onPressed: () =>
                                    setState(() => _jumlahOrang++),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // SECTION 2
                    _buildSectionTitle('2', 'Jam mulai tiap hari'),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pilihJam(true),
                            child: _buildDateField(
                              'Jam mulai',
                              _jamMulai.format(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pilihJam(false),
                            child: _buildDateField(
                              'Jam selesai',
                              _jamSelesai.format(context),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _surface.withOpacity(_isDark ? 0.98 : 0.92),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _ocean.withOpacity(_isDark ? 0.30 : 0.12),
                            ),
                          ),
                          child: Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Atur jam berbeda tiap hari',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Switch(
                                value: _aturJamBerbeda,
                                onChanged: (val) => setState(
                                  () => _aturJamBerbeda = val,
                                ),
                                activeColor: _coral,
                              ),
                            ],
                          ),
                          if (_aturJamBerbeda) ...[
                            const SizedBox(height: 12),
                            ..._jadwalPerHari.asMap().entries.map((entry) {
                              int index = entry.key;
                              var hari = entry.value;
                              DateTime tanggal = hari['tanggal'];

                              String tglFormat =
                                  "${tanggal.day} ${[
                                'JAN',
                                'FEB',
                                'MAR',
                                'APR',
                                'MEI',
                                'JUN',
                                'JUL',
                                'AGU',
                                'SEP',
                                'OKT',
                                'NOV',
                                'DES'
                              ][tanggal.month - 1]}";

                              String namaHari = [
                                'Senin',
                                'Selasa',
                                'Rabu',
                                'Kamis',
                                'Jumat',
                                'Sabtu',
                                'Minggu'
                              ][tanggal.weekday - 1];

                              return Column(
                                children: [
                                  _buildDayRow(
                                    tglFormat,
                                    'Hari ${index + 1} · $namaHari',
                                    hari['jamMulai'].format(context),
                                    hari['jamSelesai'].format(context),
                                    onTapMulai: () =>
                                        _pilihJamHari(index, true),
                                    onTapSelesai: () =>
                                        _pilihJamHari(index, false),
                                  ),
                                  if (index != _jadwalPerHari.length - 1)
                                    const Divider(height: 24),
                                ],
                              );
                            }).toList(),
                          ],
                          ],
                        ),
                      ),
                    ),
                    ),

                    const SizedBox(height: 32),

                    // SECTION 3
                    _buildSectionTitle(
                      '3',
                      'Nyaman di anggaran berapa?',
                    ),
                    const SizedBox(height: 16),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _surface.withOpacity(_isDark ? 0.98 : 0.92),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _ocean.withOpacity(_isDark ? 0.30 : 0.12),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total anggaran seluruh peserta',
                            style: TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                          ),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                currencyFormatter.format(_anggaran),
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: _ocean,
                                ),
                              ),
                              Text(
                                '/ $durasiHari hari',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _anggaran,
                            min: 500000,
                            max: 50000000,
                            divisions: 99,
                            activeColor: _coral,
                            onChanged: (val) =>
                                setState(() => _anggaran = val),
                          ),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Rp500 rb',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _textMuted,
                                ),
                              ),
                              Text(
                                'Rp50 Jt',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          _buildInputLabel('Preferensi menginap'),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _sky,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: _preferensiMenginap,
                                icon: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Colors.grey,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value:
                                        'Homestay / hostel · 2 malam',
                                    child: Text(
                                      'Homestay / hostel · 2 malam',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Hotel bintang 3 · 2 malam',
                                    child: Text(
                                      'Hotel bintang 3 · 2 malam',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Hotel bintang 5 · 2 malam',
                                    child: Text(
                                      'Hotel bintang 5 · 2 malam',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                                onChanged: (String? newValue) {
                                  if (newValue != null) {
                                    setState(() =>
                                        _preferensiMenginap = newValue);
                                  }
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Termasuk penginapan, makan, tiket, dan transportasi lokal. Tidak termasuk biaya perjalanan menuju dan pulang dari destinasi.',
                            style: TextStyle(
                              fontSize: 10,
                              color: _textMuted,
                            ),
                          ),
                        ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // SECTION 4
                    _buildSectionTitle(
                      '4',
                      'Pilih ritme & kesukaannya',
                    ),
                    const SizedBox(height: 16),

                    _buildInputLabel(
                      'Yang ingin kamu eksplor · pilih lebih dari satu',
                    ),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _minat.map((item) {
                        bool isSelected =
                            _selectedMinat.contains(item);

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedMinat.remove(item);
                              } else {
                                _selectedMinat.add(item);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _coral
                                  : _surface,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: isSelected
                                    ? _coral
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              item,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : _ocean,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    _buildInputLabel('Tempo perjalanan'),

                    Row(
                      children: _tempo.map((item) {
                        bool isSelected = _selectedTempo == item;

                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedTempo = item),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _coral
                                  : _surface,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: isSelected
                                    ? _coral
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              item,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : _ocean,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    _buildInputLabel('Titik mulai & transport lokal'),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TextField(
                        controller: _titikMulaiController,
                        decoration: InputDecoration(
                          icon: Icon(
                            Icons.directions_run,
                            color: _ocean,
                            size: 20,
                          ),
                          border: InputBorder.none,
                          hintText:
                              'Contoh: pusat kota Padang · mobil sewa',
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildInputLabel('Ada kebutuhan khusus?'),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TextField(
                        controller: _kebutuhanKhususController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText:
                              'Contoh: hindari aktivitas ekstrem, cari makanan lokal, dan beri jeda istirahat.',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: _textMuted,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _coralSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: _ocean,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'AI menyusun usulan, kamu yang menentukan. Waktu kunjungan dan biaya tetap perlu dicek kembali.',
                              style: TextStyle(
                                fontSize: 12,
                                color: _ocean,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // TOMBOL SUSUN
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _susunRencanaAI,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _coral,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 5,
                          shadowColor:
                              _coral.withOpacity(0.35),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Susun rencana AI',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WIDGET HELPER
  // ==========================================

  Widget _buildSectionTitle(String number, String title) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _ocean,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: _ocean,
          ),
        ),
      ],
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: _textMuted,
        ),
      ),
    );
  }

  Widget _buildDateField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel(label),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                Icons.calendar_month,
                color: _ocean,
                size: 18,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDayRow(
    String date,
    String day,
    String jamMulai,
    String jamSelesai, {
    VoidCallback? onTapMulai,
    VoidCallback? onTapSelesai,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: _coralSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  date.split(' ')[0],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: _ocean,
                  ),
                ),
                Text(
                  date.split(' ')[1],
                  style: TextStyle(
                    fontSize: 10,
                    color: _ocean,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    GestureDetector(
                      onTap: onTapMulai,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _coralSoft,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Mulai $jamMulai',
                          style: TextStyle(
                            fontSize: 10,
                            color: _ocean,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '·',
                      style: TextStyle(fontSize: 10),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onTapSelesai,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _coralSoft,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Selesai $jamSelesai',
                          style: TextStyle(
                            fontSize: 10,
                            color: _ocean,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: _coralSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.edit,
                  size: 12,
                  color: _ocean,
                ),
                SizedBox(width: 4),
                Text(
                  'Ubah',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _ocean,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
