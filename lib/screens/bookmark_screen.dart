import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/penyimpanan_lokal.dart';
import '../data/data_destinasi.dart';
import 'detail_destinasi_screen.dart';

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  List<String> _daftarBookmark = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await PenyimpananLokal.ambilSemuaBookmark();
    
    // Debug (optional)
    print("Data Bookmark: $data"); 

    setState(() {
      _daftarBookmark = data;
      _isLoading = false;
    });
  }

  Future<void> _hapus(String nama) async {
    await PenyimpananLokal.hapusBookmark(nama);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Tersimpan', style: TextStyle(color: AppColors.textDark, fontSize: 18, fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _daftarBookmark.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      'Belum ada destinasi yang disimpan.\nKlik ikon bookmark di destinasi favoritmu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _daftarBookmark.length,
                  itemBuilder: (context, index) {
                    final nama = _daftarBookmark[index];
                    // FALLBACK: Kalau data nggak ketemu, pake Taman Sari
                    final data = DataDestinasi.detail[nama] ?? DataDestinasi.detail['Taman Sari']!;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailDestinasiScreen(namaDestinasi: nama),
                          ),
                        ).then((_) => _loadData());
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                data['gambar'],
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textDark)),
                                  const SizedBox(height: 4),
                                  Text(data['lokasi'], style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(6)),
                                    child: Text(data['kategori'], style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.bookmark, color: AppColors.primary),
                              onPressed: () => _hapus(nama),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}