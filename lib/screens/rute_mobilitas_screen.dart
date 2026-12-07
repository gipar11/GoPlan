
import 'package:flutter/material.dart';
import '../data/rencana_service.dart';

class RuteMobilitasScreen extends StatefulWidget {
  final Map<String, dynamic>? hasilItinerary;

  const RuteMobilitasScreen({
    super.key,
    this.hasilItinerary,
  });

  @override
  State<RuteMobilitasScreen> createState() =>
      _RuteMobilitasScreenState();
}

class _RuteMobilitasScreenState extends State<RuteMobilitasScreen> {
  // Warna mengikuti tema aplikasi.
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _isDark ? const Color(0xFF101E29) : const Color(0xFFEAF4FB);

  Color get _surface =>
      _isDark ? const Color(0xFF1B2D3A) : Colors.white;

  Color get _primary =>
      _isDark ? const Color(0xFF70B9D8) : const Color(0xFF0B4A6F);

  Color get _secondary =>
      _isDark ? const Color(0xFF243B4C) : const Color(0xFFDCEBF4);

  Color get _textDark =>
      _isDark ? const Color(0xFFF1F6FA) : const Color(0xFF243B4A);

  Color get _textMuted =>
      _isDark ? const Color(0xFFA6B8C5) : const Color(0xFF8496A3);

  int _selectedDayIndex = 0;
  String _transportasi = 'Ojek + jalan kaki';

  Map<String, dynamic>? _dataItinerary;
  bool _sedangMemuat = false;
  String? _pesanError;

  final List<String> _pilihanTransportasi = [
    'Ojek + jalan kaki',
    'Kendaraan pribadi',
    'Transportasi umum',
    'Jalan kaki',
  ];

  @override
  void initState() {
    super.initState();

    if (widget.hasilItinerary != null &&
        widget.hasilItinerary!.isNotEmpty) {
      _dataItinerary =
          Map<String, dynamic>.from(widget.hasilItinerary!);
    } else {
      _muatRencanaTerbaru();
    }
  }

  Future<void> _muatRencanaTerbaru() async {
    if (!mounted) return;

    setState(() {
      _sedangMemuat = true;
      _pesanError = null;
    });

    try {
      final semuaRencana =
          await RencanaService.ambilSemuaRencana();

      if (!mounted) return;

      setState(() {
        _dataItinerary = semuaRencana.isNotEmpty
            ? Map<String, dynamic>.from(semuaRencana.first)
            : null;
        _selectedDayIndex = 0;
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _pesanError = 'Gagal memuat rencana perjalanan: $e';
        _sedangMemuat = false;
      });
    }
  }

  Map<String, dynamic> get _data => _dataItinerary ?? {};

  List<dynamic> get _listHari {
    final hari = _data['hari'];
    return hari is List ? hari : [];
  }

  Map<String, dynamic> get _hariAktif {
    if (_listHari.isEmpty ||
        _selectedDayIndex >= _listHari.length) {
      return {};
    }

    final hari = _listHari[_selectedDayIndex];

    if (hari is Map) {
      return Map<String, dynamic>.from(hari);
    }

    return {};
  }

  List<dynamic> get _agendaAktif {
    final agenda = _hariAktif['agenda'];
    return agenda is List ? agenda : [];
  }

