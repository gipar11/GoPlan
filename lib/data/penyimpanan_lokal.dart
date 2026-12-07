
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PenyimpananLokal {
  static const String _keyRencana = 'daftar_rencana';
  static const String _keyBookmark = 'daftar_bookmark';

  static Future<void> simpanRencana(
    Map<String, dynamic> itineraryLengkap,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyRencana) ?? [];

    final data = Map<String, dynamic>.from(itineraryLengkap);
    data['status'] ??= 'direncanakan';

    list.add(jsonEncode(data));
    await prefs.setStringList(_keyRencana, list);
  }

  static Future<List<Map<String, dynamic>>> ambilSemuaRencana() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyRencana) ?? [];
    final hasil = <Map<String, dynamic>>[];

    for (final item in list) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map) {
          hasil.add(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {
        // Lewati data yang rusak.
      }
    }

    return hasil;
  }

  static Future<Map<String, dynamic>?> ambilRencana(int index) async {
    final semua = await ambilSemuaRencana();
    if (index < 0 || index >= semua.length) return null;
    return semua[index];
  }

  static Future<void> ubahStatusRencana(
    int index,
    String status,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final semua = await ambilSemuaRencana();

    if (index < 0 || index >= semua.length) return;

    semua[index]['status'] = status;
    final list = semua.map((item) => jsonEncode(item)).toList();

    await prefs.setStringList(_keyRencana, list);
  }

  static Future<void> hapusRencana(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyRencana) ?? [];

    if (index < 0 || index >= list.length) return;

    list.removeAt(index);
    await prefs.setStringList(_keyRencana, list);
  }

  static Future<void> hapusSemuaRencana() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRencana);
  }

  static Future<void> tambahBookmark(String namaDestinasi) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyBookmark) ?? [];

    if (!list.contains(namaDestinasi)) {
      list.add(namaDestinasi);
      await prefs.setStringList(_keyBookmark, list);
    }
  }

  static Future<void> hapusBookmark(String namaDestinasi) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyBookmark) ?? [];

    list.remove(namaDestinasi);
    await prefs.setStringList(_keyBookmark, list);
  }

  static Future<bool> isBookmarked(String namaDestinasi) async {
    final semua = await ambilSemuaBookmark();
    return semua.contains(namaDestinasi);
  }

  static Future<List<String>> ambilSemuaBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyBookmark) ?? [];
  }
}
