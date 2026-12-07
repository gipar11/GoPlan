
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/rencana_service.dart';
import 'rute_mobilitas_screen.dart';
import 'estimasi_biaya_screen.dart';

class HasilJadwalScreen extends StatefulWidget {
  final Map<String, dynamic>? hasilItinerary;

  const HasilJadwalScreen({
    super.key,
    this.hasilItinerary,
  });

  @override
  State<HasilJadwalScreen> createState() => _HasilJadwalScreenState();
}

class _HasilJadwalScreenState extends State<HasilJadwalScreen> {
  // Warna mengikuti tema aplikasi.
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _skyBackground =>
      _isDark ? const Color(0xFF101E29) : const Color(0xFFEAF4FB);

  Color get _surface =>
      _isDark ? const Color(0xFF1B2D3A) : Colors.white;

  Color get _oceanBlue =>
      _isDark ? const Color(0xFF70B9D8) : const Color(0xFF0B4A6F);

  Color get _softBlue =>
      _isDark ? const Color(0xFF243B4C) : const Color(0xFFDCECF5);

  Color get _coral =>
      _isDark ? const Color(0xFFFF8B7D) : const Color(0xFFFF6B5A);

  Color get _text =>
      _isDark ? const Color(0xFFF1F6FA) : const Color(0xFF243B4A);

  Color get _muted =>
      _isDark ? const Color(0xFFA6B8C5) : const Color(0xFF8496A3);

  int _selectedDayIndex = 0;
  bool _sedangMenyimpan = false;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  String _formatTanggal(dynamic value) {
    if (value == null) return '-';
    return value.toString();
  }

  String _formatAngka(dynamic value) {
    final number = num.tryParse(value?.toString() ?? '') ?? 0;
    return currencyFormatter.format(number);
  }

  // ==================== SIMPAN DAN BUKA RUTE ====================

  Future<void> _simpanDanBukaRute(
    Map<String, dynamic> data,
  ) async {
    if (_sedangMenyimpan) return;

    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      final dataTersimpan = Map<String, dynamic>.from(data);

      dataTersimpan['status'] ??= 'direncanakan';

      final hasilSimpan =
          await RencanaService.simpanRencana(dataTersimpan);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Rencana berhasil disimpan ke Jadwal!',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => RuteMobilitasScreen(
            hasilItinerary: hasilSimpan,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Gagal menyimpan rencana: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan rencana: $e',
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );

