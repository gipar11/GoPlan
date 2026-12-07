
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'edit_profil_screen.dart';
import 'login_screen.dart';
import 'bookmark_screen.dart';
import 'riwayat_screen.dart';
import '../data/penyimpanan_lokal.dart';
import '../data/rencana_service.dart';
import '../theme/theme_controller.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final supabase = Supabase.instance.client;

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get sky => _isDark
      ? const Color(0xFF101E29)
      : const Color(0xFFEAF4FB);

  Color get ocean => _isDark
      ? const Color(0xFF70B9D8)
      : const Color(0xFF0B4A6F);

  Color get coral => _isDark
      ? const Color(0xFFFF8B7D)
      : const Color(0xFFFF6B5A);

  Color get textDark => _isDark
      ? const Color(0xFFF1F6FA)
      : const Color(0xFF243B4A);

  Color get textMuted => _isDark
      ? const Color(0xFFA6B8C5)
      : const Color(0xFF8496A3);

  Color get softOcean => _isDark
      ? const Color(0xFF294354)
      : const Color(0xFFDCEBF4);

  Color get softCoral => _isDark
      ? const Color(0xFF493532)
      : const Color(0xFFFFEEE9);

  Color get softBlue => _isDark
      ? const Color(0xFF243B4C)
      : const Color(0xFFE7F0F8);

  Color get surface => _isDark
      ? const Color(0xFF1B2D3A)
      : Colors.white;

  String nama = 'Pengguna';
  String email = '';
  String tipeTraveler = 'Petualang';
  String? avatarUrl;

  int rencanaAktif = 0;
  int destinasiTersimpan = 0;
  int perjalananSelesai = 0;

  bool isLoadingProfil = true;
  bool isLoadingRingkasan = true;
  bool isSavingMinat = false;

  List<String> minatTerpilih = [];

  @override
  void initState() {
    super.initState();
    _loadProfil();
    _loadRingkasan();
  }

  Future<void> _loadProfil() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() => isLoadingProfil = false);
      }
      return;
    }

    try {
      final data = await supabase
          .from('profiles')
          .select(
            'full_name, nickname, avatar_url, tipe_traveler, minat_perjalanan',
          )
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      final metadata = user.userMetadata ?? {};

      String fallbackName =
          metadata['full_name'] ?? metadata['name'] ?? '';

      if (fallbackName.isEmpty) {
        final username = user.email?.split('@').first ?? 'Pengguna';

        fallbackName = username.isNotEmpty
            ? username[0].toUpperCase() + username.substring(1)
            : 'Pengguna';
      }

      setState(() {
        final nicknameDb = data?['nickname'] as String?;
        final fullNameDb = data?['full_name'] as String?;

        if (nicknameDb != null && nicknameDb.trim().isNotEmpty) {
          nama = nicknameDb.trim();
        } else if (fullNameDb != null &&
            fullNameDb.trim().isNotEmpty) {
          nama = fullNameDb.trim();
        } else {
          nama = fallbackName;
        }

        email = user.email ?? 'Tidak ada email';

        final databaseType = data?['tipe_traveler'] as String?;

        tipeTraveler =
            databaseType != null && databaseType.trim().isNotEmpty
                ? databaseType
                : 'Petualang';

        avatarUrl = data?['avatar_url'] as String?;

        final databaseMinat = data?['minat_perjalanan'];

        minatTerpilih = databaseMinat is List
            ? databaseMinat.map((e) => e.toString()).toList()
            : [];

        isLoadingProfil = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat profil: $e');

      if (!mounted) return;

      final metadata = user.userMetadata ?? {};

      setState(() {
        nama = metadata['full_name'] ??
            metadata['name'] ??
            user.email?.split('@').first ??
            'Pengguna';

        email = user.email ?? 'Tidak ada email';
        isLoadingProfil = false;
      });
    }
  }

  Future<void> _loadRingkasan() async {
    try {
      final hasil = await Future.wait([
        RencanaService.ambilRingkasan(),
        PenyimpananLokal.ambilSemuaBookmark(),
      ]);

      final ringkasan = hasil[0] as Map<String, int>;
      final bookmark = hasil[1] as List;

      if (!mounted) return;

      setState(() {
        rencanaAktif = ringkasan['aktif'] ?? 0;
        perjalananSelesai = ringkasan['selesai'] ?? 0;
        destinasiTersimpan = bookmark.length;
        isLoadingRingkasan = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat ringkasan: $e');

      if (!mounted) return;

      setState(() {
        isLoadingRingkasan = false;
      });
    }
  }

  Future<void> _simpanMinat(List<String> pilihan) async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    setState(() => isSavingMinat = true);

    try {
      await supabase.from('profiles').update({
        'minat_perjalanan': pilihan,
      }).eq('id', user.id);

      if (!mounted) return;

      setState(() {
        minatTerpilih = List<String>.from(pilihan);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Minat perjalanan berhasil disimpan.'),
          backgroundColor: ocean,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint('Gagal menyimpan minat: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan minat perjalanan.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSavingMinat = false);
      }
    }
  }

  Future<void> _editMinat() async {
    final daftarMinat = [
      'Wisata alam',
      'Kuliner lokal',
      'Budaya dan sejarah',
    ];

    final pilihanSementara = List<String>.from(minatTerpilih);

    final hasil = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(
                'Minat Perjalanan',
                style: TextStyle(
                  color: ocean,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih jenis perjalanan yang kamu sukai. '
                    'Kamu bisa memilih lebih dari satu.',
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ...daftarMinat.map((minat) {
                    final terpilih =
                        pilihanSementara.contains(minat);

                    return CheckboxListTile(
                      value: terpilih,
                      activeColor: ocean,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity:
                          ListTileControlAffinity.leading,
                      title: Text(
                        minat,
                        style: TextStyle(
                          color: textDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          if (value == true) {
                            if (!pilihanSementara.contains(minat)) {
                              pilihanSementara.add(minat);
                            }
                          } else {
                            pilihanSementara.remove(minat);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: textMuted),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      pilihanSementara,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ocean,
                    foregroundColor:
                        _isDark ? sky : Colors.white,
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (hasil == null) return;

    await _simpanMinat(hasil);
  }

  Future<void> _refreshProfil() async {
    setState(() {
      isLoadingProfil = true;
      isLoadingRingkasan = true;
    });

    await Future.wait([
      _loadProfil(),
      _loadRingkasan(),
    ]);
  }

  Future<void> _bukaEditProfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EditProfilScreen(),
      ),
    );

    if (!mounted) return;
    await _refreshProfil();
  }

  Future<void> _bukaRiwayat() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RiwayatScreen(),
      ),
    );

    if (!mounted) return;

    await _loadRingkasan();
  }

  Future<void> _bukaBookmark() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BookmarkScreen(),
      ),
    );

    if (!mounted) return;

    await _loadRingkasan();
  }

  Future<void> _bukaNotifikasi() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotifikasiScreen(),
      ),
    );
  }

  String _getInisial() {
    final parts = nama.trim().split(RegExp(r'\s+'));

    if (parts.isEmpty || parts.first.isEmpty) {
      return 'U';
    }

    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return parts[0][0].toUpperCase();
  }

  Future<void> _logout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          'Keluar dari akun?',
          style: TextStyle(
            color: ocean,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin keluar dari GoPlan?',
          style: TextStyle(color: textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Batal',
              style: TextStyle(color: textMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Keluar',
              style: TextStyle(
                color: coral,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await supabase.auth.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      debugPrint('Gagal logout: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal keluar dari akun.'),
        ),
      );
    }
  }

  void _tampilkanPesan(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$message belum tersedia.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: sky,
      body: SafeArea(
        top: false,
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refreshProfil,
          color: ocean,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.only(bottom: 115),
            child: Column(
              children: [
                _buildHeader(),
                Transform.translate(
                  offset: const Offset(0, -8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),
                    child: Column(
                      children: [
                        _buildKartuProfil(),
                        const SizedBox(height: 14),
                        _buildRingkasan(),
                        const SizedBox(height: 14),
                        _buildMinat(),
                        const SizedBox(height: 14),
                        _buildPengaturan(),
                        const SizedBox(height: 14),
                        _buildLogout(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 245,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _isDark
                      ? [
                          const Color(0xFF172B39),
                          sky,
                          const Color(0xFF203B4D),
                        ]
                      : [
                          const Color(0xFFF5FAFD),
                          sky,
                          const Color(0xFFD8EAF5),
                        ],
                ),
              ),
            ),
          ),
          Positioned(
            right: -48,
            top: 48,
            width: 260,
            height: 200,
            child: ClipPath(
              clipper: MountainImageClipper(),
              child: Image.asset(
                'lib/assets/images/header_jelajah.webp',
                fit: BoxFit.cover,
                alignment: const Alignment(0.7, 0.4),
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          const Color(0xFFB9D7E7),
                          const Color(0xFF6E9EB7),
                          ocean,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.landscape_rounded,
                      size: 75,
                      color: Colors.white70,
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            right: 100,
            top: 48,
            width: 115,
            height: 200,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      sky,
                      sky.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            top: MediaQuery.of(context).padding.top + 12,
            right: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'PROFIL SAYA',
                    style: TextStyle(
                      color: ocean,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  'Kenali dirimu,\njelajahi dunia.',
                  style: TextStyle(
                    color: ocean,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    height: 1.12,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 11),
                Container(
                  width: 58,
                  height: 4,
                  decoration: BoxDecoration(
                    color: coral,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 38,
            top: 100,
            child: Transform.rotate(
              angle: -0.25,
              child: Icon(
                Icons.flight_rounded,
                color: ocean,
                size: 23,
              ),
            ),
          ),
          Positioned(
            right: 58,
            top: 120,
            child: CustomPaint(
              size: const Size(50, 35),
              painter: FlightPathPainter(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKartuProfil() {
    return _card(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: softOcean,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: avatarUrl != null && avatarUrl!.isNotEmpty
                  ? Image.network(
                      avatarUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return _buildAvatarFallback();
                      },
                    )
                  : _buildAvatarFallback(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: isLoadingProfil
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ocean,
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: softOcean,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tipeTraveler,
                          style: TextStyle(
                            color: ocean,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: 8),
          Material(
            color: softCoral,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: _bukaEditProfil,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.edit_outlined,
                  color: coral,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFallback() {
    return Center(
      child: Text(
        _getInisial(),
        style: TextStyle(
          color: ocean,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildRingkasan() {
    return _card(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.map_outlined,
                color: ocean,
                size: 22,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Ringkasan Perjalanan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: ocean,
                  ),
                ),
              ),
              InkWell(
                onTap: _bukaRiwayat,
                child: Row(
                  children: [
                    Text(
                      'Lihat Detail',
                      style: TextStyle(
                        color: coral,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: coral,
                      size: 17,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildStatistik(
                  Icons.luggage_outlined,
                  isLoadingRingkasan ? '...' : '$rencanaAktif',
                  'Rencana Aktif',
                  softOcean,
                  ocean,
                  onTap: _bukaRiwayat,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _buildStatistik(
                  Icons.favorite_border,
                  isLoadingRingkasan ? '...' : '$destinasiTersimpan',
                  'Disimpan',
                  softCoral,
                  coral,
                  onTap: _bukaBookmark,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _buildStatistik(
                  Icons.check_circle_outline,
                  isLoadingRingkasan ? '...' : '$perjalananSelesai',
                  'Selesai',
                  softBlue,
                  ocean,
                  onTap: _bukaRiwayat,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistik(
    IconData icon,
    String jumlah,
    String label,
    Color warna,
    Color warnaIkon, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          constraints: const BoxConstraints(minHeight: 105),
          padding: const EdgeInsets.symmetric(
            vertical: 11,
            horizontal: 3,
          ),
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(19),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: warnaIkon),
              const SizedBox(height: 7),
              Text(
                jumlah,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: textDark,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 9,
                  color: textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMinat() {
    final interests = [
      {
        'name': 'Wisata alam',
        'icon': Icons.eco_outlined,
        'color': ocean,
        'background': softOcean,
      },
      {
        'name': 'Kuliner lokal',
        'icon': Icons.restaurant_outlined,
        'color': coral,
        'background': softCoral,
      },
      {
        'name': 'Budaya dan sejarah',
        'icon': Icons.account_balance_outlined,
        'color': ocean,
        'background': softOcean,
      },
    ];

    return _card(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.sell_outlined,
                color: ocean,
                size: 22,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Minat Perjalanan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: ocean,
                  ),
                ),
              ),
              TextButton(
                onPressed: isSavingMinat ? null : _editMinat,
                child: Text(
                  isSavingMinat ? 'Menyimpan...' : 'Edit',
                  style: TextStyle(
                    color: coral,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.only(left: 31),
            child: Text(
              'Jenis perjalanan yang kamu sukai.',
              style: TextStyle(
                fontSize: 11,
                color: textMuted,
              ),
            ),
          ),
          const SizedBox(height: 13),
          if (minatTerpilih.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Belum ada minat yang dipilih.',
                style: TextStyle(
                  color: textMuted,
                  fontSize: 11,
                ),
              ),
            )
          else
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: minatTerpilih.map((name) {
                final item = interests.firstWhere(
                  (item) => item['name'] == name,
                  orElse: () => {
                    'name': name,
                    'icon': Icons.interests_outlined,
                    'color': ocean,
                    'background': softBlue,
                  },
                );

                final icon = item['icon'] as IconData;
                final color = item['color'] as Color;
                final background = item['background'] as Color;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: color),
                      const SizedBox(width: 6),
                      Text(
                        name,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildPengaturan() {
    return _card(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.settings_outlined,
                color: ocean,
                size: 22,
              ),
              const SizedBox(width: 9),
              Text(
                'Pengaturan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: ocean,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildTemaMenu(),
          _garisPemisah(),
          _buildMenu(
            Icons.notifications_none,
            'Notifikasi',
            'Atur pemberitahuan aplikasi',
            _bukaNotifikasi,
            ocean,
            softOcean,
          ),
          _garisPemisah(),
          _buildMenu(
            Icons.help_outline,
            'Pusat Bantuan',
            'Bantuan dan informasi GoPlan',
            () => _tampilkanPesan('Pusat bantuan'),
            ocean,
            softOcean,
          ),
          _garisPemisah(),
          _buildMenu(
            Icons.shield_outlined,
            'Kebijakan Privasi',
            'Pelajari kebijakan privasi aplikasi',
            () => _tampilkanPesan('Kebijakan privasi'),
            ocean,
            softOcean,
          ),
        ],
      ),
    );
  }

  Widget _buildTemaMenu() {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, child) {
        final isDark = mode == ThemeMode.dark;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: softOcean,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isDark
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  color: ocean,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tema',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isDark ? 'Mode gelap' : 'Mode terang',
                      style: TextStyle(
                        fontSize: 10,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isDark,
                activeThumbColor: ocean,
                onChanged: (value) {
                  ThemeController.setDarkMode(value);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenu(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
    Color iconColor,
    Color iconBackground,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: ocean,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  Widget _garisPemisah() {
    return Divider(
      height: 1,
      thickness: 0.6,
      color: ocean.withValues(alpha: 0.10),
      indent: 54,
    );
  }

  Widget _buildLogout() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _logout,
        icon: const Icon(Icons.logout, size: 17),
        label: const Text(
          'Keluar dari Akun',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: coral,
          side: BorderSide(
            color: coral.withValues(alpha: 0.35),
          ),
          backgroundColor: surface,
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(20),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: ocean.withValues(alpha: 0.05),
            blurRadius: 16,
            spreadRadius: 0,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class MountainImageClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(size.width * 0.38, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.quadraticBezierTo(
      size.width * 0.27,
      size.height * 0.55,
      size.width * 0.38,
      0,
    );

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}

class FlightPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF5E9DBA).withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final path = Path();

    path.moveTo(size.width, 0);
    path.cubicTo(
      size.width * 0.65,
      size.height * 0.05,
      size.width * 0.35,
      size.height * 0.35,
      size.width * 0.25,
      size.height,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// =====================================================
// HALAMAN PENGATURAN NOTIFIKASI
// =====================================================

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  final supabase = Supabase.instance.client;

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get sky => _isDark
      ? const Color(0xFF101E29)
      : const Color(0xFFEAF4FB);

  Color get ocean => _isDark
      ? const Color(0xFF70B9D8)
      : const Color(0xFF0B4A6F);

  Color get coral => _isDark
      ? const Color(0xFFFF8B7D)
      : const Color(0xFFFF6B5A);

  Color get textDark => _isDark
      ? const Color(0xFFF1F6FA)
      : const Color(0xFF243B4A);

  Color get textMuted => _isDark
      ? const Color(0xFFA6B8C5)
      : const Color(0xFF8496A3);

  Color get surface => _isDark
      ? const Color(0xFF1B2D3A)
      : Colors.white;

  bool isLoading = true;
  bool isSaving = false;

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

      final raw = data?['pengaturan_notifikasi'];

      if (raw is Map) {
        if (!mounted) return;

        setState(() {
          for (final key in pengaturan.keys) {
            final value = raw[key];
            if (value is bool) {
              pengaturan[key] = value;
            }
          }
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
    if (isSaving) return;

    final user = supabase.auth.currentUser;
    if (user == null) return;

    final sebelumnya = pengaturan[key] ?? true;
    final pengaturanBaru = Map<String, bool>.from(pengaturan);
    pengaturanBaru[key] = value;

    setState(() {
      pengaturan[key] = value;
      isSaving = true;
    });

    try {
      await supabase.from('profiles').update({
        'pengaturan_notifikasi': pengaturanBaru,
      }).eq('id', user.id);
    } catch (e) {
      if (mounted) {
        setState(() => pengaturan[key] = sebelumnya);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan pengaturan: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget _itemPengaturan({
    required IconData icon,
    required String judul,
    required String deskripsi,
    required String keyPengaturan,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _isDark
              ? const Color(0xFF294354)
              : const Color(0xFFE7EEF3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: sky,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: ocean,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: TextStyle(
                    color: textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  deskripsi,
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: pengaturan[keyPengaturan] ?? true,
            activeThumbColor: ocean,
            onChanged: isSaving
                ? null
                : (value) => _ubahPengaturan(
                      keyPengaturan,
                      value,
                    ),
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
        backgroundColor: surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textDark,
            size: 19,
          ),
        ),
        title: Text(
          'Notifikasi',
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(color: ocean),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      color: ocean,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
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
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih informasi perjalanan yang ingin kamu aktifkan.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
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
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 13),
                  _itemPengaturan(
                    icon: Icons.alarm_outlined,
                    judul: 'Pengingat Perjalanan',
                    deskripsi:
                        'Pengingat terkait jadwal perjalanan kamu.',
                    keyPengaturan: 'pengingat_perjalanan',
                  ),
                  _itemPengaturan(
                    icon: Icons.edit_calendar_outlined,
                    judul: 'Pembaruan Rencana',
                    deskripsi:
                        'Informasi mengenai perubahan rencana perjalanan.',
                    keyPengaturan: 'pembaruan_rencana',
                  ),
                  _itemPengaturan(
                    icon: Icons.explore_outlined,
                    judul: 'Rekomendasi Destinasi',
                    deskripsi:
                        'Informasi rekomendasi tempat wisata dan destinasi.',
                    keyPengaturan: 'rekomendasi_destinasi',
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _isDark
                          ? const Color(0xFF493532)
                          : const Color(0xFFFFEEE9),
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
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Pengaturan ini menyimpan preferensi notifikasi akun. Pengiriman push notification belum diaktifkan.',
                            style: TextStyle(
                              color: textDark,
                              fontSize: 11,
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
