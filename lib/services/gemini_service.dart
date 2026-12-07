
import 'package:supabase_flutter/supabase_flutter.dart';

class GeminiService {
  static const String _functionName = 'gemini-itinerary';

  // Maksimal 3 percobaan pemanggilan.
  static const int _maxAttempts = 3;

  // =========================================
  // DETEKSI ERROR SEMENTARA
  // =========================================

  static bool _isRetryableError(Object error) {
    final message = error.toString().toLowerCase();

    return message.contains('503') ||
        message.contains('unavailable') ||
        message.contains('high demand') ||
        message.contains('temporarily unavailable');
  }

  // =========================================
  // MEMANGGIL SUPABASE EDGE FUNCTION
  // DENGAN RETRY OTOMATIS
  // =========================================

  static Future<dynamic> _invokeFunction(
    Map<String, dynamic> body,
  ) async {
    Object? lastError;

    for (int attempt = 0; attempt < _maxAttempts; attempt++) {
      try {
        final response = await Supabase.instance.client.functions.invoke(
          _functionName,
          body: body,
        );

        final result = response.data;

        if (result is! Map) {
          throw Exception('Format respons server tidak valid.');
        }

        if (result['success'] != true) {
          throw Exception(
            result['message'] ?? 'Permintaan AI gagal diproses.',
          );
        }

        if (!result.containsKey('data')) {
          throw Exception('Data hasil AI tidak ditemukan.');
        }

        return result['data'];
      } catch (e) {
        lastError = e;

        final shouldRetry =
            _isRetryableError(e) && attempt < _maxAttempts - 1;

        if (!shouldRetry) {
          if (_isRetryableError(e)) {
            throw Exception(
              'Layanan AI sedang sibuk. Silakan coba kembali beberapa saat lagi.',
            );
          }

          throw Exception(
            'Gagal menghubungi layanan Gemini: $e',
          );
        }

        // Jeda: 2 detik pada percobaan kedua,
        // 4 detik pada percobaan ketiga.
        final delaySeconds = attempt == 0 ? 2 : 4;

        await Future.delayed(
          Duration(seconds: delaySeconds),
        );
      }
    }

    throw Exception(
      'Layanan AI sedang sibuk. Silakan coba kembali beberapa saat lagi. Detail: $lastError',
    );
  }

  // =========================================
  // 1. GENERATE ITINERARY
  // =========================================

  static Future<Map<String, dynamic>> generateItinerary({
    required String destinasi,
    required String tanggalMulai,
    required String tanggalSelesai,
    required int jumlahOrang,
    required double anggaran,
    required List<String> minat,
    required String tempo,
    int? jumlahHari,
    String? jamMulai,
    String? jamSelesai,
    List<Map<String, dynamic>>? jadwalPerHari,
    String? preferensiMenginap,
    String? titikMulai,
    String? transportasi,
    String? kebutuhanKhusus,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'action': 'generateItinerary',
        'destinasi': destinasi,
        'tanggalMulai': tanggalMulai,
        'tanggalSelesai': tanggalSelesai,
        'jumlahOrang': jumlahOrang,
        'anggaran': anggaran,
        'minat': minat,
        'tempo': tempo,
      };

      if (jumlahHari != null) {
        body['jumlahHari'] = jumlahHari;
      }

      if (jamMulai != null) {
        body['jamMulai'] = jamMulai;
      }

      if (jamSelesai != null) {
        body['jamSelesai'] = jamSelesai;
      }

      if (jadwalPerHari != null) {
        body['jadwalPerHari'] = jadwalPerHari;
      }

      if (preferensiMenginap != null) {
        body['preferensiMenginap'] = preferensiMenginap;
      }

      if (titikMulai != null) {
        body['titikMulai'] = titikMulai;
      }

      if (transportasi != null) {
        body['transportasi'] = transportasi;
      }

      if (kebutuhanKhusus != null) {
        body['kebutuhanKhusus'] = kebutuhanKhusus;
      }

      final result = await _invokeFunction(body);

      if (result is! Map) {
        throw Exception('Format itinerary dari AI tidak valid.');
      }

      return Map<String, dynamic>.from(result);
    } catch (e) {
      throw Exception('Gagal membuat itinerary: $e');
    }
  }

  // =========================================
  // 2. GANTI AGENDA
  // =========================================

  static Future<Map<String, dynamic>> gantiAgenda({
    required Map<String, dynamic> itineraryLama,
    required String agendaYangDiganti,
    required String jenisAgenda,
    int? hariKe,
    int? agendaIndex,
  }) async {
    try {
      int? targetHari = hariKe;
      int? targetIndex = agendaIndex;

      if (targetHari == null || targetIndex == null) {
        final daftarHari = itineraryLama['hari'];

        if (daftarHari is! List) {
          throw Exception('Data hari itinerary tidak ditemukan.');
        }

        bool ditemukan = false;

        for (final hari in daftarHari) {
          if (hari is! Map) continue;

          final agenda = hari['agenda'];

          if (agenda is! List) continue;

          for (int i = 0; i < agenda.length; i++) {
            final item = agenda[i];

            if (item is Map &&
                item['nama']?.toString() == agendaYangDiganti) {
              targetHari = int.tryParse(
                hari['hari_ke']?.toString() ?? '',
              );

              targetIndex = i;
              ditemukan = true;
              break;
            }
          }

          if (ditemukan) break;
        }
      }

      if (targetHari == null || targetIndex == null) {
        throw Exception('Agenda yang ingin diganti tidak ditemukan.');
      }

      final result = await _invokeFunction({
        'action': 'gantiAgenda',
        'itineraryLama': itineraryLama,
        'agendaYangDiganti': agendaYangDiganti,
        'jenisAgenda': jenisAgenda,
        'hariKe': targetHari,
        'agendaIndex': targetIndex,
      });

      if (result is! Map) {
        throw Exception('Format hasil penggantian agenda tidak valid.');
      }

      return Map<String, dynamic>.from(result);
    } catch (e) {
      throw Exception('Gagal mengganti agenda: $e');
    }
  }

  // =========================================
  // 3. REKOMENDASI ALTERNATIF
  // =========================================

  static Future<List<Map<String, dynamic>>> getRekomendasi({
    required String destinasi,
    required String agendaSaatIni,
    required String jenis,
  }) async {
    try {
      final result = await _invokeFunction({
        'action': 'getRekomendasi',
        'destinasi': destinasi,
        'agendaSaatIni': agendaSaatIni,
        'jenis': jenis,
      });

      if (result is! List) {
        throw Exception('Format rekomendasi AI tidak valid.');
      }

      return result.map<Map<String, dynamic>>((item) {
        if (item is! Map) {
          throw Exception('Data rekomendasi tidak valid.');
        }

        return Map<String, dynamic>.from(item);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil rekomendasi: $e');
    }
  }

  // =========================================
  // 4. SEARCH DESTINATIONS
  // =========================================

  static Future<List<Map<String, dynamic>>> searchDestinations({
    required String query,
  }) async {
    try {
      final keyword = query.trim();

      if (keyword.length < 2) {
        throw Exception(
          'Masukkan minimal 2 karakter untuk pencarian.',
        );
      }

      final result = await _invokeFunction({
        'action': 'searchDestinations',
        'query': keyword,
      });

      if (result is! List) {
        throw Exception('Format hasil pencarian tidak valid.');
      }

      return result.map<Map<String, dynamic>>((item) {
        if (item is! Map) {
          throw Exception('Data destinasi tidak valid.');
        }

        return Map<String, dynamic>.from(item);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mencari destinasi: $e');
    }
  }
}