      setState(() {
        _sedangMenyimpan = false;
      });
    }
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    final data = widget.hasilItinerary ?? {};

    final judul =
        data['judul']?.toString() ?? 'Rencana Perjalanan';

    final destinasi =
        data['destinasi']?.toString() ?? judul;

    final listHari = data['hari'] is List
        ? data['hari'] as List
        : [];

    final jumlahOrang =
        int.tryParse(data['jumlah_orang']?.toString() ?? '') ??
        int.tryParse(data['jumlahOrang']?.toString() ?? '') ??
        1;

    final anggaran = num.tryParse(
          data['anggaran_total']?.toString() ??
              data['anggaran']?.toString() ??
              '',
        ) ??
        0;

    final totalEstimasi = num.tryParse(
          data['total_estimasi']?.toString() ?? '',
        ) ??
        0;

    final sisaAnggaran = anggaran - totalEstimasi;

    final progress = anggaran > 0
        ? (totalEstimasi / anggaran).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final tanggalMulai = data['tanggal_mulai']?.toString() ??
        (listHari.isNotEmpty
            ? listHari.first['tanggal']?.toString()
            : '-');

    final tanggalSelesai = data['tanggal_selesai']?.toString() ??
        (listHari.isNotEmpty
            ? listHari.last['tanggal']?.toString()
            : '-');

    final jumlahHari = listHari.length;

    if (_selectedDayIndex >= listHari.length) {
      _selectedDayIndex = 0;
    }

    final hariAktif = listHari.isNotEmpty
        ? listHari[_selectedDayIndex]
        : null;

    return Scaffold(
      backgroundColor: _skyBackground,
      appBar: AppBar(
        backgroundColor: _skyBackground,
        foregroundColor: _text,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: _text,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Rencana AI',
          style: TextStyle(
            color: _text,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: listHari.isEmpty
          ? Center(
              child: Text(
                'Belum ada agenda perjalanan.',
                style: TextStyle(color: _text),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.only(
                left: 24,
                right: 24,
                bottom: 120,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // JUDUL PERJALANAN

                  Text(
                    judul,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: _text,
                      height: 1.1,
                      letterSpacing: -1.0,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // RINGKASAN PERJALANAN

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _oceanBlue,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _oceanBlue.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.luggage,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    destinasi,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$tanggalMulai - $tanggalSelesai · '
                                    '$jumlahHari hari · $jumlahOrang orang',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        const Divider(
                          color: Colors.white24,
                          height: 1,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          _formatAngka(totalEstimasi),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          'dari ${_formatAngka(anggaran)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 16),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.white24,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(_coral),
                            minHeight: 8,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                sisaAnggaran >= 0
                                    ? 'Sisa anggaran ${_formatAngka(sisaAnggaran)}'
                                    : 'Anggaran melebihi batas ${_formatAngka(sisaAnggaran.abs())}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // TAB HARI

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(listHari.length, (index) {
                        final isSelected =
                            _selectedDayIndex == index;

                        final tanggal =
                            listHari[index]['tanggal']?.toString() ?? '-';

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDayIndex = index;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _oceanBlue
                                  : _surface,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: isSelected
                                    ? _oceanBlue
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
                                    color: isSelected
                                        ? Colors.white
                                        : _text,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  tanggal,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white70
                                        : _muted,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // AGENDA HARI AKTIF

                  if (hariAktif != null) ...[
                    finalAgendaHeader(hariAktif),

                    const SizedBox(height: 16),

                    ...((hariAktif['agenda'] is List)
                            ? hariAktif['agenda'] as List
                            : [])
                        .map((agenda) {
                      return _buildTimelineItem(
                        time: agenda['waktu']?.toString() ?? '00:00',
                        title: agenda['nama']?.toString() ?? 'Agenda',
                        desc: agenda['deskripsi']?.toString() ?? '-',
                        duration: agenda['durasi']?.toString() ?? '-',
                        price: _formatAngka(agenda['biaya']),
                        category: agenda['kategori']?.toString(),
                      );
                    }),
                  ],

                  const SizedBox(height: 24),

                  // TOMBOL AKSI

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    RuteMobilitasScreen(
                                  hasilItinerary: data,
                                ),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.near_me_outlined,
                            color: _oceanBlue,
                            size: 18,
                          ),
                          label: Text(
                            'Lihat rute',
                            style: TextStyle(
                              color: _oceanBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            side: BorderSide(
                              color: _oceanBlue,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EstimasiBiayaScreen(
                                  hasilItinerary: data,
                                ),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.receipt_long_outlined,
                            color: _oceanBlue,
                            size: 18,
                          ),
                          label: Text(
                            'Cek biaya',
                            style: TextStyle(
                              color: _oceanBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            side: BorderSide(
                              color: _oceanBlue,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // SIMPAN KE JADWAL

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _sedangMenyimpan
                          ? null
                          : () => _simpanDanBukaRute(data),
                      icon: _sedangMenyimpan
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.bookmark_add_outlined,
                              size: 20,
                            ),
                      label: Text(
                        _sedangMenyimpan
                            ? 'Menyimpan...'
                            : 'Simpan ke Jadwal',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _oceanBlue,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            _oceanBlue.withOpacity(0.7),
                        disabledForegroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ==================== HEADER AGENDA ====================

  Widget finalAgendaHeader(dynamic hariAktif) {
    final agenda = hariAktif['agenda'] is List
        ? hariAktif['agenda'] as List
        : [];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Hari ${_selectedDayIndex + 1}',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: _text,
          ),
        ),
        Text(
          '${agenda.length} Agenda',
          style: TextStyle(
            fontSize: 13,
            color: _muted,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ==================== ITEM TIMELINE ====================

  Widget _buildTimelineItem({
    required String time,
    required String title,
    required String desc,
    required String duration,
    required String price,
    String? category,
  }) {
    IconData icon = Icons.place_outlined;

    if (category != null) {
      final value = category.toLowerCase();

      if (value.contains('kuliner')) {
        icon = Icons.restaurant_outlined;
      } else if (value.contains('budaya')) {
        icon = Icons.account_balance_outlined;
      } else if (value.contains('alam')) {
        icon = Icons.park_outlined;
      }
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // WAKTU DAN GARIS TIMELINE

          SizedBox(
            width: 50,
            child: Column(
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: _oceanBlue,
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child: Container(
                    width: 2,
                    color: _isDark
                        ? const Color(0xFF385365)
                        : Colors.grey.shade300,
                  ),
                ),
              ],
            ),
          ),

          // CARD AGENDA

          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isDark
                      ? const Color(0xFF294354)
                      : Colors.transparent,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      _isDark ? 0.12 : 0.03,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _softBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          icon,
                          color: _oceanBlue,
                          size: 20,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: _text,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              desc,
                              style: TextStyle(
                                fontSize: 12,
                                color: _muted,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        duration,
                        style: TextStyle(
                          fontSize: 11,
                          color: _muted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        price,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _oceanBlue,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