  String _teks(dynamic value, [String fallback = '-']) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }
    return value.toString();
  }

  double? _angka(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();

    return double.tryParse(
      value.toString().replaceAll(',', '.'),
    );
  }

  String _formatTanggal(dynamic tanggal) {
    if (tanggal == null) return 'Tanggal belum tersedia';

    try {
      final date = DateTime.parse(tanggal.toString());

      const bulan = [
        'JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN',
        'JUL', 'AGU', 'SEP', 'OKT', 'NOV', 'DES'
      ];

      const hari = [
        'SENIN', 'SELASA', 'RABU', 'KAMIS',
        'JUMAT', 'SABTU', 'MINGGU'
      ];

      return '${hari[date.weekday - 1]}, '
          '${date.day} ${bulan[date.month - 1]} ${date.year}';
    } catch (_) {
      return tanggal.toString();
    }
  }

  String _jarakAgenda(dynamic item) {
    if (item is! Map) return 'Jarak belum tersedia';

    final jarak = _angka(
      item['jarak_km'] ?? item['jarak'],
    );

    if (jarak == null) return 'Jarak belum tersedia';

    return '${jarak.toStringAsFixed(1)} km';
  }

  String _durasiAgenda(dynamic item) {
    if (item is! Map) return 'Durasi belum tersedia';

    final durasi = _angka(
      item['durasi_perjalanan_menit'] ??
          item['durasi_perjalanan'] ??
          item['durasi_menit'],
    );

    if (durasi == null) return 'Durasi belum tersedia';

    return '${durasi.round()} menit';
  }

  double? get _totalJarak {
    final totalHari = _angka(_hariAktif['total_jarak_km']);
    if (totalHari != null) return totalHari;

    double total = 0;
    bool ditemukan = false;

    for (final item in _agendaAktif.skip(1)) {
      if (item is! Map) continue;

      final jarak = _angka(
        item['jarak_km'] ?? item['jarak'],
      );

      if (jarak != null) {
        total += jarak;
        ditemukan = true;
      }
    }

    return ditemukan ? total : null;
  }

  int? get _totalDurasi {
    final totalHari = _angka(
      _hariAktif['total_durasi_perjalanan_menit'],
    );

    if (totalHari != null) return totalHari.round();

    int total = 0;
    bool ditemukan = false;

    for (final item in _agendaAktif.skip(1)) {
      if (item is! Map) continue;

      final durasi = _angka(
        item['durasi_perjalanan_menit'] ??
            item['durasi_perjalanan'] ??
            item['durasi_menit'],
      );

      if (durasi != null) {
        total += durasi.round();
        ditemukan = true;
      }
    }

    return ditemukan ? total : null;
  }

  String _formatWaktu(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Waktu belum ditentukan';
    }
    return value.toString();
  }

  IconData _ikonTransportasi(String pilihan) {
    switch (pilihan) {
      case 'Jalan kaki':
        return Icons.directions_walk;
      case 'Kendaraan pribadi':
        return Icons.directions_car;
      case 'Transportasi umum':
        return Icons.directions_bus;
      default:
        return Icons.two_wheeler;
    }
  }

  void _ubahTransportasi() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih transportasi',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _primary,
                ),
              ),
              const SizedBox(height: 16),
              ..._pilihanTransportasi.map((pilihan) {
                final selected = _transportasi == pilihan;

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    _ikonTransportasi(pilihan),
                    color: _primary,
                  ),
                  title: Text(
                    pilihan,
                    style: TextStyle(
                      color: _textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: selected
                      ? Icon(
                          Icons.check_circle,
                          color: _primary,
                        )
                      : null,
                  onTap: () {
                    setState(() {
                      _transportasi = pilihan;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedDayIndex >= _listHari.length) {
      _selectedDayIndex = 0;
    }

    final judul = _teks(
      _data['judul'] ?? _data['destinasi'],
      'Rencana Perjalanan',
    );

    final destinasi = _teks(
      _data['destinasi'],
      judul,
    );

    final tanggal = _formatTanggal(
      _hariAktif['tanggal'],
    );

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: _primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Rute & mobilitas',
          style: TextStyle(
            color: _primary,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _muatRencanaTerbaru,
            icon: Icon(
              Icons.refresh_rounded,
              color: _primary,
            ),
          ),
        ],
      ),
      body: _sedangMemuat
          ? Center(
              child: CircularProgressIndicator(
                color: _primary,
              ),
            )
          : _pesanError != null
              ? _buildError()
              : _dataItinerary == null
                  ? _buildTidakAdaRencana()
                  : _buildKonten(judul, destinasi, tanggal),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 46,
              color: _primary,
            ),
            const SizedBox(height: 12),
            Text(
              _pesanError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _textDark,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _muatRencanaTerbaru,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTidakAdaRencana() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.route_outlined,
              size: 52,
              color: _primary,
            ),
            const SizedBox(height: 14),
            Text(
              'Belum ada rencana perjalanan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: _primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Buat dan simpan rencana melalui menu Rencana AI terlebih dahulu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: _textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _muatRencanaTerbaru,
              child: const Text('Muat ulang'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKonten(
    String judul,
    String destinasi,
    String tanggal,
  ) {
    final jumlahAgenda = _agendaAktif.length;
    final jarak = _totalJarak;
    final durasi = _totalDurasi;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_listHari.isNotEmpty)
            Text(
              'HARI ${_selectedDayIndex + 1} · $tanggal',
              style: TextStyle(
                color: _primary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          const SizedBox(height: 12),
          Text(
            'Rute & mobilitas\nuntuk hari ini.',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w800,
              color: _primary,
              height: 1.12,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            destinasi,
            style: TextStyle(
              color: _textMuted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 22),

          if (_listHari.length > 1) ...[
            _buildDaySelector(),
            const SizedBox(height: 20),
          ],

          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  '$jumlahAgenda titik',
                  'agenda hari ini',
                  Icons.place_outlined,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _buildStatCard(
                  jarak == null
                      ? '—'
                      : '${jarak.toStringAsFixed(1)} km',
                  'total antartitik',
                  Icons.route_outlined,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _buildStatCard(
                  durasi == null ? '—' : '$durasi mnt',
                  'estimasi di jalan',
                  Icons.schedule_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          _buildTransportCard(),
          const SizedBox(height: 30),

          Text(
            'Urutan perjalanan',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: _primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Urutan destinasi, perkiraan durasi perjalanan, dan moda transportasi antartempat.',
            style: TextStyle(
              fontSize: 13,
              color: _textMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),

          if (_listHari.isEmpty)
            _buildEmptyState(
              'Belum ada rencana perjalanan.',
              'Buat rencana melalui menu Rencana AI terlebih dahulu.',
            )
          else if (_agendaAktif.isEmpty)
            _buildEmptyState(
              'Belum ada agenda untuk hari ini.',
              'Pilih hari lain atau periksa kembali hasil Rencana AI.',
            )
          else
            _buildAgendaTimeline(),

          const SizedBox(height: 20),
          _buildTipsCard(),
          const SizedBox(height: 28),

          Text(
            'Titik awal perjalanan',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: _primary,
            ),
          ),
          const SizedBox(height: 14),
          _buildNearbyCard(),

          const SizedBox(height: 14),
          Text(
            'Jarak, durasi, dan fasilitas yang tidak tersedia dari data itinerary belum dapat dipastikan sebagai data aktual.',
            style: TextStyle(
              fontSize: 12,
              color: _textMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: Text(
                _selectedDayIndex == 0
                    ? 'Kembali ke rencana'
                    : 'Kembali ke rencana hari ${_selectedDayIndex + 1}',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_listHari.length, (index) {
          final hari = _listHari[index];
          final tanggal = hari is Map
              ? _teks(hari['tanggal'], '')
              : '';
          final selected = _selectedDayIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDayIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                color: selected ? _primary : _surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected
                      ? _primary
                      : (_isDark
                          ? const Color(0xFF385365)
                          : Colors.grey.shade300),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Hari ${index + 1}',
                    style: TextStyle(
                      color: selected ? Colors.white : _textDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (tanggal.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      tanggal,
                      style: TextStyle(
                        fontSize: 10,
                        color: selected ? Colors.white70 : _textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStatCard(
    String value,
    String label,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isDark
              ? const Color(0xFF294354)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: _primary,
            size: 19,
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: _primary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: _textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _isDark
              ? const Color(0xFF294354)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: _secondary,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              _ikonTransportasi(_transportasi),
              color: _primary,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _transportasi,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Moda transportasi pilihan',
                  style: TextStyle(
                    fontSize: 12,
                    color: _textMuted,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _ubahTransportasi,
            child: Text(
              'Ubah',
              style: TextStyle(
                color: _primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgendaTimeline() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: _isDark
              ? const Color(0xFF294354)
              : Colors.transparent,
        ),
      ),
      child: Column(
        children: List.generate(_agendaAktif.length, (index) {
          final item = _agendaAktif[index];

          if (item is! Map) {
            return const SizedBox.shrink();
          }

          final nama = _teks(
            item['nama'],
            'Agenda perjalanan',
          );

          final deskripsi = _teks(
            item['deskripsi'],
            'Deskripsi belum tersedia',
          );

          final lokasi = _teks(
            item['lokasi'] ?? item['alamat'],
            '',
          );

          final waktu = _formatWaktu(item['waktu']);

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: index == 0 ? _primary : _secondary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: index == 0 ? Colors.white : _primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (index != _agendaAktif.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: _secondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                nama,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                waktu,
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          deskripsi,
                          style: TextStyle(
                            fontSize: 12,
                            color: _textMuted,
                            height: 1.4,
                          ),
                        ),
                        if (lokasi.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            lokasi,
                            style: TextStyle(
                              fontSize: 11,
                              color: _primary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 5),
                        Text(
                          '${_jarakAgenda(item)} · ${_durasiAgenda(item)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: _textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _secondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline,
            color: _primary,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Sesuaikan moda transportasi dengan jarak dan kondisi perjalanan. Gunakan jalan kaki untuk jarak dekat dan pertimbangkan kendaraan untuk perjalanan yang lebih jauh.',
              style: TextStyle(
                fontSize: 13,
                color: _isDark ? _textDark : _primary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyCard() {
    if (_agendaAktif.isEmpty || _agendaAktif.first is! Map) {
      return _buildEmptyState(
        'Belum ada titik awal.',
        'Agenda pertama akan ditampilkan di bagian ini.',
      );
    }

    final pertama = _agendaAktif.first;

    final nama = _teks(
      pertama['nama'],
      'Agenda pertama',
    );

    final waktu = _formatWaktu(pertama['waktu']);

    final lokasi = _teks(
      pertama['lokasi'] ?? pertama['alamat'],
      'Lokasi belum tersedia',
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _isDark
              ? const Color(0xFF294354)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: _secondary,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  Icons.place_outlined,
                  color: _primary,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      waktu,
                      style: TextStyle(
                        fontSize: 12,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            lokasi,
            style: TextStyle(
              fontSize: 13,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Informasi fasilitas terdekat belum tersedia.',
            style: TextStyle(
              fontSize: 12,
              color: _textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Icon(
            Icons.route_outlined,
            size: 42,
            color: _primary,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: _textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
