
import 'package:supabase_flutter/supabase_flutter.dart';

class RencanaService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  static const String _namaTabel = 'rencana_perjalanan';

  // =====================================================
  // SIMPAN RENCANA PERJALANAN
  // =====================================================

  static Future<Map<String, dynamic>> simpanRencana(
    Map<String, dynamic> itinerary,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    if (itinerary.isEmpty) {
      throw Exception('Data rencana perjalanan kosong.');
    }

    final dataItinerary = Map<String, dynamic>.from(itinerary);

    final judul = dataItinerary['judul']?.toString().trim();
    final destinasi = dataItinerary['destinasi']?.toString().trim();

    if (judul == null || judul.isEmpty) {
      throw Exception('Judul perjalanan tidak boleh kosong.');
    }

    if (destinasi == null || destinasi.isEmpty) {
      throw Exception('Destinasi perjalanan tidak boleh kosong.');
    }

    // Ambil tanggal dari data utama terlebih dahulu.
    // Jika kosong, ambil dari tanggal hari pertama dan terakhir.
    final tanggalMulai = _formatTanggal(
          dataItinerary['tanggal_mulai'],
        ) ??
        _ambilTanggalDariHari(dataItinerary['hari'], pertama: true);

    final tanggalSelesai = _formatTanggal(
          dataItinerary['tanggal_selesai'],
        ) ??
        _ambilTanggalDariHari(dataItinerary['hari'], pertama: false);

    // Simpan juga tanggal ke dalam JSONB itinerary.
    dataItinerary['tanggal_mulai'] = tanggalMulai;
    dataItinerary['tanggal_selesai'] = tanggalSelesai;

    final dataSimpan = {
      'user_id': user.id,
      'judul': judul,
      'destinasi': destinasi,
      'tanggal_mulai': tanggalMulai,
      'tanggal_selesai': tanggalSelesai,
      'status': 'direncanakan',
      'data_itinerary': dataItinerary,
    };

    final response = await _supabase
        .from(_namaTabel)
        .insert(dataSimpan)
        .select()
        .single();

    return _gabungkanData(response);
  }

  // =====================================================
  // AMBIL TANGGAL DARI DAFTAR HARI
  // =====================================================

  static String? _ambilTanggalDariHari(
    dynamic value, {
    required bool pertama,
  }) {
    if (value is! List || value.isEmpty) {
      return null;
    }

    final daftarTanggal = <String>[];

    for (final item in value) {
      if (item is Map) {
        final tanggal = _formatTanggal(item['tanggal']);

        if (tanggal != null) {
          daftarTanggal.add(tanggal);
        }
      }
    }

    if (daftarTanggal.isEmpty) {
      return null;
    }

    return pertama ? daftarTanggal.first : daftarTanggal.last;
  }

  // =====================================================
  // AMBIL SEMUA RENCANA MILIK USER
  // =====================================================

  static Future<List<Map<String, dynamic>>> ambilSemuaRencana() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      return [];
    }

    final response = await _supabase
        .from(_namaTabel)
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return response.map<Map<String, dynamic>>((item) {
      return _gabungkanData(item);
    }).toList();
  }

  // =====================================================
  // AMBIL SATU RENCANA BERDASARKAN ID
  // =====================================================

  static Future<Map<String, dynamic>?> ambilRencana(
    String id,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final response = await _supabase
        .from(_namaTabel)
        .select()
        .eq('id', id)
        .eq('user_id', user.id)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return _gabungkanData(response);
  }

  // =====================================================
  // UBAH STATUS RENCANA
  // =====================================================

  static Future<void> ubahStatusRencana(
    String id,
    String status,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    const statusValid = [
      'direncanakan',
      'berlangsung',
      'selesai',
    ];

    if (!statusValid.contains(status)) {
      throw Exception('Status perjalanan tidak valid.');
    }

    await _supabase
        .from(_namaTabel)
        .update({
          'status': status,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id)
        .eq('user_id', user.id);
  }

  // =====================================================
  // HAPUS SATU RENCANA
  // =====================================================

  static Future<void> hapusRencana(String id) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    await _supabase
        .from(_namaTabel)
        .delete()
        .eq('id', id)
        .eq('user_id', user.id);
  }

  // =====================================================
  // HITUNG RENCANA AKTIF DAN SELESAI
  // =====================================================

  static Future<Map<String, int>> ambilRingkasan() async {
    final semuaRencana = await ambilSemuaRencana();

    final aktif = semuaRencana.where((rencana) {
      final status = rencana['status']?.toString();

      return status == 'direncanakan' || status == 'berlangsung';
    }).length;

    final selesai = semuaRencana.where((rencana) {
      return rencana['status']?.toString() == 'selesai';
    }).length;

    return {
      'aktif': aktif,
      'selesai': selesai,
      'total': semuaRencana.length,
    };
  }

  // =====================================================
  // FORMAT TANGGAL
  // =====================================================

  static String? _formatTanggal(dynamic value) {
    if (value == null) {
      return null;
    }

    final tanggal = DateTime.tryParse(value.toString());

    if (tanggal == null) {
      return null;
    }

    return '${tanggal.year.toString().padLeft(4, '0')}-'
        '${tanggal.month.toString().padLeft(2, '0')}-'
        '${tanggal.day.toString().padLeft(2, '0')}';
  }

  // =====================================================
  // GABUNGKAN DATA DATABASE DAN ITINERARY
  // =====================================================

  static Map<String, dynamic> _gabungkanData(
    Map<String, dynamic> row,
  ) {
    final rawItinerary = row['data_itinerary'];

    final Map<String, dynamic> itinerary;

    if (rawItinerary is Map) {
      itinerary = Map<String, dynamic>.from(rawItinerary);
    } else {
      itinerary = <String, dynamic>{};
    }

    return {
      ...itinerary,
      'id': row['id'],
      'user_id': row['user_id'],
      'judul': row['judul'] ?? itinerary['judul'],
      'destinasi': row['destinasi'] ?? itinerary['destinasi'],
      'tanggal_mulai':
          row['tanggal_mulai'] ?? itinerary['tanggal_mulai'],
      'tanggal_selesai':
          row['tanggal_selesai'] ?? itinerary['tanggal_selesai'],
      'status': row['status'],
      'created_at': row['created_at'],
      'updated_at': row['updated_at'],
    };
  }
}
