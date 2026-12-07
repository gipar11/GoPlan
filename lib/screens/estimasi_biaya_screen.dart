
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/rencana_service.dart';

class EstimasiBiayaScreen extends StatefulWidget {
  final Map<String, dynamic>? hasilItinerary;

  const EstimasiBiayaScreen({
    super.key,
    this.hasilItinerary,
  });

  @override
  State<EstimasiBiayaScreen> createState() =>
      _EstimasiBiayaScreenState();
}

class _EstimasiBiayaScreenState
    extends State<EstimasiBiayaScreen> {
  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  bool _sedangMenyimpan = false;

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

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    return double.tryParse(
          value?.toString().replaceAll(',', '.') ?? '',
        ) ??
        0;
  }

  int _toInt(dynamic value) {
    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 1;
  }

  String _kategoriAgenda(Map<String, dynamic> agenda) {
    final kategori =
        '${agenda['kategori'] ?? ''}'.toLowerCase();
    final nama = '${agenda['nama'] ?? ''}'.toLowerCase();
    final deskripsi =
        '${agenda['deskripsi'] ?? ''}'.toLowerCase();

    final teks = '$kategori $nama $deskripsi';

    if (teks.contains('penginapan') ||
        teks.contains('hotel') ||
        teks.contains('homestay') ||
        teks.contains('villa') ||
        teks.contains('akomodasi')) {
      return 'Penginapan';
    }

    if (teks.contains('makan') ||
        teks.contains('kuliner') ||
        teks.contains('restoran') ||
        teks.contains('restaurant') ||
        teks.contains('cafe') ||
        teks.contains('kopi') ||
        teks.contains('sarapan') ||
        teks.contains('makanan')) {
      return 'Makan & minum';
    }

    if (teks.contains('transport') ||
        teks.contains('perjalanan') ||
        teks.contains('ojek') ||
        teks.contains('bus') ||
        teks.contains('kereta') ||
        teks.contains('kendaraan') ||
        teks.contains('sewa mobil') ||
        teks.contains('parkir')) {
      return 'Transport lokal';
    }

    if (teks.contains('wisata') ||
        teks.contains('tiket') ||
        teks.contains('museum') ||
        teks.contains('aktivitas') ||
        teks.contains('atraksi') ||
        teks.contains('rekreasi') ||
        teks.contains('taman') ||
        teks.contains('budaya')) {
      return 'Tiket & aktivitas';
    }

    return 'Lainnya';
  }

  Future<void> _simpanEstimasi() async {
    final data = widget.hasilItinerary;

    if (data == null || data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data rencana tidak ditemukan.'),
        ),
      );
      return;
    }

    if (_sedangMenyimpan) return;

    // ID menandakan itinerary sudah menjadi data Riwayat.
    // Jangan membuat record kedua untuk itinerary yang sama.
    if (data['id'] != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Rencana ini sudah tersimpan di Riwayat.',
          ),
          backgroundColor: _primary,
        ),
      );
      return;
    }

    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      await RencanaService.simpanRencana(data);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Estimasi berhasil disimpan ke Riwayat Supabase.',
          ),
          backgroundColor: _primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan estimasi: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sedangMenyimpan = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.hasilItinerary ?? {};

    final listHari = data['hari'] is List
        ? data['hari'] as List
        : <dynamic>[];

    final jumlahOrang = _toInt(
      data['jumlah_orang'] ?? data['jumlahOrang'],
    );

    final anggaran = _toDouble(
      data['anggaran_total'] ?? data['anggaran'],
    );

    double totalAgenda = 0;

    final Map<String, double> kategoriBiaya = {
      'Penginapan': 0,
      'Makan & minum': 0,
      'Transport lokal': 0,
      'Tiket & aktivitas': 0,
      'Lainnya': 0,
    };

    for (final hari in listHari) {
      if (hari is! Map) continue;

      final agendaList = hari['agenda'] is List
          ? hari['agenda'] as List
          : <dynamic>[];

      for (final item in agendaList) {
        if (item is! Map) continue;

        final agenda = Map<String, dynamic>.from(item);
        final biaya = _toDouble(agenda['biaya']);

        totalAgenda += biaya;

        final kategori = _kategoriAgenda(agenda);
        kategoriBiaya[kategori] =
            (kategoriBiaya[kategori] ?? 0) + biaya;
      }
    }

    final totalEstimasi = data['total_estimasi'] != null
        ? _toDouble(data['total_estimasi'])
        : totalAgenda;

    final sisaAnggaran = anggaran - totalEstimasi;

    final progress = anggaran > 0
        ? (totalEstimasi / anggaran)
            .clamp(0.0, 1.0)
            .toDouble()
        : 0.0;

    if (totalEstimasi > totalAgenda) {
      kategoriBiaya['Lainnya'] =
          (kategoriBiaya['Lainnya'] ?? 0) +
              (totalEstimasi - totalAgenda);
    }

    final kategoriTampil = [
      {
        'nama': 'Penginapan',
        'ikon': Icons.bed_outlined,
      },
      {
        'nama': 'Makan & minum',
        'ikon': Icons.restaurant_outlined,
      },
      {
        'nama': 'Transport lokal',
        'ikon': Icons.directions_bike_outlined,
      },
      {
        'nama': 'Tiket & aktivitas',
        'ikon': Icons.confirmation_number_outlined,
      },
      {
        'nama': 'Lainnya',
        'ikon': Icons.more_horiz,
      },
    ];

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: _primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Estimasi biaya',
          style: TextStyle(
            color: _primary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'JALAN TENANG, DOMPET AMAN',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: _primary,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Biaya terencana.',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: _textDark,
                height: 1.1,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Hitung kebutuhan sebelum berangkat. Semua biaya berupa estimasi, tanpa transaksi.',
              style: TextStyle(
                fontSize: 14,
                color: _textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            // TOTAL ESTIMASI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(23),
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: _primary.withValues(alpha: 0.18),
                    blurRadius: 20,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TOTAL ESTIMASI · $jumlahOrang ORANG',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 9),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      currencyFormatter.format(totalEstimasi),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'dari anggaran ${currencyFormatter.format(anggaran)}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 17),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white24,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(
                        Color(0xFFB8DDED),
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        sisaAnggaran >= 0
                            ? Icons.check_circle_outline
                            : Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          sisaAnggaran >= 0
                              ? 'Sisa anggaran ${currencyFormatter.format(sisaAnggaran)}'
                              : 'Melebihi anggaran ${currencyFormatter.format(sisaAnggaran.abs())}',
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

            const SizedBox(height: 30),

            // RINCIAN KATEGORI
            Text(
              'Ke mana anggarannya?',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(23),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < kategoriTampil.length; i++) ...[
                    _buildBiayaItem(
                      kategoriTampil[i]['ikon'] as IconData,
                      kategoriTampil[i]['nama'] as String,
                      kategoriBiaya[
                              kategoriTampil[i]['nama']] ??
                          0,
                      totalEstimasi,
                    ),
                    if (i != kategoriTampil.length - 1)
                      Divider(
                        height: 25,
                        color: _isDark
                            ? const Color(0xFF385365)
                            : const Color(0xFFE5EDF2),
                      ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 30),

            // RINCIAN PER HARI
            Text(
              'Rencana biaya per hari',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Rincian biaya berdasarkan agenda perjalanan yang dihasilkan oleh AI.',
              style: TextStyle(
                fontSize: 12,
                color: _textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 15),

            if (listHari.isEmpty)
              _buildEmptyState()
            else
              ...listHari.map((hari) {
                if (hari is! Map) {
                  return const SizedBox.shrink();
                }

                final agendaList = hari['agenda'] is List
                    ? hari['agenda'] as List
                    : <dynamic>[];

                double subtotal = 0;

                for (final item in agendaList) {
                  if (item is Map) {
                    subtotal += _toDouble(item['biaya']);
                  }
                }

                final hariKe = hari['hari_ke'] ?? '-';
                final tanggal = hari['tanggal'] ?? '-';

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Hari $hariKe · $tanggal',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: _textDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            currencyFormatter.format(subtotal),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: _primary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        height: 24,
                        color: _isDark
                            ? const Color(0xFF385365)
                            : const Color(0xFFE5EDF2),
                      ),
                      if (agendaList.isEmpty)
                        Text(
                          'Belum ada agenda.',
                          style: TextStyle(
                            fontSize: 12,
                            color: _textMuted,
                          ),
                        )
                      else
                        ...agendaList.map((item) {
                          if (item is! Map) {
                            return const SizedBox.shrink();
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 13),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item['nama'] ?? '-'}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _textDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  currencyFormatter.format(
                                    _toDouble(item['biaya']),
                                  ),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 12),

            // INFORMASI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _secondary,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: _primary,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Biaya merupakan estimasi berdasarkan hasil perencanaan AI, bukan harga aktual. Biaya perjalanan pergi-pulang menuju destinasi dan belanja pribadi tidak termasuk kecuali dicantumkan dalam agenda.',
                      style: TextStyle(
                        fontSize: 11,
                        color: _isDark ? _textDark : _primary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // TOMBOL SIMPAN
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _sedangMenyimpan
                    ? null
                    : _simpanEstimasi,
                icon: _sedangMenyimpan
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        data['id'] != null
                            ? Icons.bookmark_added_outlined
                            : Icons.bookmark_add_outlined,
                        size: 20,
                      ),
                label: Text(
                  _sedangMenyimpan
                      ? 'Menyimpan...'
                      : data['id'] != null
                          ? 'Sudah tersimpan di Riwayat'
                          : 'Simpan estimasi ke Riwayat',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      _primary.withValues(alpha: 0.6),
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 38,
            color: _primary,
          ),
          const SizedBox(height: 10),
          Text(
            'Belum ada data biaya.',
            style: TextStyle(
              color: _textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBiayaItem(
    IconData icon,
    String title,
    double biaya,
    double totalEstimasi,
  ) {
    final progress = totalEstimasi > 0
        ? (biaya / totalEstimasi)
            .clamp(0.0, 1.0)
            .toDouble()
        : 0.0;

    return Row(
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: _secondary,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: _primary,
            size: 21,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: _textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    currencyFormatter.format(biaya),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: _textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: _secondary,
                  valueColor: AlwaysStoppedAnimation<Color>(_primary),
                  minHeight: 5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
