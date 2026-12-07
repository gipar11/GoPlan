
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/rencana_service.dart';
import 'rute_mobilitas_screen.dart';
import 'estimasi_biaya_screen.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get ocean =>
      _isDark ? const Color(0xFF70B9D8) : const Color(0xFF0B4A6F);

  Color get sky =>
      _isDark ? const Color(0xFF101E29) : const Color(0xFFEAF4FB);

  Color get coral =>
      _isDark ? const Color(0xFFFF8B7D) : const Color(0xFFFF6B5A);

  Color get _surface =>
      _isDark ? const Color(0xFF1B2D3A) : Colors.white;

  Color get _textPrimary =>
      _isDark ? const Color(0xFFF1F6FA) : const Color(0xFF243B4A);

  Color get _textMuted =>
      _isDark ? const Color(0xFFA6B8C5) : const Color(0xFF8496A3);

  Color get _softSurface =>
      _isDark ? const Color(0xFF243B4C) : const Color(0xFFDCEBF4);

  Color get _border =>
      _isDark ? const Color(0xFF385365) : const Color(0xFFE5EDF2);

  List<Map<String, dynamic>> _riwayat = [];

  bool _loading = true;
  String? _error;
  String _filter = 'Semua';
  String? _statusSedangDiubahId;

  final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _muatRiwayat();
  }

  // =====================================================
  // AMBIL DATA RIWAYAT
  // =====================================================

  Future<void> _muatRiwayat({
    bool tampilkanLoading = true,
  }) async {
    if (tampilkanLoading) {
      setState(() {
        _loading = true;
      });
    }

    setState(() {
      _error = null;
    });

    try {
      final data = await RencanaService.ambilSemuaRencana();

      if (!mounted) return;

      setState(() {
        _riwayat = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  // =====================================================
  // FILTER
  // =====================================================

  List<Map<String, dynamic>> get _riwayatTerfilter {
    if (_filter == 'Semua') return _riwayat;

    return _riwayat.where((item) {
      return item['status']?.toString() == _statusDariFilter;
    }).toList();
  }

  String get _statusDariFilter {
    switch (_filter) {
      case 'Direncanakan':
        return 'direncanakan';
      case 'Berlangsung':
        return 'berlangsung';
      case 'Selesai':
        return 'selesai';
      default:
        return '';
    }
  }

  // =====================================================
  // FORMAT DATA
  // =====================================================

  int _jumlahHari(dynamic data) {
    if (data is List) return data.length;
    return 0;
  }

  String _formatTanggal(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Tanggal belum tersedia';
    }

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  String _formatStatus(dynamic value) {
    switch (value?.toString()) {
      case 'direncanakan':
        return 'Direncanakan';
      case 'berlangsung':
        return 'Berlangsung';
      case 'selesai':
        return 'Selesai';
      default:
        return 'Tidak diketahui';
    }
  }

  Color _warnaStatus(dynamic value) {
    switch (value?.toString()) {
      case 'direncanakan':
        return ocean;
      case 'berlangsung':
        return coral;
      case 'selesai':
        return ocean;
      default:
        return _textMuted;
    }
  }

  // =====================================================
  // UBAH STATUS PERJALANAN
  // =====================================================

  Future<void> _ubahStatus(
    Map<String, dynamic> data,
    String statusBaru,
  ) async {
    final id = data['id']?.toString();

    if (id == null || id.isEmpty) return;

    final statusLama = data['status']?.toString();

    if (statusLama == 'direncanakan' &&
        statusBaru != 'berlangsung') {
      return;
    }

    if (statusLama == 'berlangsung' &&
        statusBaru != 'selesai') {
      return;
    }

    if (statusLama != 'direncanakan' &&
        statusLama != 'berlangsung') {
      return;
    }

    final mulai = statusBaru == 'berlangsung';

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: Text(
          mulai
              ? 'Mulai perjalanan?'
              : 'Selesaikan perjalanan?',
          style: TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          mulai
              ? 'Apakah kamu yakin ingin memulai perjalanan "${data['judul'] ?? data['destinasi']}"?'
              : 'Apakah perjalanan "${data['judul'] ?? data['destinasi']}" sudah selesai?',
          style: TextStyle(color: _textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: Text(
              'Batal',
              style: TextStyle(color: _textMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ocean,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: Text(
              mulai ? 'Ya, mulai' : 'Ya, selesaikan',
            ),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    setState(() {
      _statusSedangDiubahId = id;
    });

    try {
      await RencanaService.ubahStatusRencana(
        id,
        statusBaru,
      );

      if (!mounted) return;

      await _muatRiwayat(
        tampilkanLoading: false,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              mulai
                  ? 'Perjalanan berhasil dimulai!'
                  : 'Perjalanan berhasil diselesaikan!',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: ocean,
          ),
        );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _statusSedangDiubahId = null;
        });
      }
    }
  }

  // =====================================================
  // TOMBOL STATUS
  // =====================================================

  Widget? _buildStatusAction(Map<String, dynamic> data) {
    final status = data['status']?.toString();
    final id = data['id']?.toString();

    if (status == 'selesai') return null;

    final sedangUpdate = _statusSedangDiubahId == id;

    if (status == 'direncanakan') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: sedangUpdate
              ? null
              : () => _ubahStatus(data, 'berlangsung'),
          icon: sedangUpdate
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(
                  Icons.play_arrow_rounded,
                  size: 20,
                ),
          label: const Text('Mulai Perjalanan'),
          style: ElevatedButton.styleFrom(
            backgroundColor: ocean,
            foregroundColor: Colors.white,
            disabledBackgroundColor: ocean.withValues(alpha: 0.6),
            padding: const EdgeInsets.symmetric(vertical: 13),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      );
    }

    if (status == 'berlangsung') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: sedangUpdate
              ? null
              : () => _ubahStatus(data, 'selesai'),
          icon: sedangUpdate
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(
                  Icons.check_circle_outline,
                  size: 19,
                ),
          label: const Text('Selesaikan Perjalanan'),
          style: ElevatedButton.styleFrom(
            backgroundColor: coral,
            foregroundColor: Colors.white,
            disabledBackgroundColor: coral.withValues(alpha: 0.6),
            padding: const EdgeInsets.symmetric(vertical: 13),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      );
    }

    return null;
  }

  // =====================================================
  // NAVIGASI
  // =====================================================

  Future<void> _bukaRute(
    Map<String, dynamic> data,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RuteMobilitasScreen(
          hasilItinerary: data,
        ),
      ),
    );
  }

  Future<void> _bukaBiaya(
    Map<String, dynamic> data,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EstimasiBiayaScreen(
          hasilItinerary: data,
        ),
      ),
    );
  }

  // =====================================================
  // HAPUS RENCANA
  // =====================================================

  Future<void> _hapusRencana(
    Map<String, dynamic> data,
  ) async {
    final id = data['id']?.toString();

    if (id == null || id.isEmpty) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: Text(
          'Hapus perjalanan?',
          style: TextStyle(color: _textPrimary),
        ),
        content: Text(
          'Rencana "${data['judul'] ?? data['destinasi']}" '
          'akan dihapus secara permanen.',
          style: TextStyle(color: _textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: Text(
              'Batal',
              style: TextStyle(color: _textMuted),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await RencanaService.hapusRencana(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rencana berhasil dihapus.'),
        ),
      );

      await _muatRiwayat(
        tampilkanLoading: false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus rencana: $e'),
        ),
      );
    }
  }

  // =====================================================
  // BUILD UTAMA
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final dataTampil = _riwayatTerfilter;

    return Scaffold(
      backgroundColor: sky,

      // HEADER KAPSUL TRANSPARAN

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: _surface.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: _border,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    'Riwayat Perjalanan',
                    style: TextStyle(
                      color: ocean,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        Icons.arrow_back,
                        color: ocean,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      // BODY DAN PULL TO REFRESH

      body: RefreshIndicator(
        onRefresh: () => _muatRiwayat(
          tampilkanLoading: false,
        ),
        color: ocean,
        backgroundColor: _surface,
        displacement: 45,
        child: _loading
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 250),
                  Center(
                    child: CircularProgressIndicator(
                      color: ocean,
                    ),
                  ),
                ],
              )
            : _error != null
                ? _buildError()
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      12,
                      20,
                      30,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 22),
                        _buildSummary(),
                        const SizedBox(height: 26),
                        Text(
                          'Perjalanan tersimpan',
                          style: TextStyle(
                            color: ocean,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildFilter(),
                        const SizedBox(height: 18),
                        if (dataTampil.isEmpty)
                          _buildEmpty()
                        else
                          ...dataTampil.map(_buildCard),
                      ],
                    ),
                  ),
      ),
    );
  }

  // =====================================================
  // HEADER KONTEN
  // =====================================================

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Semua perjalananmu,\ntersimpan di satu tempat.',
          style: TextStyle(
            color: ocean,
            fontSize: 27,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Lihat kembali rencana perjalanan yang sudah '
          'kamu buat menggunakan GoPlan AI.',
          style: TextStyle(
            color: _textMuted,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // RINGKASAN
  // =====================================================

  Widget _buildSummary() {
    final aktif = _riwayat.where((item) {
      final status = item['status']?.toString();

      return status == 'direncanakan' ||
          status == 'berlangsung';
    }).length;

    final selesai = _riwayat.where((item) {
      return item['status']?.toString() == 'selesai';
    }).length;

    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            'Total perjalanan',
            _riwayat.length.toString(),
            Icons.luggage_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            'Masih aktif',
            aktif.toString(),
            Icons.route_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            'Selesai',
            selesai.toString(),
            Icons.check_circle_outline,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _isDark ? _border : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ocean, size: 21),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: ocean,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: TextStyle(
              color: _textMuted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // FILTER
  // =====================================================

  Widget _buildFilter() {
    const filters = [
      'Semua',
      'Direncanakan',
      'Berlangsung',
      'Selesai',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((item) {
          final selected = _filter == item;

          return GestureDetector(
            onTap: () {
              setState(() => _filter = item);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 9),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: selected ? ocean : _surface,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: selected
                      ? ocean
                      : (_isDark ? _border : Colors.transparent),
                ),
              ),
              child: Text(
                item,
                style: TextStyle(
                  color: selected ? Colors.white : _textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // =====================================================
  // CARD PERJALANAN
  // =====================================================

  Widget _buildCard(Map<String, dynamic> data) {
    final judul = data['judul']?.toString() ?? 'Perjalanan';
final destinasi = data['destinasi']?.toString() ?? '-';

final hari = data['hari'];
final jumlahHari = _jumlahHari(hari);

// Ambil tanggal dari data utama terlebih dahulu.
// Jika kosong, ambil dari tanggal hari pertama dan terakhir.
final daftarHari = hari is List ? hari : [];

final tanggalMulaiDariHari =
    daftarHari.isNotEmpty && daftarHari.first is Map
        ? daftarHari.first['tanggal']
        : null;

final tanggalSelesaiDariHari =
    daftarHari.isNotEmpty && daftarHari.last is Map
        ? daftarHari.last['tanggal']
        : null;

final tanggalMulaiData = data['tanggal_mulai'];
final tanggalSelesaiData = data['tanggal_selesai'];

final tanggalMulai = _formatTanggal(
  tanggalMulaiData != null &&
          tanggalMulaiData.toString().trim().isNotEmpty
      ? tanggalMulaiData
      : tanggalMulaiDariHari,
);

final tanggalSelesai = _formatTanggal(
  tanggalSelesaiData != null &&
          tanggalSelesaiData.toString().trim().isNotEmpty
      ? tanggalSelesaiData
      : tanggalSelesaiDariHari,
);
    final status = data['status'];

    final total = num.tryParse(
          data['total_estimasi']?.toString() ?? '',
        ) ??
        0;

    final statusAction = _buildStatusAction(data);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: _isDark ? _border : Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: ocean.withValues(alpha: 0.08),
            blurRadius: 14,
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
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: _softSurface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.flight_takeoff_rounded,
                  color: ocean,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      destinasi,
                      style: TextStyle(
                        color: _textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                color: _surface,
                onSelected: (value) {
                  if (value == 'hapus') {
                    _hapusRencana(data);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'hapus',
                    child: Text(
                      'Hapus perjalanan',
                      style: TextStyle(color: _textPrimary),
                    ),
                  ),
                ],
                icon: Icon(
                  Icons.more_vert,
                  color: ocean,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: _warnaStatus(status).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _formatStatus(status),
              style: TextStyle(
                color: _warnaStatus(status),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 16,
                color: ocean,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '$tanggalMulai - $tanggalSelesai',
                  style: TextStyle(
                    color: _textMuted,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              Icon(
                Icons.schedule_outlined,
                size: 16,
                color: ocean,
              ),
              const SizedBox(width: 7),
              Text(
                '$jumlahHari hari perjalanan',
                style: TextStyle(
                  color: _textMuted,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              Text(
                _rupiah.format(total),
                style: TextStyle(
                  color: ocean,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          if (statusAction != null) ...[
            const SizedBox(height: 17),
            statusAction,
          ],

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _bukaRute(data),
                  icon: const Icon(
                    Icons.route_outlined,
                    size: 17,
                  ),
                  label: const Text('Lihat rute'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ocean,
                    side: BorderSide(color: ocean),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _bukaBiaya(data),
                  icon: const Icon(
                    Icons.receipt_long_outlined,
                    size: 17,
                  ),
                  label: const Text('Lihat biaya'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ocean,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================================
  // EMPTY STATE
  // =====================================================

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 42,
      ),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _isDark ? _border : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.luggage_outlined,
            size: 55,
            color: ocean,
          ),
          const SizedBox(height: 15),
          Text(
            'Belum ada perjalanan',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _filter == 'Semua'
                ? 'Rencana perjalanan yang kamu simpan akan muncul di sini.'
                : 'Belum ada perjalanan dengan status $_filter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textMuted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // ERROR STATE
  // =====================================================

  Widget _buildError() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(25),
      children: [
        const SizedBox(height: 100),
        Icon(
          Icons.cloud_off_outlined,
          size: 55,
          color: ocean,
        ),
        const SizedBox(height: 15),
        Text(
          'Gagal memuat riwayat',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _error ?? 'Terjadi kesalahan.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _textMuted,
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: ElevatedButton(
            onPressed: () => _muatRiwayat(),
            style: ElevatedButton.styleFrom(
              backgroundColor: ocean,
              foregroundColor: Colors.white,
            ),
            child: const Text('Coba lagi'),
          ),
        ),
      ],
    );
  }
}
