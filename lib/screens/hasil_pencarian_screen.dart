
import 'package:flutter/material.dart';

class HasilPencarianDetailScreen extends StatefulWidget {
  final Map<String, dynamic> destinasi;

  const HasilPencarianDetailScreen({
    super.key,
    required this.destinasi,
  });

  @override
  State<HasilPencarianDetailScreen> createState() =>
      _HasilPencarianDetailScreenState();
}

class _HasilPencarianDetailScreenState
    extends State<HasilPencarianDetailScreen> {
  int _selectedTabIndex = 0;

  static const Color primary = Color(0xFF0B4A6F);
  static const Color accent = Color(0xFFFF6B5A);
  static const Color background = Color(0xFFEAF4FB);
  static const Color muted = Color(0xFF8496A3);

  final List<String> _tabs = [
    'Ikhtisar',
    'Atraksi',
    'Aktivitas',
  ];

  String get _nama =>
      widget.destinasi['nama']?.toString() ?? 'Destinasi';

  String get _lokasi =>
      widget.destinasi['lokasi']?.toString() ?? 'Lokasi tidak tersedia';

  String get _kategori =>
      widget.destinasi['kategori']?.toString() ?? 'Wisata';

  String get _deskripsi =>
      widget.destinasi['deskripsi']?.toString() ??
      'Belum ada deskripsi untuk destinasi ini.';

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _pageBackground =>
      _isDark ? const Color(0xFF101E29) : background;

  Color get _cardColor =>
      _isDark ? const Color(0xFF1B2D3A) : Colors.white;

  Color get _textColor =>
      _isDark ? const Color(0xFFF1F6FA) : primary;

  Color get _mutedColor =>
      _isDark ? const Color(0xFFA6B8C5) : muted;

  Color get _softColor =>
      _isDark ? const Color(0xFF294354) : const Color(0xFFDCEBF4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 115),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),

                Transform.translate(
                  offset: const Offset(0, -25),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      25,
                      20,
                      28,
                    ),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(27),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.07),
                          blurRadius: 22,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLocation(),

                        const SizedBox(height: 7),

                        Text(
                          _nama,
                          style: TextStyle(
                            color: _textColor,
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                            letterSpacing: -0.6,
                          ),
                        ),

                        const SizedBox(height: 15),

                        _buildCategory(),

                        const SizedBox(height: 24),

                        _buildTabs(),

                        const SizedBox(height: 24),

                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: _buildTabContent(),
                        ),

                        const SizedBox(height: 24),

                        _buildAiInformation(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomAction(),
          ),
        ],
      ),
    );
  }

  // HEADER TANPA FOTO
  Widget _buildHeader() {
    return Container(
      height: 310,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isDark
              ? const [
                  Color(0xFF17394C),
                  Color(0xFF101E29),
                ]
              : const [
                  Color(0xFFB8D9E9),
                  Color(0xFFEAF4FB),
                  Color(0xFFDCEBF4),
                ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 85,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: _isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.white.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.travel_explore_rounded,
                    size: 43,
                    color: _textColor,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'DESTINASI PILIHAN AI',
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Temukan pengalaman baru',
                  style: TextStyle(
                    color: _textColor.withValues(alpha: 0.75),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCircleButton(
                    Icons.arrow_back,
                    () => Navigator.pop(context),
                  ),
                  _buildCircleButton(
                    Icons.auto_awesome,
                    () {},
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton(
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: _cardColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(
            icon,
            color: _textColor,
            size: 21,
          ),
        ),
      ),
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        const Icon(
          Icons.location_on,
          color: accent,
          size: 17,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            _lokasi,
            style: TextStyle(
              color: _mutedColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategory() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: _softColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.category_outlined,
            color: _textColor,
            size: 14,
          ),
          const SizedBox(width: 7),
          Text(
            _kategori,
            style: TextStyle(
              color: _textColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // TAB MENU
  Widget _buildTabs() {
    return Row(
      children: List.generate(
        _tabs.length,
        (index) {
          final selected = _selectedTabIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 7),
                padding: const EdgeInsets.symmetric(
                  vertical: 11,
                  horizontal: 5,
                ),
                decoration: BoxDecoration(
                  color: selected ? primary : _softColor,
                  borderRadius: BorderRadius.circular(25),
                ),
                alignment: Alignment.center,
                child: Text(
                  _tabs[index],
                  style: TextStyle(
                    color: selected ? Colors.white : _textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // KONTEN TAB
  Widget _buildTabContent() {
    if (_selectedTabIndex == 0) {
      return Column(
        key: const ValueKey('ikhtisar'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang $_nama',
            style: TextStyle(
              color: _textColor,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 11),
          Text(
            _deskripsi,
            style: TextStyle(
              color: _mutedColor,
              fontSize: 13,
              height: 1.75,
            ),
          ),
        ],
      );
    }

    if (_selectedTabIndex == 1) {
      return Column(
        key: const ValueKey('atraksi'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Atraksi di $_nama',
            style: TextStyle(
              color: _textColor,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Informasi atraksi khusus untuk destinasi ini belum tersedia pada hasil pencarian AI.',
            style: TextStyle(
              color: _mutedColor,
              fontSize: 13,
              height: 1.65,
            ),
          ),
        ],
      );
    }

    return Column(
      key: const ValueKey('aktivitas'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aktivitas wisata',
          style: TextStyle(
            color: _textColor,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Informasi aktivitas khusus untuk destinasi ini belum tersedia pada hasil pencarian AI.',
          style: TextStyle(
            color: _mutedColor,
            fontSize: 13,
            height: 1.65,
          ),
        ),
      ],
    );
  }

  // INFORMASI SUMBER
  Widget _buildAiInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _softColor,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome,
            color: accent,
            size: 22,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              'Informasi destinasi ini disajikan berdasarkan hasil pencarian AI GoPlan. Periksa kembali informasi operasional sebelum berkunjung.',
              style: TextStyle(
                color: _textColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM ACTION
  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: _cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 50,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Kembali ke hasil pencarian',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.arrow_back,
                  size: 17,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
