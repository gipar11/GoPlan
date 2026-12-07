import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/gemini_service.dart';
import 'hasil_jadwal_screen.dart';

class EditJadwalTempatScreen extends StatefulWidget {
  final String namaAwal;
  final String deskripsiAwal;
  final String biayaAwal;
  final String durasiAwal;
  final Map<String, dynamic>? itineraryLama;
  final String namaKota; // <-- TAMBAHAN

  const EditJadwalTempatScreen({
    super.key, 
    this.namaAwal = 'Keraton Yogyakarta', 
    this.deskripsiAwal = 'Kenali cerita dan tradisi di kawasan istana Yogyakarta.',
    this.biayaAwal = 'Rp35.000',
    this.durasiAwal = '90 mnt',
    this.itineraryLama,
    this.namaKota = 'Yogyakarta', // <-- Default
  });

  @override
  State<EditJadwalTempatScreen> createState() => _EditJadwalTempatScreenState();
}

class _EditJadwalTempatScreenState extends State<EditJadwalTempatScreen> {
  int _selectedRekomendasiIndex = 0;

  // STATE REKOMENDASI DINAMIS
  List<Map<String, dynamic>> _rekomendasiAI = [];
  bool _isLoadingRekomendasi = true;

  @override
  void initState() {
    super.initState();
    _loadRekomendasi();
  }

  Future<void> _loadRekomendasi() async {
    try {
      final hasil = await GeminiService.getRekomendasi(
        destinasi: widget.namaKota,
        agendaSaatIni: widget.namaAwal,
        jenis: 'tempat wisata',
      );
      setState(() {
        _rekomendasiAI = hasil;
        _isLoadingRekomendasi = false;
      });
    } catch (e) {
      setState(() => _isLoadingRekomendasi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edit jadwal', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: CircleAvatar(
              backgroundColor: AppColors.secondary,
              radius: 16,
              child: Text('MG', style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('EDIT AGENDA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 1)),
            const SizedBox(height: 8),
            const Text('Ganti atau atur\nagenda ini.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary, height: 1.1)),
            const SizedBox(height: 20),

            // KARTU AGENDA SAAT INI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.brown.shade50, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.account_balance, color: Colors.brown),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('AGENDA SAAT INI', style: TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.bold)),
                        Text(widget.namaAwal, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('${widget.durasiAwal} · ${widget.biayaAwal}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(20)),
                    child: const Text('AKAN DIGANTI', style: TextStyle(fontSize: 10, color: Colors.brown, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            // INPUT JAM MULAI & DURASI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildInfoBox('Jam mulai', '11.45', Icons.access_time)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildInfoBox('Durasi', '90 mnt', Icons.hourglass_empty)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Agenda digeser ke bawah (Simulasi)')),
                            );
                          },
                          icon: const Icon(Icons.arrow_downward, size: 16),
                          label: const Text('Geser ke bawah', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Hapus Agenda?'),
                                content: const Text('Agenda ini akan dihapus dari rencana.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Batal'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Agenda dihapus! (Simulasi)')),
                                      );
                                    },
                                    child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(Icons.remove_circle_outline, size: 16),
                          label: const Text('Hapus agenda', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(color: Colors.red.shade200),
                            backgroundColor: Colors.red.shade50,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // REKOMENDASI AI HEADER
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text('Rekomendasi pengganti', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 8),
            Text('Dipilih yang searah dengan rute di ${widget.namaKota}. Nama tempat contoh, cek ulang sebelum berangkat.', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 16),

            // LIST REKOMENDASI AI (DINAMIS)
            if (_isLoadingRekomendasi)
              const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
            else if (_rekomendasiAI.isEmpty)
              const Center(child: Text('Gagal memuat rekomendasi.', style: TextStyle(color: AppColors.textMuted)))
            else
              ..._rekomendasiAI.asMap().entries.map((entry) {
                int index = entry.key;
                var item = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildRekomendasiCard(
                    index: index,
                    imageIcon: Icons.account_balance,
                    title: item['nama'] ?? 'Rekomendasi',
                    subtitle: (item['kategori'] ?? 'TEMPAT').toString().toUpperCase(),
                    desc: item['deskripsi'] ?? '-',
                    location: widget.namaKota,
                    price: 'Rp${item['biaya'] ?? 0}',
                    diff: '-',
                    isAiChoice: index == 0,
                  ),
                );
              }),

            const SizedBox(height: 16),

            // TOMBOL MINTA AI LAIN
            OutlinedButton(
              onPressed: () {
                setState(() => _isLoadingRekomendasi = true);
                _loadRekomendasi();
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                side: BorderSide(color: Colors.grey.shade300),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Minta AI cari rekomendasi lain', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),

            // KUNCI AGENDA
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kunci agenda ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      SizedBox(height: 2),
                      Text('AI tidak akan mengganti saat rencana disusun ulang', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                  Switch(value: false, onChanged: (val) {}, activeColor: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // TOMBOL AKSI (SUDAH DINAMIS)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final dataItinerary = widget.itineraryLama ?? {
                    'judul': 'Jalan-jalan santai',
                    'hari': [
                      {
                        'hari_ke': 1,
                        'tanggal': '12 Nov 2026',
                        'agenda': [
                          {'waktu': '08:00', 'nama': widget.namaAwal, 'deskripsi': widget.deskripsiAwal, 'kategori': 'Umum', 'durasi': widget.durasiAwal, 'biaya': 0}
                        ],
                      }
                    ]
                  };

                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(child: CircularProgressIndicator()),
                  );

                  try {
                    final hasilBaru = await GeminiService.gantiAgenda(
                      itineraryLama: dataItinerary,
                      agendaYangDiganti: widget.namaAwal,
                      jenisAgenda: 'tempat wisata',
                    );

                    if (context.mounted) Navigator.pop(context);
                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => HasilJadwalScreen(hasilItinerary: hasilBaru)),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal ganti agenda: $e')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Ganti Agenda', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: AppColors.textMuted)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBox(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildRekomendasiCard({
    required int index,
    required IconData imageIcon,
    required String title,
    required String subtitle,
    required String desc,
    required String location,
    required String price,
    required String diff,
    bool isAiChoice = false,
  }) {
    bool isSelected = _selectedRekomendasiIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedRekomendasiIndex = index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade200, width: isSelected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.brown.shade50, borderRadius: BorderRadius.circular(12)),
                  child: Icon(imageIcon, color: Colors.brown),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isAiChoice) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(4)),
                          child: const Text('PILIHAN AI', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(subtitle, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                Icon(isSelected ? Icons.check_circle : Icons.radio_button_unchecked, color: isSelected ? AppColors.primary : Colors.grey.shade300),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(location, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                Row(
                  children: [
                    Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(20)),
                      child: Text(diff, style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                    )
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}