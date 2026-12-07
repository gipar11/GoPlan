
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/data_destinasi.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';
import 'detail_destinasi_screen.dart';

class JelajahScreen extends StatefulWidget {
  const JelajahScreen({super.key});

  @override
  State<JelajahScreen> createState() => _JelajahScreenState();
}

class _JelajahScreenState extends State<JelajahScreen>
    with SingleTickerProviderStateMixin {
  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get sky =>
      _isDark ? AppColors.darkBackground : AppColors.sky;

  Color get ocean =>
      _isDark ? AppColors.darkOcean : AppColors.ocean;

  Color get coral =>
      _isDark ? AppColors.darkCoral : AppColors.coral;

  Color get surface =>
      _isDark ? AppColors.darkSurface : Colors.white;

  Color get textMain =>
      _isDark ? AppColors.darkText : AppColors.textDark;

  Color get textMuted =>
      _isDark ? AppColors.darkTextMuted : AppColors.textMuted;

  Color get softBlue =>
      _isDark ? AppColors.darkSoftBlue : AppColors.softBlue;

  final PageController _pageController = PageController();

  late final AnimationController _pageAnimationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  int _currentBanner = 0;
  int _selectedCategory = 3;

  String? _avatarUrl;
  bool _isLoadingAvatar = true;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Alam', 'icon': Icons.park_outlined},
    {'name': 'Budaya', 'icon': Icons.account_balance_outlined},
    {'name': 'Pantai', 'icon': Icons.beach_access_outlined},
    {'name': 'Semua', 'icon': Icons.grid_view_rounded},
  ];

  List<Map<String, String>> get _destinations =>
      DataDestinasi.populer;

  // Lima destinasi utama yang ditampilkan pada carousel pilihan.
  // Daftar Jelajahi Destinasi tetap menggunakan seluruh 15 data.
  List<Map<String, String>> get _featuredDestinations {
    const featuredNames = [
      'Rumah Gadang',
      'Gunung Bromo',
      'Jam Gadang',
      'Labuan Bajo',
      'Danau Toba',
    ];

    final destinationsByName = {
      for (final destination in _destinations)
        destination['name']: destination,
    };

    return featuredNames
        .map((name) => destinationsByName[name])
        .whereType<Map<String, String>>()
        .toList();
  }

  List<Map<String, String>> get _filteredDestinations {
    if (_selectedCategory == 3) {
      return _destinations;
    }

    final category = _categories[_selectedCategory]['name']
        .toString()
        .toLowerCase();

    return _destinations.where((item) {
      final itemCategory =
          (item['category'] ?? '').trim().toLowerCase();

      return itemCategory == category;
    }).toList();
  }

  String get _namaUser {
    final user = Supabase.instance.client.auth.currentUser;
    final metadata = user?.userMetadata ?? {};

    final namaMetadata =
        metadata['full_name'] ?? metadata['name'];

    if (namaMetadata != null &&
        namaMetadata.toString().trim().isNotEmpty) {
      return namaMetadata.toString();
    }

    final email = user?.email ?? '';

    if (email.contains('@')) {
      final username = email.split('@').first;

      if (username.isNotEmpty) {
        return username[0].toUpperCase() +
            username.substring(1);
      }
    }

    return 'Pengguna';
  }

  String get _inisialUser {
    final bagian = _namaUser.trim().split(RegExp(r'\s+'));

    if (bagian.isEmpty || bagian.first.isEmpty) {
      return 'U';
    }

    if (bagian.length > 1) {
      return '${bagian[0][0]}${bagian[1][0]}'
          .toUpperCase();
    }

    return bagian.first[0].toUpperCase();
  }

  TextStyle _font({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color ?? textMain,
      letterSpacing: letterSpacing,
    );
  }

  @override
  void initState() {
    super.initState();

    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _pageAnimationController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.045),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _pageAnimationController.forward();
    _loadAvatar();
  }

  Future<void> _loadAvatar() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoadingAvatar = false;
        });
      }
      return;
    }

    try {
      final data = await supabase
          .from('profiles')
          .select('avatar_url')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        _avatarUrl = data?['avatar_url'] as String?;
        _isLoadingAvatar = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat foto profil: $e');

      if (!mounted) return;

      setState(() {
        _isLoadingAvatar = false;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pageAnimationController.dispose();
    super.dispose();
  }

  void _bukaDetail(String nama) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailDestinasiScreen(
          namaDestinasi: nama,
        ),
      ),
    );
  }

  void _bukaDetailAI(Map<String, dynamic> item) {
    final nama = (item['nama'] ?? item['name'] ?? 'Destinasi').toString().trim();

    // Gunakan detail lokal dan foto aset jika hasil AI cocok dengan katalog.
    // Untuk destinasi di luar katalog, jangan mengarang foto/tiket/jam.
    final namaNormal = nama.toLowerCase().replaceAll(RegExp(r'\\s+'), ' ').trim();
    Map<String, dynamic>? detailLokal;
    for (final entry in DataDestinasi.detail.entries) {
      final keyNormal =
          entry.key.toLowerCase().replaceAll(RegExp(r'\\s+'), ' ').trim();
      if (keyNormal == namaNormal) {
        detailLokal = entry.value;
        break;
      }
    }

    final detail = <String, dynamic>{
      ...?detailLokal,
      'lokasi': (item['lokasi'] ??
              item['location'] ??
              detailLokal?['lokasi'] ??
              'Informasi lokasi belum tersedia')
          .toString(),
      'deskripsi': (item['deskripsi'] ??
              item['description'] ??
              detailLokal?['deskripsi'] ??
              'Informasi detail destinasi belum tersedia.')
          .toString(),
      'tiket': (item['tiket'] ??
              item['harga_tiket'] ??
              detailLokal?['tiket'] ??
              'Periksa tarif resmi pengelola')
          .toString(),
      'jam': (item['jam'] ??
              item['jam_buka'] ??
              detailLokal?['jam'] ??
              'Periksa jadwal resmi pengelola')
          .toString(),
      'durasi': (item['durasi'] ??
              detailLokal?['durasi'] ??
              'Menyesuaikan aktivitas')
          .toString(),
      'gambar': (item['gambar'] ??
              item['image'] ??
              item['gambar_url'] ??
              detailLokal?['gambar'] ??
              '')
          .toString(),
      'tips': (item['tips'] ??
              detailLokal?['tips'] ??
              'Periksa informasi terbaru dari pengelola sebelum berkunjung.')
          .toString(),
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailDestinasiScreen(
          namaDestinasi: nama,
          dataDestinasi: detail,
        ),
      ),
    );
  }

  Widget _buildAvatarFallback() {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      color: surface,
      child: Text(
        _inisialUser,
        style: _font(
          size: 15,
          weight: FontWeight.w800,
          color: ocean,
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: surface,
        border: Border.all(
          color: ocean.withValues(
            alpha: _isDark ? 0.25 : 0.15,
          ),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: ocean.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: _isLoadingAvatar
            ? Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ocean,
                  ),
                ),
              )
            : (_avatarUrl != null &&
                    _avatarUrl!.trim().isNotEmpty)
                ? Image.network(
                    _avatarUrl!,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return _buildAvatarFallback();
                    },
                  )
                : _buildAvatarFallback(),
      ),
    );
  }

  Widget _placeholderGambar({
    double? width,
    double? height,
    double iconSize = 30,
  }) {
    return Container(
      width: width,
      height: height,
      color: softBlue,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        color: ocean.withValues(alpha: 0.65),
        size: iconSize,
      ),
    );
  }

  Widget _gambarDestinasi(
    String? path, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    double iconSize = 30,
  }) {
    if (path == null || path.trim().isEmpty) {
      return _placeholderGambar(
        width: width,
        height: height,
        iconSize: iconSize,
      );
    }

    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) {
        return _placeholderGambar(
          width: width,
          height: height,
          iconSize: iconSize,
        );
      },
    );
  }

  // ==========================================
  // SEARCH DESTINASI
  // ==========================================

  void _bukaPencarian() {
    final controller = TextEditingController();

    String selectedFilter = 'Semua';
    bool isLoading = false;
    String? errorMessage;

    List<Map<String, dynamic>> hasilAI = [];
    List<Map<String, dynamic>> semuaHasilAI = [];

    final filters = ['Semua', 'Alam', 'Budaya', 'Pantai'];

    List<Map<String, dynamic>> filterHasilDestinasi(
      List<Map<String, dynamic>> source,
      String filter,
    ) {
      if (filter == 'Semua') {
        return List<Map<String, dynamic>>.from(source);
      }

      return source.where((item) {
        final kategori =
            (item['kategori'] ?? item['category'] ?? '').toString().toLowerCase();
        return kategori.contains(filter.toLowerCase());
      }).toList();
    }

    Future<void> cariDestinasi(
      StateSetter setModalState,
    ) async {
      final query = controller.text.trim();

      if (query.isEmpty || isLoading) return;

      setModalState(() {
        isLoading = true;
        errorMessage = null;
        hasilAI = [];
        semuaHasilAI = [];
      });

      try {
        final result = await GeminiService.searchDestinations(
          query: query,
        );

        setModalState(() {
          semuaHasilAI = List<Map<String, dynamic>>.from(result);
          hasilAI = filterHasilDestinasi(semuaHasilAI, selectedFilter);

          isLoading = false;

          if (hasilAI.isEmpty) {
            errorMessage = 'Destinasi tidak ditemukan.';
          }
        });
      } catch (e) {
        setModalState(() {
          isLoading = false;
          errorMessage = 'Pencarian gagal: $e';
        });
      }
    }


    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup pencarian',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Material(
              color: Colors.transparent,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dialogContext),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 16,
                          sigmaY: 16,
                        ),
                        child: Container(
                          color: ocean.withValues(alpha: 0.28),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 380,
                            maxHeight:
                                MediaQuery.of(context).size.height * 0.72,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 20,
                                sigmaY: 20,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(17),
                                decoration: BoxDecoration(
                                  color: surface.withValues(alpha: 0.97),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: ocean.withValues(
                                      alpha: _isDark ? 0.22 : 0.12,
                                    ),
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Mau ke mana?',
                                            style: _font(
                                              size: 21,
                                              weight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            Navigator.pop(dialogContext);
                                          },
                                          icon: Icon(
                                            Icons.close,
                                            color: ocean,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: controller,
                                      autofocus: true,
                                      textInputAction:
                                          TextInputAction.search,
                                      onSubmitted: (_) {
                                        cariDestinasi(setModalState);
                                      },
                                      style: _font(size: 13),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Cari kota atau destinasi...',
                                        hintStyle: _font(
                                          size: 12,
                                          color: textMuted,
                                        ),
                                        prefixIcon: Icon(
                                          Icons.search,
                                          color: ocean,
                                        ),
                                        suffixIcon: IconButton(
                                          onPressed: isLoading
                                              ? null
                                              : () {
                                                  cariDestinasi(
                                                    setModalState,
                                                  );
                                                },
                                          icon: Icon(
                                            Icons.arrow_forward,
                                            color: coral,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: sky,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    Text(
                                      'Hasil pencarian',
                                      style: _font(
                                        size: 13,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 9),
                                    Expanded(
                                      child: isLoading
                                          ? Center(
                                              child:
                                                  CircularProgressIndicator(
                                                color: ocean,
                                              ),
                                            )
                                          : errorMessage != null
                                              ? Center(
                                                  child: Text(
                                                    errorMessage!,
                                                    textAlign:
                                                        TextAlign.center,
                                                    style: _font(size: 12),
                                                  ),
                                                )
                                              : hasilAI.isEmpty
                                                  ? Center(
                                                      child: Text(
                                                        'Masukkan nama kota atau destinasi untuk mencari.',
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: _font(
                                                          size: 12,
                                                          color: textMuted,
                                                        ),
                                                      ),
                                                    )
                                                  : ListView.separated(
                                                      itemCount: hasilAI.length,
                                                      separatorBuilder:
                                                          (_, __) =>
                                                              const SizedBox(
                                                        height: 9,
                                                      ),
                                                      itemBuilder:
                                                          (context, index) {
                                                        final item =
                                                            hasilAI[index];

                                                        final nama =
                                                            (item['nama'] ?? '')
                                                                .toString();
                                                        final lokasi =
                                                            (item['lokasi'] ??
                                                                    '')
                                                                .toString();
                                                        final kategori =
                                                            (item['kategori'] ??
                                                                    '')
                                                                .toString();
                                                        final deskripsi =
                                                            (item['deskripsi'] ??
                                                                    '')
                                                                .toString();

                                                        return InkWell(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(13),
                                                          onTap: () {
                                                            Navigator.pop(dialogContext);
                                                            _bukaDetailAI(item);
                                                          },
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(11),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: softBlue
                                                                  .withValues(
                                                                alpha: _isDark
                                                                    ? 0.75
                                                                    : 0.85,
                                                              ),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          13),
                                                            ),
                                                            child: Row(
                                                              children: [
                                                                Container(
                                                                  width: 45,
                                                                  height: 45,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color:
                                                                        surface,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                                10),
                                                                  ),
                                                                  child: Icon(
                                                                    Icons
                                                                        .location_on_outlined,
                                                                    color:
                                                                        ocean,
                                                                    size: 23,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                  width: 11,
                                                                ),
                                                                Expanded(
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Text(
                                                                        nama,
                                                                        maxLines:
                                                                            1,
                                                                        overflow:
                                                                            TextOverflow
                                                                                .ellipsis,
                                                                        style:
                                                                            _font(
                                                                          size:
                                                                              12,
                                                                          weight:
                                                                              FontWeight.w800,
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        height:
                                                                            3,
                                                                      ),
                                                                      Text(
                                                                        lokasi,
                                                                        maxLines:
                                                                            1,
                                                                        overflow:
                                                                            TextOverflow
                                                                                .ellipsis,
                                                                        style:
                                                                            _font(
                                                                          size:
                                                                              10,
                                                                          color:
                                                                              textMuted,
                                                                        ),
                                                                      ),
                                                                      Text(
                                                                        kategori,
                                                                        style:
                                                                            _font(
                                                                          size:
                                                                              10,
                                                                          color:
                                                                              coral,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                Icon(
                                                                  Icons
                                                                      .arrow_forward_ios,
                                                                  color: ocean,
                                                                  size: 14,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                    ),
                                    const SizedBox(height: 12),
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: filters.map((filter) {
                                          final selected =
                                              selectedFilter == filter;

                                          return GestureDetector(
                                            onTap: () {
                                              setModalState(() {
                                                selectedFilter = filter;

                                                if (semuaHasilAI.isNotEmpty) {
                                                  hasilAI = filterHasilDestinasi(
                                                    semuaHasilAI,
                                                    filter,
                                                  );
                                                  errorMessage = hasilAI.isEmpty
                                                      ? 'Tidak ada destinasi pada kategori ini.'
                                                      : null;
                                                }
                                              });
                                            },
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              margin: const EdgeInsets.only(
                                                right: 7,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 13,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: selected ? ocean : sky,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                filter,
                                                style: _font(
                                                  size: 10,
                                                  weight: FontWeight.w700,
                                                  color: selected
                                                      ? Colors.white
                                                      : ocean,
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      transitionBuilder:
          (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.95,
              end: 1,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
            ),
            child: child,
          ),
        );
      },
    ).whenComplete(controller.dispose);
  }

  // ==========================================
  // HALAMAN UTAMA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final destinations = _filteredDestinations;

    return Scaffold(
      backgroundColor: sky,
      body: Stack(
        children: [
          // BACKGROUND FOTO BLUR TRANSPARAN
          // Hanya foto header_jelajah.webp: tanpa gradient/tint tambahan.
          Positioned.fill(
            child: Opacity(
              opacity: 0.58,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: 22,
                  sigmaY: 22,
                ),
                child: Image.asset(
                  'lib/assets/images/header_jelajah.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('Background Jelajah gagal dimuat: $error');
                    return const SizedBox.expand();
                  },
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildHeader(),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        child: _buildFeaturedSection(),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          18,
                          20,
                          130,
                        ),
                        child: _buildNearbySection(destinations),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return SizedBox(
      height: 196,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'lib/assets/images/goplan_logo.webp',
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) {
                        return Icon(
                          Icons.travel_explore,
                          color: ocean,
                          size: 42,
                        );
                      },
                    ),
                    const SizedBox(width: 9),
                    Text(
                      'GoPlan',
                      style: GoogleFonts.sora(
                        color: ocean,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.8,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
                _buildAvatar(),
              ],
            ),
            const SizedBox(height: 11),
            GestureDetector(
              onTap: _bukaPencarian,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 14,
                    sigmaY: 14,
                  ),
                  child: Container(
                    height: 55,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                    ),
                    decoration: BoxDecoration(
                      color: surface.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: ocean.withValues(
                          alpha: _isDark ? 0.18 : 0.12,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search,
                          color: ocean,
                          size: 21,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mau ke mana?',
                                style: _font(
                                  size: 12,
                                  weight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Cari kota atau destinasi...',
                                style: _font(
                                  size: 10,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 31,
                          height: 31,
                          decoration: BoxDecoration(
                            color: coral,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 58,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final selected = _selectedCategory == index;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = index;
                      });
                    },
                    child: AnimatedScale(
                      scale: selected ? 1.04 : 1,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutBack,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        width: 62,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? ocean
                              : surface.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: ocean.withValues(
                              alpha: _isDark ? 0.18 : 0.12,
                            ),
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: ocean.withValues(alpha: 0.18),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              category['icon'] as IconData,
                              color: selected ? sky : ocean,
                              size: 20,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              category['name'] as String,
                              textAlign: TextAlign.center,
                              style: _font(
                                size: 9,
                                weight: FontWeight.w700,
                                color: selected ? sky : textMain,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // FEATURED DESTINATIONS
  // ==========================================

  Widget _buildFeaturedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Destinasi Pilihan',
              style: _font(
                size: 19,
                weight: FontWeight.w800,
              ),
            ),
            Text(
              '${_featuredDestinations.isEmpty ? 0 : _currentBanner + 1}/${_featuredDestinations.length}',
              style: _font(
                size: 12,
                weight: FontWeight.w700,
                color: textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_featuredDestinations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 35),
            child: Center(
              child: Text(
                'Belum ada destinasi unggulan.',
                style: _font(color: textMuted),
              ),
            ),
          )
        else
          SizedBox(
            height: 265,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _featuredDestinations.length,
              onPageChanged: (index) {
                setState(() {
                  _currentBanner = index;
                });
              },
              itemBuilder: (context, index) {
                final item = _featuredDestinations[index];

                return TweenAnimationBuilder<double>(
                  key: ValueKey('featured_$index'),
                  tween: Tween(
                    begin: 0.96,
                    end: 1,
                  ),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: GestureDetector(
                    onTap: () => _bukaDetail(item['name']!),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: ocean.withValues(alpha: 0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _gambarDestinasi(
                              item['image'],
                              iconSize: 45,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.78),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 14,
                              left: 14,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: coral,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'PILIHAN GOPLAN',
                                  style: _font(
                                    size: 10,
                                    weight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 17,
                              right: 17,
                              bottom: 15,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          item['location'] ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: _font(
                                            size: 11,
                                            weight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['name'] ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: _font(
                                      size: 23,
                                      weight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['description'] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: _font(
                                      size: 10,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Lihat destinasi',
                                        style: _font(
                                          size: 11,
                                          weight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward,
                                        color: Colors.white,
                                        size: 17,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        if (_featuredDestinations.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _featuredDestinations.length,
              (index) {
                final active = _currentBanner == index;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 21 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? coral
                        : ocean.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // ==========================================
  // DISCOVER DESTINATIONS
  // ==========================================

  Widget _buildNearbySection(
    List<Map<String, String>> destinations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jelajahi Destinasi',
          style: _font(
            size: 19,
            weight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        if (destinations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 25),
            child: Center(
              child: Text(
                'Belum ada destinasi pada kategori ini.',
                style: _font(color: textMuted),
              ),
            ),
          )
        else
          SizedBox(
            height: 198,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: destinations.length,
              itemBuilder: (context, index) {
                final item = destinations[index];

                return TweenAnimationBuilder<double>(
                  key: ValueKey('destination_$index'),
                  tween: Tween(
                    begin: 0.92,
                    end: 1,
                  ),
                  duration: Duration(
                    milliseconds: 300 + (index * 60),
                  ),
                  curve: Curves.easeOutCubic,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: GestureDetector(
                    onTap: () => _bukaDetail(item['name']!),
                    child: Container(
                      width: 164,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: ocean.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(18),
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: _gambarDestinasi(
                                  item['image'],
                                  iconSize: 30,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              10,
                              8,
                              10,
                              9,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'] ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _font(
                                    size: 12,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 11,
                                      color: coral,
                                    ),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Text(
                                        item['location'] ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: _font(
                                          size: 9,
                                          color: textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
