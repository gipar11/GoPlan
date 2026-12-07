
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  final supabase = Supabase.instance.client;

  final Color sky = const Color(0xFFEAF4FB);
  final Color ocean = const Color(0xFF0B4A6F);
  final Color coral = const Color(0xFFFF6B5A);
  final Color textDark = const Color(0xFF243B4A);
  final Color textMuted = const Color(0xFF8496A3);

  bool isLoading = true;
  final Map<String, bool> pengaturan = {
    'pengingat_perjalanan': true,
    'pembaruan_rencana': true,
    'rekomendasi_destinasi': true,
  };

  @override
  void initState() {
    super.initState();
    _loadPengaturan();
  }

  Future<void> _loadPengaturan() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Pengguna belum login.');
      }

      final data = await supabase
          .from('profiles')
          .select('pengaturan_notifikasi')
          .eq('id', user.id)
          .maybeSingle();

      if (data != null && data['pengaturan_notifikasi'] != null) {
        final hasil = Map<String, dynamic>.from(
          data['pengaturan_notifikasi'] as Map,
        );

        if (!mounted) return;

        setState(() {
          pengaturan['pengingat_perjalanan'] =
              hasil['pengingat_perjalanan'] ?? true;
          pengaturan['pembaruan_rencana'] =
              hasil['pembaruan_rencana'] ?? true;
          pengaturan['rekomendasi_destinasi'] =
              hasil['rekomendasi_destinasi'] ?? true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat pengaturan: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _ubahPengaturan(String key, bool value) async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    final nilaiSebelumnya = pengaturan[key];

    setState(() {
      pengaturan[key] = value;
    });

    try {
      await supabase.from('profiles').update({
        'pengaturan_notifikasi': Map<String, bool>.from(pengaturan),
      }).eq('id', user.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan berhasil disimpan.'),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        pengaturan[key] = nilaiSebelumnya ?? true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pengaturan: $e'),
        ),
      );
    }
  }

  Widget _buildPengaturan({
    required IconData icon,
    required String judul,
    required String deskripsi,
    required String keyPengaturan,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE7EEF3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: sky,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: ocean,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  deskripsi,
                  style: TextStyle(
                    fontSize: 12,
                    color: textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: pengaturan[keyPengaturan] ?? true,
            activeColor: ocean,
            onChanged: (value) {
              _ubahPengaturan(keyPengaturan, value);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: sky,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textDark,
            size: 20,
          ),
        ),
        title: Text(
          'Notifikasi',
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: ocean,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: ocean,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Atur Notifikasi GoPlan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Pilih informasi perjalanan yang ingin '
                          'kamu aktifkan.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    'PREFERENSI NOTIFIKASI',
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 13),
                  _buildPengaturan(
                    icon: Icons.alarm_outlined,
                    judul: 'Pengingat Perjalanan',
                    deskripsi:
                        'Pengingat terkait jadwal perjalanan kamu.',
                    keyPengaturan: 'pengingat_perjalanan',
                  ),
                  _buildPengaturan(
                    icon: Icons.edit_calendar_outlined,
                    judul: 'Pembaruan Rencana',
                    deskripsi:
                        'Informasi mengenai perubahan rencana perjalanan.',
                    keyPengaturan: 'pembaruan_rencana',
                  ),
                  _buildPengaturan(
                    icon: Icons.explore_outlined,
                    judul: 'Rekomendasi Destinasi',
                    deskripsi:
                        'Informasi rekomendasi tempat wisata dan destinasi.',
                    keyPengaturan: 'rekomendasi_destinasi',
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEE9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: coral,
                          size: 19,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Pengaturan ini menyimpan preferensi '
                            'notifikasi akun kamu. Pengiriman '
                            'push notification belum diaktifkan.',
                            style: TextStyle(
                              color: textDark,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
