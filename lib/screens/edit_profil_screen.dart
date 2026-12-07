
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();

  final Color pageColor = const Color(0xFFFFFCF6);
  final Color primaryColor = const Color(0xFF148269);

  final _namaController = TextEditingController();
  final _panggilanController = TextEditingController();
  final _emailController = TextEditingController();
  final _teleponController = TextEditingController();

  String _tipeTraveler = 'Traveler mandiri';
  String? _avatarUrl;

  XFile? _fotoBaru;
  Uint8List? _fotoBytes;

  bool _isLoading = true;
  bool _isSaving = false;

  final List<String> _daftarTipeTraveler = [
    'Traveler mandiri',
    'Traveler grup',
    'Backpacker',
    'Keluarga',
  ];

  @override
  void initState() {
    super.initState();
    _loadDataProfil();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _panggilanController.dispose();
    _emailController.dispose();
    _teleponController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : primaryColor,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _loadDataProfil() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showMessage('Silakan login terlebih dahulu.', error: true);
      }
      return;
    }

    try {
      final data = await supabase
          .from('profiles')
          .select(
            'full_name, nickname, phone_number, tipe_traveler, avatar_url',
          )
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      final metadata = user.userMetadata ?? {};

      final namaDb = data?['full_name'] as String?;
      final panggilanDb = data?['nickname'] as String?;
      final teleponDb = data?['phone_number'] as String?;
      final tipeDb = data?['tipe_traveler'] as String?;
      final avatarDb = data?['avatar_url'] as String?;

      final tipeTersimpan =
          (tipeDb != null && tipeDb.trim().isNotEmpty)
              ? tipeDb.trim()
              : 'Traveler mandiri';

      setState(() {
        _namaController.text =
            namaDb ?? metadata['full_name']?.toString() ?? '';

        _panggilanController.text =
            panggilanDb ?? metadata['nickname']?.toString() ?? '';

        _emailController.text = user.email ?? '';
        _teleponController.text = teleponDb ?? '';

        _avatarUrl = avatarDb;
        _tipeTraveler = tipeTersimpan;

        if (!_daftarTipeTraveler.contains(_tipeTraveler)) {
          _daftarTipeTraveler.add(_tipeTraveler);
        }

        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat profil: $e');

      if (!mounted) return;

      setState(() => _isLoading = false);
      _showMessage('Gagal memuat profil: $e', error: true);
    }
  }

  Future<void> _pilihAvatar() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1024,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (bytes.length > 2 * 1024 * 1024) {
        _showMessage(
          'Ukuran foto maksimal 2 MB.',
          error: true,
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        _fotoBaru = image;
        _fotoBytes = bytes;
      });
    } catch (e) {
      debugPrint('Gagal memilih foto: $e');
      _showMessage('Gagal memilih foto: $e', error: true);
    }
  }

  Future<String?> _uploadAvatar(String userId) async {
    if (_fotoBaru == null || _fotoBytes == null) {
      return _avatarUrl;
    }

    final extension = _fotoBaru!.name.split('.').last.toLowerCase();

    final contentType = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'jpg' || 'jpeg' => 'image/jpeg',
      _ => null,
    };

    if (contentType == null) {
      throw Exception('Format gambar tidak didukung.');
    }

    final namaFile =
        '$userId/${DateTime.now().millisecondsSinceEpoch}.$extension';

    await supabase.storage.from('avatars').uploadBinary(
      namaFile,
      _fotoBytes!,
      fileOptions: FileOptions(
        contentType: contentType,
        upsert: false,
      ),
    );

    return supabase.storage.from('avatars').getPublicUrl(namaFile);
  }

  Future<void> _simpanProfil() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      _showMessage('Silakan login terlebih dahulu.', error: true);
      return;
    }

    final nama = _namaController.text.trim();
    final panggilan = _panggilanController.text.trim();
    final email = _emailController.text.trim();
    final telepon = _teleponController.text.trim();

    if (nama.isEmpty) {
      _showMessage('Nama lengkap tidak boleh kosong.', error: true);
      return;
    }

    if (panggilan.isEmpty) {
      _showMessage('Nama panggilan tidak boleh kosong.', error: true);
      return;
    }

    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showMessage('Format email tidak valid.', error: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Upload avatar jika pengguna memilih foto baru.
      final avatarBaru = await _uploadAvatar(user.id);

      // Simpan informasi profil ke tabel profiles.
      await supabase.from('profiles').update({
        'full_name': nama,
        'nickname': panggilan,
        'phone_number': telepon.isEmpty ? null : telepon,
        'tipe_traveler': _tipeTraveler,
        'avatar_url': avatarBaru,
      }).eq('id', user.id);

      // Perbarui email melalui Supabase Authentication.
      final emailBerubah = email != (user.email ?? '');

      if (emailBerubah) {
        await supabase.auth.updateUser(
          UserAttributes(email: email),
        );
      }

      if (!mounted) return;

      setState(() {
        _avatarUrl = avatarBaru;
        _fotoBaru = null;
        _fotoBytes = null;
      });

      if (emailBerubah) {
        _showMessage(
          'Profil tersimpan. Silakan cek email baru untuk konfirmasi.',
        );
      } else {
        _showMessage('Profil berhasil diperbarui.');
      }

      Navigator.pop(context, true);
    } on AuthException catch (e) {
      debugPrint('Error Supabase Auth: ${e.message}');
      _showMessage(
        'Profil mungkin sudah tersimpan, tetapi perubahan email gagal: ${e.message}',
        error: true,
      );
    } on StorageException catch (e) {
      debugPrint('Error Storage: ${e.message}');
      _showMessage(
        'Gagal mengunggah avatar: ${e.message}',
        error: true,
      );
    } on PostgrestException catch (e) {
      debugPrint('Error Database: ${e.message}');
      _showMessage(
        'Gagal menyimpan database: ${e.message}',
        error: true,
      );
    } catch (e) {
      debugPrint('Error simpan profil: $e');
      _showMessage('Gagal menyimpan profil: $e', error: true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF26382F),
        ),
      ),
    );
  }

  Widget _inputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: primaryColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    ImageProvider? imageProvider;

    if (_fotoBytes != null) {
      imageProvider = MemoryImage(_fotoBytes!);
    } else if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      imageProvider = NetworkImage(_avatarUrl!);
    }

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 52,
                backgroundColor: const Color(0xFFDCEFE8),
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? Icon(
                        Icons.person,
                        size: 55,
                        color: primaryColor,
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Material(
                  color: primaryColor,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _isSaving ? null : _pilihAvatar,
                    child: const Padding(
                      padding: EdgeInsets.all(9),
                      child: Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _isSaving ? null : _pilihAvatar,
            child: Text(
              'Ubah Foto Profil',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipeTraveler() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Tipe Traveler'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _daftarTipeTraveler.contains(_tipeTraveler)
                  ? _tipeTraveler
                  : null,
              isExpanded: true,
              icon: Icon(
                Icons.arrow_drop_down,
                color: primaryColor,
              ),
              items: _daftarTipeTraveler.toSet().map((tipe) {
                return DropdownMenuItem<String>(
                  value: tipe,
                  child: Text(tipe),
                );
              }).toList(),
              onChanged: _isSaving
                  ? null
                  : (String? value) {
                      if (value != null) {
                        setState(() => _tipeTraveler = value);
                      }
                    },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        title: const Text(
          'Edit Profil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: const Color(0xFF26382F),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAvatar(),
                    const SizedBox(height: 32),

                    _inputField(
                      label: 'Nama Lengkap',
                      controller: _namaController,
                      hint: 'Masukkan nama lengkap',
                    ),
                    const SizedBox(height: 20),

                    _inputField(
                      label: 'Nama Panggilan',
                      controller: _panggilanController,
                      hint: 'Masukkan nama panggilan',
                    ),
                    const SizedBox(height: 20),

                    _inputField(
                      label: 'Email',
                      controller: _emailController,
                      hint: 'Masukkan email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),

                    _inputField(
                      label: 'Nomor HP',
                      controller: _teleponController,
                      hint: 'Masukkan nomor HP',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 20),

                    _buildTipeTraveler(),
                    const SizedBox(height: 36),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _simpanProfil,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              primaryColor.withValues(alpha: 0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Simpan Perubahan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
