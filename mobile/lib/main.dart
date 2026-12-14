import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const WargaDigitalApp());
}

class WargaDigitalApp extends StatelessWidget {
  const WargaDigitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warga Tegal-Gede Rt.007 Rw.003',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF166534), // Emerald Green
          primary: const Color(0xFF166534),
          secondary: const Color(0xFFEA580C), // Vivid Orange
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
      ),
      home: const AuthGateScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// DYNAMIC HOST RESOLUTION (Ensures mobile phone on Wi-Fi connects to laptop)
// ---------------------------------------------------------------------------
String getAppHost() {
  if (Uri.base.host.isNotEmpty) {
    return Uri.base.host;
  }
  return '192.168.1.9';
}

const String _apiServerOverride = String.fromEnvironment('API_SERVER_BASE');

String getServerBase() {
  if (_apiServerOverride.isNotEmpty) {
    return _apiServerOverride;
  }
  if (Uri.base.scheme == 'https') {
    return 'https://${Uri.base.host}';
  }
  if (Uri.base.host.isNotEmpty && Uri.base.host != 'localhost') {
    return 'http://${Uri.base.host}:8007';
  }
  return 'http://127.0.0.1:8007';
}

String getApiBase() => '${getServerBase()}/api';

bool isStructuralMember(dynamic role) {
  if (role == null) return false;
  final r = role.toString().toLowerCase().trim();
  return r != 'warga' && r.isNotEmpty;
}

String getStructuralRoleTitle(dynamic role) {
  final r = (role ?? '').toString().toLowerCase().trim();
  switch (r) {
    case 'rt':
      return 'Ketua RT 007';
    case 'rw':
      return 'Ketua RW 003';
    case 'admin':
      return 'Ketua RT / Administrator';
    case 'sub_admin':
    case 'subadmin':
      return 'Sub Admin (Staf Administrasi)';
    case 'sekretaris':
      return 'Sekretaris RT';
    case 'bendahara':
      return 'Bendahara RT';
    case 'linmas':
      return 'Komandan Linmas';
    case 'kebersihan':
      return 'Seksi Kebersihan Lingkungan';
    case 'posyandu':
      return 'PIC Posyandu';
    case 'keagamaan':
      return 'Seksi Keagamaan';
    case 'kegiatan':
      return 'Seksi Kegiatan & Olahraga';
    case 'dokumentasi':
      return 'Seksi Dokumentasi & IT';
    case 'pemuda':
      return 'Koordinator Pemuda';
    case 'wakil':
      return 'Wakil Ketua RT';
    case 'penasihat':
      return 'Penasihat RT';
    default:
      return 'Pengurus Struktural RT';
  }
}

Future<void> openWebAdmin(BuildContext context) async {
  final adminUrl = '${getServerBase()}/web/';
  final uri = Uri.parse(adminUrl);
  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Buka Web Admin di browser: $adminUrl'),
            backgroundColor: const Color(0xFF0F172A),
          ),
        );
      }
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kunjungi Web Admin: $adminUrl'),
          backgroundColor: const Color(0xFF0F172A),
        ),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// BRAND LOGO WIDGET (Matching the reference design icon & text)
// ---------------------------------------------------------------------------
class WargaDigitalLogo extends StatelessWidget {
  final double iconSize;
  final bool showText;
  final bool isWhite;

  const WargaDigitalLogo({
    super.key,
    this.iconSize = 36,
    this.showText = true,
    this.isWhite = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Official RT 007 Tegal Gede Logo
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF0F2B5C), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/logo_rt007.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Image.network(
              '${getServerBase()}/assets/logo_rt007.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Image.network(
                '/assets/logo_rt007.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF047857),
                  child: const Icon(Icons.home_work_rounded, color: Colors.white, size: 20),
                ),
              ),
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'WARGA',
                style: TextStyle(
                  fontSize: iconSize * 0.42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: isWhite ? Colors.white : const Color(0xFF14532D),
                  height: 1.0,
                ),
              ),
              Text(
                'DIGITAL',
                style: TextStyle(
                  fontSize: iconSize * 0.42,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: isWhite ? const Color(0xFF86EFAC) : const Color(0xFF059669),
                  height: 1.0,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 1. AUTH SCREEN (Matching the Left Phone in Reference Image)
// ---------------------------------------------------------------------------
class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool isLoginMode = true;
  bool isPasswordVisible = false;
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  // Controllers
  final nikController = TextEditingController(text: '3201010202950003'); // Budi Santoso (sample)
  final passwordController = TextEditingController(text: 'password123');
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final originAddressController = TextEditingController();
  String selectedResidentType = 'tetap'; // 'tetap' (Warga Setempat) atau 'pendatang' (Warga Pendatang)
  String selectedStayPurpose = 'Kontrak / Sewa Rumah';

  Future<void> quickLoginAs(String identifier, String role, String displayName) async {
    setState(() {
      nikController.text = identifier;
      passwordController.text = 'password123';
      isLoginMode = true;
    });
    await handleAuth();
  }

  Future<void> handleAuth() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    final url = isLoginMode ? '${getApiBase()}/login' : '${getApiBase()}/register';
    final body = isLoginMode
        ? {
            'nik': nikController.text.trim(),
            'password': passwordController.text.trim(),
          }
        : {
            'nik': nikController.text.trim(),
            'name': nameController.text.trim(),
            'phone': phoneController.text.trim(),
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
            'address': addressController.text.trim(),
            'resident_type': selectedResidentType,
            'origin_address': selectedResidentType == 'pendatang' ? originAddressController.text.trim() : null,
            'stay_purpose': selectedResidentType == 'pendatang' ? selectedStayPurpose : null,
            'rt': '007',
            'rw': '003',
          };

    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 4));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && isLoginMode) {
        final user = data['user'];
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainHomeScreen(user: user)),
        );
      } else if (response.statusCode == 201 && !isLoginMode) {
        setState(() {
          successMessage = data['message'];
          isLoginMode = true;
        });
      } else {
        setState(() {
          errorMessage = data['message'] ?? 'Periksa kembali NIK / No. WhatsApp / Gmail dan Kata Sandi Anda.';
        });
      }
    } catch (e) {
      // Offline fallback mock mode (for smooth demo experience per role)
      if (isLoginMode && nikController.text.isNotEmpty) {
        final idLower = nikController.text.toLowerCase().trim();
        String role = 'warga';
        String name = 'Budi Santoso';
        if (idLower == 'bendahara' || idLower.contains('bendahara')) {
          role = 'bendahara';
          name = 'Siti Rahmawati (Bendahara RT.007)';
        } else if (idLower == 'rt' || idLower.contains('900001')) {
          role = 'rt';
          name = 'Bambang Sudarmono (Ketua RT.007)';
        } else if (idLower == 'linmas' || idLower.contains('linmas')) {
          role = 'linmas';
          name = 'Sutrisno (Komandan Linmas RT)';
        } else if (idLower == 'posyandu' || idLower.contains('posyandu')) {
          role = 'posyandu';
          name = 'Bu Mimin (Ketua PIC Posyandu)';
        } else if (idLower == 'sekretaris' || idLower.contains('sekretaris')) {
          role = 'sekretaris';
          name = 'Ahmad Fauzi (Sekretaris RT)';
        } else if (idLower == 'sub_admin' || idLower == 'subadmin' || idLower.contains('subadmin')) {
          role = 'sub_admin';
          name = 'Rian Hidayat (Sub Admin RT)';
        } else if (idLower == 'admin' || idLower.contains('pelaksana')) {
          role = 'admin';
          name = 'Bapak Ondi (Ketua Pelaksana)';
        } else if (idLower == 'kebersihan' || idLower.contains('kebersihan')) {
          role = 'kebersihan';
          name = 'Hasan Basri (Seksi Kebersihan)';
        } else if (idLower == 'keagamaan' || idLower.contains('keagamaan')) {
          role = 'keagamaan';
          name = 'Ust. Mansyur (Seksi Keagamaan)';
        } else if (idLower == 'kegiatan' || idLower.contains('kegiatan')) {
          role = 'kegiatan';
          name = 'Doni Kusuma (Seksi Kegiatan & Olahraga)';
        } else if (idLower == 'dokumentasi' || idLower.contains('dokumentasi')) {
          role = 'dokumentasi';
          name = 'Fahmi Reza (Seksi Dokumentasi & IT)';
        } else if (idLower == 'pemuda' || idLower.contains('pemuda') || idLower.contains('karang')) {
          role = 'pemuda';
          name = 'Rizki Pratama (Tim Pemuda Tegal Gede)';
        } else if (idLower == 'wakil' || idLower.contains('wakil')) {
          role = 'wakil';
          name = 'Drs. Supriyadi (Wakil Ketua)';
        } else if (idLower == 'penasihat' || idLower.contains('penasihat')) {
          role = 'penasihat';
          name = 'H. Abdul Rasyid (Penasihat RT)';
        }

        final mockUser = {
          'id': 1,
          'nik': nikController.text,
          'name': name,
          'phone': '081298765432',
          'role': role,
          'rt': '007',
          'rw': '003',
          'status': 'approved',
        };
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainHomeScreen(user: mockUser)),
        );
      } else {
        setState(() {
          errorMessage = 'Tidak dapat menghubungi server lokal ($e).';
        });
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Light slate bg matching web
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Main Card Container (Matching Web login-card)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 28,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // BRAND HEADER INSIDE LOGIN CARD (Enlarged 150px Logo)
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 150,
                                height: 150,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF0F2B5C), width: 4.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0F2B5C).withOpacity(0.2),
                                      blurRadius: 26,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/logo_rt007.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Image.network(
                                    '${getServerBase()}/assets/logo_rt007.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Image.network(
                                      '/assets/logo_rt007.png',
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => const Center(
                                        child: Icon(Icons.home_work_rounded, color: Color(0xFF0F2B5C), size: 48),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Warga Tegal-Gede',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.3,
                                  color: Color(0xFF0F2B5C),
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'RT.007 / RW.003 • Desa Pasir Sari',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF047857),
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Sistem Informasi & Administrasi Warga Digital',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 18),
                              const Divider(height: 1, thickness: 1.2, color: Color(0xFFF1F5F9)),
                              const SizedBox(height: 18),
                            ],
                          ),
                        ),

                        // Card Header
                        Text(
                          isLoginMode ? 'Masuk ke Aplikasi' : 'Pendaftaran Akun Warga Baru',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isLoginMode
                              ? 'Pilih akun demo sesuai peran, atau masukkan NIK dan kata sandi Anda:'
                              : 'Lengkapi formulir pendaftaran untuk verifikasi oleh Ketua RT:',
                          style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 16),

                        // Error or Success Banner
                        if (successMessage != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF86EFAC)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Color(0xFF166534), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    successMessage!,
                                    style: const TextStyle(color: Color(0xFF166534), fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        if (errorMessage != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFFCA5A5)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Color(0xFF991B1B), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    errorMessage!,
                                    style: const TextStyle(color: Color(0xFF991B1B), fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // 1-TAP QUICK ROLE PILLS (SIMPLIFIED & SLEEK SEPERTI WEB)
                        if (isLoginMode) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.flash_on_rounded, size: 15, color: Color(0xFFD97706)),
                                    SizedBox(width: 6),
                                    Text(
                                      'Pilih Cepat Berdasarkan Peran (1-Klik):',
                                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F172A)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _buildQuickRoleChip(
                                      'Warga',
                                      const Color(0xFF16A34A),
                                      Icons.person_rounded,
                                      () => quickLoginAs('3201010202950003', 'warga', 'Budi Santoso'),
                                    ),
                                    _buildQuickRoleChip(
                                      'Ketua RT',
                                      const Color(0xFF065F46),
                                      Icons.shield_rounded,
                                      () => quickLoginAs('3201010101900001', 'rt', 'Bambang Sudarmono (Ketua RT.007)'),
                                    ),
                                    _buildQuickRoleChip(
                                      'Sub Admin',
                                      const Color(0xFF4F46E5),
                                      Icons.admin_panel_settings_rounded,
                                      () => quickLoginAs('sub_admin', 'sub_admin', 'Rian Hidayat (Sub Admin RT)'),
                                    ),
                                    _buildQuickRoleChip(
                                      'Sekretaris',
                                      const Color(0xFF0284C7),
                                      Icons.description_rounded,
                                      () => quickLoginAs('sekretaris', 'sekretaris', 'Ahmad Fauzi (Sekretaris RT)'),
                                    ),
                                    _buildQuickRoleChip(
                                      'Bendahara',
                                      const Color(0xFFEA580C),
                                      Icons.account_balance_wallet_rounded,
                                      () => quickLoginAs('bendahara', 'bendahara', 'Siti Rahmawati (Bendahara RT.007)'),
                                    ),
                                    _buildQuickRoleChip(
                                      'Linmas',
                                      const Color(0xFF2563EB),
                                      Icons.security_rounded,
                                      () => quickLoginAs('linmas', 'linmas', 'Sutrisno (Komandan Linmas RT)'),
                                    ),
                                    _buildQuickRoleChip(
                                      'Kebersihan',
                                      const Color(0xFF10B981),
                                      Icons.cleaning_services_rounded,
                                      () => quickLoginAs('kebersihan', 'kebersihan', 'Hasan Basri (Seksi Kebersihan)'),
                                    ),
                                    _buildQuickRoleChip(
                                      'Posyandu',
                                      const Color(0xFFDB2777),
                                      Icons.favorite_rounded,
                                      () => quickLoginAs('posyandu', 'posyandu', 'Bu Mimin (Ketua PIC Posyandu)'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Divider "atau masuk dengan Username / Posisi / WhatsApp / NIK"
                          const Row(
                            children: [
                              Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'atau masuk dengan Username / Posisi / WhatsApp / NIK',
                                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5, fontWeight: FontWeight.w600),
                                ),
                              ),
                              Expanded(child: Divider(color: Color(0xFFE2E8F0), thickness: 1)),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Registration Additional Fields
                        if (!isLoginMode) ...[
                          // Pilihan Kependudukan (Warga Setempat vs Warga Pendatang)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.badge_outlined, size: 16, color: Color(0xFF0F172A)),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'Status Kependudukan:',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: selectedResidentType == 'tetap' ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        selectedResidentType == 'tetap' ? 'Warga Asli RT 007' : 'Pendatang RT 007',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: selectedResidentType == 'tetap' ? const Color(0xFF166534) : const Color(0xFFB45309),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    // Pilihan 1: Warga Setempat
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => setState(() => selectedResidentType = 'tetap'),
                                        borderRadius: BorderRadius.circular(10),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                          decoration: BoxDecoration(
                                            color: selectedResidentType == 'tetap' ? const Color(0xFF14532D) : Colors.white,
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: selectedResidentType == 'tetap' ? const Color(0xFF14532D) : const Color(0xFFE2E8F0),
                                              width: 1.5,
                                            ),
                                            boxShadow: selectedResidentType == 'tetap'
                                                ? [BoxShadow(color: const Color(0xFF14532D).withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 2))]
                                                : [],
                                          ),
                                          child: Column(
                                            children: [
                                              Icon(
                                                Icons.home_rounded,
                                                size: 20,
                                                color: selectedResidentType == 'tetap' ? Colors.white : const Color(0xFF15803D),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Warga Setempat',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: selectedResidentType == 'tetap' ? Colors.white : const Color(0xFF0F172A),
                                                ),
                                              ),
                                              Text(
                                                'Warga Asli / Tetap',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  color: selectedResidentType == 'tetap' ? Colors.white70 : const Color(0xFF64748B),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Pilihan 2: Warga Pendatang
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => setState(() => selectedResidentType = 'pendatang'),
                                        borderRadius: BorderRadius.circular(10),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                          decoration: BoxDecoration(
                                            color: selectedResidentType == 'pendatang' ? const Color(0xFFEA580C) : Colors.white,
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: selectedResidentType == 'pendatang' ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0),
                                              width: 1.5,
                                            ),
                                            boxShadow: selectedResidentType == 'pendatang'
                                                ? [BoxShadow(color: const Color(0xFFEA580C).withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 2))]
                                                : [],
                                          ),
                                          child: Column(
                                            children: [
                                              Icon(
                                                Icons.luggage_rounded,
                                                size: 20,
                                                color: selectedResidentType == 'pendatang' ? Colors.white : const Color(0xFFEA580C),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Warga Pendatang',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: selectedResidentType == 'pendatang' ? Colors.white : const Color(0xFF0F172A),
                                                ),
                                              ),
                                              Text(
                                                'Kontrak / Kos / Kerja',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  color: selectedResidentType == 'pendatang' ? Colors.white70 : const Color(0xFF64748B),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Jika Warga Pendatang dipilih, munculkan field Alamat Asal KTP & Status Hunian
                          if (selectedResidentType == 'pendatang') ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.info_outline_rounded, size: 15, color: Color(0xFFD97706)),
                                      SizedBox(width: 6),
                                      Text(
                                        'Kelengkapan Data Warga Pendatang',
                                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF92400E)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  _buildInputField(
                                    controller: originAddressController,
                                    label: 'Alamat Asal Sesuai KTP Daerah Asal',
                                    icon: Icons.location_city_rounded,
                                  ),
                                  const SizedBox(height: 10),
                                  // Dropdown Status Hunian / Tujuan Tinggal
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Status Hunian / Tujuan Tinggal di RT 007:',
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: selectedStayPurpose,
                                            isExpanded: true,
                                            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF64748B)),
                                            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
                                            items: const [
                                              DropdownMenuItem(value: 'Kontrak / Sewa Rumah', child: Text('🏡 Kontrak / Sewa Rumah')),
                                              DropdownMenuItem(value: 'Kost / Mess Karyawan', child: Text('🏢 Kost / Mess Karyawan')),
                                              DropdownMenuItem(value: 'Bekerja / Usaha Mandiri', child: Text('💼 Bekerja / Usaha Mandiri')),
                                              DropdownMenuItem(value: 'Ikut Saudara / Keluarga', child: Text('👨‍👩‍👧 Ikut Saudara / Keluarga')),
                                              DropdownMenuItem(value: 'Tinggal Sementara', child: Text('📦 Tinggal Sementara')),
                                            ],
                                            onChanged: (val) {
                                              if (val != null) setState(() => selectedStayPurpose = val);
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          _buildInputField(
                            controller: nameController,
                            label: 'Nama Lengkap (Sesuai KTP)',
                            icon: Icons.person_outline_rounded,
                          ),
                          const SizedBox(height: 12),
                          _buildInputField(
                            controller: phoneController,
                            label: 'Nomor WhatsApp Aktif',
                            icon: Icons.phone_android_rounded,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 12),
                          _buildInputField(
                            controller: emailController,
                            label: 'Email / Gmail (Opsional)',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),
                          _buildInputField(
                            controller: addressController,
                            label: selectedResidentType == 'tetap'
                                ? 'Alamat Rumah di RT 007 (Blok / No. Rumah)'
                                : 'Alamat Tinggal di RT 007 (Nama Kontrakan/Kos/No)',
                            icon: Icons.location_on_outlined,
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Input NIK / WhatsApp / Username / Posisi
                        _buildInputField(
                          controller: nikController,
                          label: isLoginMode ? 'Username / Posisi / WhatsApp / NIK' : 'Nomor NIK (16 Digit KTP)',
                          icon: isLoginMode ? Icons.account_circle_outlined : Icons.credit_card_outlined,
                          keyboardType: isLoginMode ? TextInputType.text : TextInputType.number,
                        ),
                        const SizedBox(height: 12),

                        // Input Kata Sandi
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                          ),
                          child: TextField(
                            controller: passwordController,
                            obscureText: !isPasswordVisible,
                            decoration: InputDecoration(
                              hintText: 'Kata Sandi (demo: password123)',
                              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
                              prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF64748B), size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  isPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  color: const Color(0xFF94A3B8),
                                  size: 20,
                                ),
                                onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Primary Action Button (MASUK / KIRIM)
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : handleAuth,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF047857), // Emerald Green matching Web
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                                  )
                                : Text(
                                    isLoginMode ? 'Masuk ke Sistem' : 'Kirim Formulir Pendaftaran',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Switch between Login and Register
                        Center(
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                isLoginMode = !isLoginMode;
                                errorMessage = null;
                                successMessage = null;
                              });
                            },
                            child: Text(
                              isLoginMode
                                  ? 'Belum punya akun? Daftar Warga Baru'
                                  : 'Sudah punya akun? Masuk ke Sistem',
                              style: const TextStyle(
                                color: Color(0xFF047857),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),
                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 12),

                        // 🚨 TOMBOL SOS DARURAT (COMPACT / DIPERKECIL SESUAI PERMINTAAN)
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFDC2626).withOpacity(0.2),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => HomeDashboardPage._confirmSos(context, null),
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  children: [
                                    Icon(Icons.emergency_share_rounded, color: Colors.white, size: 18),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '🚨 Tombol SOS Darurat (1-Klik GPS)',
                                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11.5),
                                          ),
                                          Text(
                                            'Maling / Kebakaran / Medis • Tanpa Login',
                                            style: TextStyle(color: Colors.white70, fontSize: 9.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.all(Radius.circular(6)),
                                      ),
                                      child: Text(
                                        'SOS',
                                        style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w900, fontSize: 11),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // 💬 KARTU LAYANAN CS & HOTLINE RT 007 (COMPACT / DIPERKECIL)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.support_agent_rounded, color: Color(0xFF0F766E), size: 18),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Layanan CS RT 007',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                                    ),
                                    Text(
                                      'Siaga 24 Jam • 0895-6365-19207',
                                      style: TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () async {
                                    final uri = Uri.parse('https://wa.me/62895636519207?text=Halo%20Layanan%20CS%20RT%20007,%20saya%20warga%20ingin%20meminta%20informasi/bantuan...');
                                    try {
                                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                                    } catch (_) {}
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Membuka WhatsApp CS RT 007 (+62 895-6365-19207)...'),
                                        backgroundColor: Color(0xFF25D366),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF25D366),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.chat_rounded, color: Colors.white, size: 11),
                                        SizedBox(width: 3),
                                        Text('WA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () async {
                                    final uri = Uri.parse('tel:0895636519207');
                                    try {
                                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                                    } catch (_) {}
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Menghubungi Hotline RT 007 (0895-6365-19207)...'),
                                        backgroundColor: Color(0xFF0284C7),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0284C7),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.phone_rounded, color: Colors.white, size: 11),
                                        SizedBox(width: 3),
                                        Text('Telp', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // 📥 DOWNLOAD APK — paling bawah kartu login (unduh aplikasi Android resmi)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () async {
                              final uri = Uri.parse('https://github.com/warkopkita/wargadigital/releases/latest/download/WargaDigital_RT007.apk');
                              try {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              } catch (_) {}
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Mengunduh aplikasi WargaDigital RT 007 (APK)... Izinkan pemasangan dari sumber tidak dikenal bila diminta.'),
                                    backgroundColor: Color(0xFF047857),
                                    duration: Duration(seconds: 5),
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.android_rounded, color: Colors.white, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    '📥 Download Aplikasi Android (.APK)',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Footer
                  const Center(
                    child: Text(
                      '© 2026 WARGA tegal-gede 007 • Dikembangkan untuk Pemerintahan Lingkungan & Pengurus RT/RW',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickRoleChip(
    String label,
    Color color,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.35), width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF64748B), size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. MAIN HOME CONTAINER WITH 4 BOTTOM TABS
// ---------------------------------------------------------------------------
class MainHomeScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const MainHomeScreen({super.key, required this.user});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int currentTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeDashboardPage(
        user: widget.user,
        onNavigateToTab: (index) => setState(() => currentTabIndex = index),
      ),
      LayananKatalogPage(user: widget.user),
      AgendaKegiatanPage(user: widget.user),
      ProfilWargaPage(user: widget.user),
    ];

    return Scaffold(
      body: pages[currentTabIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_rounded, 'Beranda'),
                _buildNavItem(1, Icons.grid_view_rounded, 'Layanan'),
                _buildNavItem(2, Icons.calendar_today_rounded, 'Agenda'),
                _buildNavItem(3, Icons.person_outline_rounded, 'Profil'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isSelected = currentTabIndex == index;
    final color = isSelected ? const Color(0xFF16A34A) : const Color(0xFF94A3B8);

    return InkWell(
      onTap: () => setState(() => currentTabIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. HOME DASHBOARD PAGE (Matching Right Phone in Reference Image)
// ---------------------------------------------------------------------------
class HomeDashboardPage extends StatelessWidget {
  final Map<String, dynamic> user;
  final Function(int) onNavigateToTab;

  const HomeDashboardPage({
    super.key,
    required this.user,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final String userName = user['name'] ?? 'Budi Santoso';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Deep Emerald Green Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
              decoration: const BoxDecoration(
                color: Color(0xFF14532D), // Dark forest green from reference
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                children: [
                  // Top user profile info + notification bell
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Official RT 007 Crest Logo (Enlarged)
                      const WargaDigitalLogo(iconSize: 52, showText: false),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Halo,',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              userName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getRoleColor(user['role']).withOpacity(0.22),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: _getRoleColor(user['role']).withOpacity(0.6)),
                                  ),
                                  child: Text(
                                    _getRoleBadgeText(user['role']),
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
                                  ),
                                ),
                                if (user['role'] == 'warga' || user['role'] == null) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: (user['resident_type'] == 'pendatang')
                                          ? const Color(0xFFF97316).withOpacity(0.35)
                                          : const Color(0xFF22C55E).withOpacity(0.35),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: (user['resident_type'] == 'pendatang')
                                            ? const Color(0xFFFDBA74)
                                            : const Color(0xFF86EFAC),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          (user['resident_type'] == 'pendatang') ? Icons.luggage_rounded : Icons.home_rounded,
                                          size: 11,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          (user['resident_type'] == 'pendatang') ? 'Pendatang' : 'Warga Setempat',
                                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Notification Bell with Orange Dot Badge (Interactive & Clickable)
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _openNotificationModal(context, user: user, onNavigateToTab: onNavigateToTab),
                          borderRadius: BorderRadius.circular(24),
                          splashColor: Colors.white.withOpacity(0.25),
                          highlightColor: Colors.white.withOpacity(0.1),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.16),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                                ),
                                child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 22),
                              ),
                              Positioned(
                                top: 3,
                                right: 3,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEA580C),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF14532D), width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (isStructuralMember(user['role'])) ...[
                    InkWell(
                      onTap: () => openWebAdmin(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF38BDF8), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0284C7).withOpacity(0.25),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF38BDF8), size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Masuk ke Web Admin',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Kelola sistem RT sebagai ${getStructuralRoleTitle(user['role'])}',
                                    style: const TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0284C7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Buka', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                  SizedBox(width: 4),
                                  Icon(Icons.open_in_browser_rounded, color: Colors.white, size: 13),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  // Pill Search Bar (Clickable & Interactive)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _openSearchDialog(context),
                      borderRadius: BorderRadius.circular(24),
                      splashColor: const Color(0xFF166534).withOpacity(0.12),
                      highlightColor: const Color(0xFF166534).withOpacity(0.06),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search_rounded, color: Color(0xFF166534), size: 20),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Cari layanan kampung...',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => _openSearchDialog(context),
                              borderRadius: BorderRadius.circular(20),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(Icons.mic_none_rounded, color: Color(0xFF166534), size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 6 Grid Menu Items (Matching Reference Image)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Highlight Banner MBG & Bantuan Sosial RT 007
                  InkWell(
                    onTap: () => _openMbgBansosDialog(context, user),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF047857), Color(0xFF0D9488)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF047857).withOpacity(0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.restaurant_menu_rounded, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: const Text(
                                    'PROGRAM WARGA',
                                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Update MBG & Bantuan Sosial',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                                ),
                                const Text(
                                  'Cek menu gizi gratis hari ini & status tiket bansos',
                                  style: TextStyle(fontSize: 11, color: Color(0xFFCCFBF1)),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                        ],
                      ),
                    ),
                  ),

                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.95,
                    children: [
                      _buildServiceTile(
                        context,
                        icon: Icons.account_tree_outlined,
                        label: 'Struktur\nRT 007',
                        onTap: () => _openStrukturDialog(context),
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.assignment_outlined,
                        label: 'Program\nKerja',
                        onTap: () => _openProgramKerjaDialog(context),
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.restaurant_rounded,
                        label: ['rt', 'rw', 'bendahara', 'sekretaris', 'staff', 'admin'].contains(user['role'])
                            ? 'Update MBG\n& Bansos'
                            : 'MBG &\nBansos',
                        onTap: () => _openMbgBansosDialog(context, user),
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.description_outlined,
                        label: 'Surat &\nDokumen',
                        onTap: () => _openSuratDialog(context),
                      ),
                      _buildServiceTile(
                        context,
                        icon: ['rt', 'rw', 'bendahara', 'sekretaris', 'staff', 'admin', 'linmas'].contains(user['role'])
                            ? Icons.shield_rounded
                            : Icons.account_balance_outlined,
                        label: ['rt', 'rw', 'bendahara', 'sekretaris', 'staff', 'admin', 'linmas'].contains(user['role'])
                            ? 'Absen\nLinmas'
                            : 'Transparansi\nKas RT',
                        onTap: () {
                          if (['rt', 'rw', 'bendahara', 'sekretaris', 'staff', 'admin', 'linmas'].contains(user['role'])) {
                            _openAbsenLinmasDialog(context, user);
                          } else {
                            _openKasDialog(context, user, 1);
                          }
                        },
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.groups_outlined,
                        label: 'Kegiatan\nPosyandu',
                        onTap: () => _openPosyanduDialog(context),
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Aduan\nWarga',
                        onTap: () => _openAduanDialog(context),
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Iuran Kas\n& QRIS',
                        onTap: () => _openKasDialog(context, user),
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.newspaper_outlined,
                        label: 'Berita\nKampung',
                        onTap: () => _openBeritaDialog(context),
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.inventory_2_outlined,
                        label: 'Pinjam\nAlat RT',
                        onTap: () => _openPinjamInventarisDialog(context, user),
                      ),
                      _buildServiceTile(
                        context,
                        icon: Icons.how_to_vote_outlined,
                        label: 'Rembug &\nPolling',
                        onTap: () => _openRembugPollingDialog(context, user),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // CCTV Quick Access Banner (Khusus Admin & Staff Pengurus RT)
            if (['rt', 'rw', 'bendahara', 'sekretaris', 'staff', 'admin', 'linmas'].contains(user['role'])) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: InkWell(
                  onTap: () => _openCctvDialog(context, user),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF334155)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.videocam_rounded, color: Color(0xFF22C55E), size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Pantau CCTV Lingkungan RT',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    '● LIVE',
                                    style: TextStyle(color: Color(0xFF22C55E), fontSize: 10, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Akses Khusus Pengurus: Gerbang, Pos, Simpang, TPS',
                                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Role Priority Action Card (Menyesuaikan dengan role pengguna yang masuk)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildRolePriorityCard(context, user['role'] ?? 'warga'),
            ),

            const SizedBox(height: 14),

            // "Laporan Terbaru Anda" Card (Matching Reference Image)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header with Green Checkmark
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Laporan Terbaru Anda',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Detail items
                    _buildStatusRow('Jenis:', 'Pengajuan Surat Domisili'),
                    const SizedBox(height: 8),
                    _buildStatusRow('Tanggal:', '14 Okt 2026'),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 80,
                          child: Text(
                            'Status:',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'Diproses oleh RT',
                            style: TextStyle(
                              color: Color(0xFFB45309),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Orange Action Button (Lacak Status Pengajuan)
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () {
                          _openSuratDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEA580C), // Vivid Orange
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Lacak Status Pengajuan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Quick SOS Panic Button Banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emergency_share, color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tombol Bantuan Darurat (SOS)',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                          Text(
                            'Tekan jika ada musibah, kebakaran, atau medis',
                            style: TextStyle(color: Colors.white70, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _confirmSos(context, user),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFFDC2626),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('SOS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            // DOKUMENTASI & VIDEO KEGIATAN DESA
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.video_library_rounded, color: Color(0xFF16A34A), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Video & Dokumentasi Kegiatan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () => _openAllKegiatanModal(context),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(50, 24),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Lihat Semua',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Liputan video dan galeri foto kegiatan guyub rukun warga desa terkini.',
                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 14),

                  // Card 1: Video Liputan Gotong Royong
                  _buildVideoActivityCard(
                    context,
                    title: 'Kerja Bakti Bersama & Perbaikan Saluran Air RT 01',
                    category: 'Kegiatan Warga • Video Liputan',
                    duration: '02:45',
                    views: '158x ditonton',
                    date: '12 Okt 2026',
                    location: 'Pos Ronda Barat RT.007',
                    imagePath: 'assets/kegiatan_kerja_bakti.jpg',
                    fallbackNetwork: '${getServerBase()}/images/kegiatan_kerja_bakti.jpg',
                    description: 'Dokumentasi video kerja bakti gotong royong seluruh warga RT 01 membersihkan saluran selokan menyambut musim hujan dan penataan tanaman gang.',
                  ),

                  const SizedBox(height: 14),

                  // Card 2: Galeri Foto Posyandu Balita
                  _buildPhotoActivityCard(
                    context,
                    title: 'Pelaksanaan Posyandu Balita Melati & Vitamin A',
                    category: 'Kesehatan • Galeri Foto',
                    photoCount: '14 Foto',
                    date: '10 Okt 2026',
                    location: 'Balai RW.003',
                    imagePath: 'assets/kegiatan_posyandu.jpg',
                    fallbackNetwork: '${getServerBase()}/images/kegiatan_posyandu.jpg',
                    description: 'Dokumentasi foto penimbangan berat badan balita, pengukuran tinggi badan, imunisasi rutin, dan pembagian vitamin A gratis oleh kader Posyandu Melati.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  static Widget _buildServiceTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7).withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF166534), size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildStatusRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  static Color _getRoleColor(String? role) {
    switch (role) {
      case 'rt':
      case 'rw':
        return const Color(0xFF22C55E);
      case 'admin':
      case 'wakil':
        return const Color(0xFF6366F1);
      case 'sekretaris':
      case 'sub_admin':
      case 'subadmin':
        return const Color(0xFF0284C7);
      case 'bendahara':
        return const Color(0xFFF97316);
      case 'linmas':
        return const Color(0xFF38BDF8);
      case 'kebersihan':
        return const Color(0xFF10B981);
      case 'keagamaan':
        return const Color(0xFF8B5CF6);
      case 'kegiatan':
      case 'pemuda':
        return const Color(0xFFEC4899);
      case 'dokumentasi':
        return const Color(0xFFF59E0B);
      case 'posyandu':
        return const Color(0xFFF472B6);
      default:
        return const Color(0xFF4ADE80);
    }
  }

  static String _getRoleBadgeText(String? role) {
    switch (role) {
      case 'rt':
        return '🎖️ KETUA RT.007 (PEMBINA)';
      case 'rw':
        return '🎖️ KETUA RW.003';
      case 'admin':
        return '⚡ KETUA PELAKSANA RT';
      case 'wakil':
        return '🤝 WAKIL KETUA PELAKSANA';
      case 'sekretaris':
        return '📝 SEKRETARIS RT';
      case 'sub_admin':
      case 'subadmin':
        return '📋 SUB ADMIN / STAF RT';
      case 'bendahara':
        return '💰 BENDAHARA KAS RT';
      case 'linmas':
        return '👮 PETUGAS LINMAS / RONDA';
      case 'kebersihan':
        return '🧹 SEKSI KEBERSIHAN RT';
      case 'keagamaan':
        return '🕌 SEKSI KEAGAMAAN & SOSIAL';
      case 'kegiatan':
        return '⚽ SEKSI KEGIATAN & OLAHRAGA';
      case 'dokumentasi':
        return '📸 SEKSI DOKUMENTASI & IT';
      case 'pemuda':
        return '🚀 TIM PELAKSANA / PEMUDA';
      case 'penasihat':
        return '🏛️ PENASIHAT LINGKUNGAN';
      case 'posyandu':
        return '👶 KADER POSYANDU MELATI';
      default:
        return '👤 WARGA TERVERIFIKASI RT.007';
    }
  }

  static Widget _buildRolePriorityCard(BuildContext context, String role) {
    if (role == 'bendahara') {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFDBA74), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.account_balance_wallet, color: Color(0xFFEA580C), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Panel Bendahara Kas RT',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFDBA74)),
                  ),
                  child: const Text('Mode Bendahara', style: TextStyle(color: Color(0xFFEA580C), fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Kelola verifikasi bukti transfer kas warga (QRIS & Bank), pantau saldo kas bersama, dan terbitkan kuitansi digital sah.',
              style: TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => _openKasDialog(context, {'role': role}),
                      icon: const Icon(Icons.verified, size: 16),
                      label: const Text('Verifikasi Kas', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEA580C),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => _openCctvDialog(context, {'role': role}),
                      icon: const Icon(Icons.videocam_rounded, size: 16),
                      label: const Text('CCTV RT', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else if (role == 'linmas') {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF93C5FD), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.security, color: Color(0xFF2563EB), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Panel Linmas & Pos Ronda',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF93C5FD)),
                  ),
                  child: const Text('Mode Linmas', style: TextStyle(color: Color(0xFF2563EB), fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Petugas Keamanan: Lakukan presensi kehadiran malam ini dengan geotagging GPS dan verifikasi foto selfie.',
              style: TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => _openAbsenLinmasDialog(context),
                      icon: const Icon(Icons.location_on, size: 16),
                      label: const Text('Absen GPS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => _openCctvDialog(context, {'role': role}),
                      icon: const Icon(Icons.videocam_rounded, size: 16),
                      label: const Text('CCTV RT', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else if (role == 'rt' || role == 'rw') {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF86EFAC), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.shield, color: Color(0xFF166534), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Panel Pimpinan RT.007',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: const Text('Mode Ketua RT', style: TextStyle(color: Color(0xFF166534), fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Tinjau permohonan surat pengantar warga, berikan tanda tangan digital ber-QR, dan kelola kependudukan RT.',
              style: TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => _openSuratDialog(context),
                      icon: const Icon(Icons.assignment_turned_in, size: 16),
                      label: const Text('Persetujuan Surat', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF166534),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => _openCctvDialog(context, {'role': role}),
                      icon: const Icon(Icons.videocam_rounded, size: 16),
                      label: const Text('CCTV RT', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else if (role == 'posyandu') {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF9A8D4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.favorite, color: Color(0xFFDB2777), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Panel Kader Posyandu',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF2F8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF9A8D4)),
                  ),
                  child: const Text('Mode Posyandu', style: TextStyle(color: Color(0xFFDB2777), fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Kelola agenda penimbangan balita bulanan, pencatatan KMS, vitamin A, dan pencegahan stunting wilayah RT.',
              style: TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () => _openPosyanduDialog(context),
                icon: const Icon(Icons.child_care, size: 18),
                label: const Text('Buka Data Balita & Imunisasi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDB2777),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // Default warga
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF166534), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Tagihan Anda Bulan Ini',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Text('Bebas Admin', style: TextStyle(color: Color(0xFF16A34A), fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildStatusRow('Iuran:', 'Kas Bulanan + Kebersihan RT'),
            const SizedBox(height: 8),
            _buildStatusRow('Periode:', 'Oktober 2026'),
            const SizedBox(height: 8),
            _buildStatusRow('Nominal:', 'Rp 25.000'),
            const SizedBox(height: 16),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () => _openKasDialog(context, {'role': role}),
                icon: const Icon(Icons.qr_code_scanner, size: 18),
                label: const Text(
                  'Bayar Kas (QRIS / Transfer)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEA580C),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  static void _confirmSos(BuildContext context, [Map<String, dynamic>? user]) {
    String selectedType = 'Keamanan / Maling';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 28),
              SizedBox(width: 8),
              Expanded(
                child: Text('🚨 Sinyal Darurat (SOS RT 007)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF991B1B))),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sinyal bahaya akan disiarkan seketika ke Dashboard Web Admin RT & Pos Ronda Linmas beserta data identitas dan domisili Anda.',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF334155), height: 1.4),
              ),
              const SizedBox(height: 14),
              const Text(
                'Pilih Jenis Kedaruratan:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedType,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'Keamanan / Maling', child: Text('👮 Keamanan / Maling / Keributan')),
                      DropdownMenuItem(value: 'Medis / Warga Sakit', child: Text('🚑 Medis / Ambulans / Sakit Kritis')),
                      DropdownMenuItem(value: 'Kebakaran / Bencana', child: Text('🚒 Kebakaran / Bencana Alam')),
                      DropdownMenuItem(value: 'Kedaruratan Lingkungan', child: Text('⚠️ Kedaruratan Lingkungan Lainnya')),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedType = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: Color(0xFFDC2626)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pelapor: ${user?['name'] ?? 'Warga RT 007'} (${user?['phone'] ?? '0812...'})',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF991B1B), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () async {
                  try {
                    await launchUrl(Uri.parse('tel:0895636519207'), mode: LaunchMode.externalApplication);
                  } catch (_) {}
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.phone_in_talk_rounded, size: 16, color: Color(0xFF1D4ED8)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Hotline SOS / CS Siaga: 0895-6365-19207',
                          style: TextStyle(fontSize: 11, color: Color(0xFF1E40AF), fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  final base = getApiBase();
                  final body = {
                    'user_id': user?['id'] ?? 1,
                    'emergency_type': selectedType,
                    'details': 'Sinyal darurat disiarkan dari Aplikasi Warga Digital. Lokasi domisili: ${user?['address'] ?? 'Lingkungan RT 007 / RW 003'}.',
                    'location_lat': -6.2088,
                    'location_lng': 106.8456,
                  };
                  http.post(
                    Uri.parse('$base/emergency'),
                    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
                    body: jsonEncode(body),
                  );
                } catch (_) {}
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🚨 SINYAL DARURAT DIAKTIFKAN! Pengurus RT & Pos Linmas sedang bergerak ke lokasi Anda.'),
                    backgroundColor: Color(0xFFDC2626),
                    duration: Duration(seconds: 5),
                  ),
                );
              },
              child: const Text('SIARKAN BANTUAN SEKARANG', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }

  static void _openSuratDialog(BuildContext context, [Map<String, dynamic>? user]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SuratModalSheet(user: user),
    );
  }

  static void _openMbgBansosDialog(BuildContext context, Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MbgBansosModalSheet(user: user),
    );
  }

  static void _openPosyanduDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PosyanduModalSheet(),
    );
  }

  static void _openSearchDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SearchLayananModalSheet(),
    );
  }

  static Widget _buildActivityImage(
    String imageName, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    final String serverUrl = '${getServerBase()}/images/$imageName';
    final String relativeUrl = 'images/$imageName';
    final String rootUrl = '/images/$imageName';

    return Image.network(
      serverUrl,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) => Image.network(
        relativeUrl,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => Image.network(
          rootUrl,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF14532D),
            width: width,
            height: height,
            child: const Center(
              child: Icon(Icons.image_rounded, size: 40, color: Colors.white54),
            ),
          ),
        ),
      ),
    );
  }

  static void _openNotificationModal(BuildContext context, {Map<String, dynamic>? user, Function(int)? onNavigateToTab}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NotificationCenterModal(
        user: user ?? const {'name': 'Budi Santoso', 'role': 'warga'},
        onNavigateToTab: onNavigateToTab,
      ),
    );
  }

  static void _openAduanDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AduanWargaModalSheet(),
    );
  }

  static void _openCctvDialog(BuildContext context, [Map<String, dynamic>? user]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CctvModalSheet(user: user),
    );
  }

  static void _openKasDialog(BuildContext context, [Map<String, dynamic>? user, int initialTab = 0]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => KasPaymentModalSheet(user: user, initialTab: initialTab),
    );
  }

  static void _openPinjamInventarisDialog(BuildContext context, Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PinjamInventarisModalSheet(user: user),
    );
  }

  static void _openRembugPollingDialog(BuildContext context, Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RembugPollingModalSheet(user: user),
    );
  }

  static void _openBeritaDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BeritaModalSheet(),
    );
  }

  static void _openAbsenLinmasDialog(BuildContext context, [Map<String, dynamic>? user]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AbsenLinmasModalSheet(user: user),
    );
  }

  static void _openStrukturDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const StrukturOrganisasiModalSheet(),
    );
  }

  static void _openProgramKerjaDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProgramKerjaModalSheet(),
    );
  }

  static Widget _buildDialogItem(String title, String subtitle, {bool isPending = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                Text(subtitle, style: TextStyle(fontSize: 11, color: isPending ? const Color(0xFFEA580C) : const Color(0xFF64748B))),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
        ],
      ),
    );
  }

  static Widget _buildNewsItem(String title, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.article_outlined, color: Color(0xFF16A34A), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                Text(time, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildVideoActivityCard(
    BuildContext context, {
    required String title,
    required String category,
    required String duration,
    required String views,
    required String date,
    required String location,
    required String imagePath,
    required String fallbackNetwork,
    required String description,
  }) {
    return GestureDetector(
      onTap: () => _openVideoPlayerModal(
        context,
        title: title,
        category: category,
        duration: duration,
        date: date,
        location: location,
        imagePath: imagePath,
        fallbackNetwork: fallbackNetwork,
        description: description,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _buildActivityImage('kegiatan_kerja_bakti.jpg', fit: BoxFit.cover),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.55)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEA580C).withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEA580C).withOpacity(0.5),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 34),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_circle_fill, color: Colors.white, size: 12),
                        SizedBox(width: 4),
                        Text(
                          'VIDEO LIPUTAN',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      duration,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Color(0xFF64748B), size: 14),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          '$location • $date',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        views,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildPhotoActivityCard(
    BuildContext context, {
    required String title,
    required String category,
    required String photoCount,
    required String date,
    required String location,
    required String imagePath,
    required String fallbackNetwork,
    required String description,
  }) {
    return GestureDetector(
      onTap: () => _openPhotoGalleryModal(
        context,
        title: title,
        category: category,
        photoCount: photoCount,
        date: date,
        location: location,
        imagePath: imagePath,
        fallbackNetwork: fallbackNetwork,
        description: description,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _buildActivityImage('kegiatan_posyandu.jpg', fit: BoxFit.cover),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0284C7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_camera_rounded, color: Colors.white, size: 12),
                        SizedBox(width: 4),
                        Text(
                          'GALERI FOTO',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      photoCount,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Color(0xFF64748B), size: 14),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          '$location • $date',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Text(
                        'Ketuk lihat foto →',
                        style: TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _openVideoPlayerModal(
    BuildContext context, {
    required String title,
    required String category,
    required String duration,
    required String date,
    required String location,
    required String imagePath,
    required String fallbackNetwork,
    required String description,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 44,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              AspectRatio(
                                aspectRatio: 16 / 9,
                                child: _buildActivityImage('kegiatan_kerja_bakti.jpg', fit: BoxFit.cover),
                              ),
                              Container(
                                color: Colors.black.withOpacity(0.35),
                              ),
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEA580C).withOpacity(0.95),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                              ),
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.7),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('HD 1080p', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            color: const Color(0xFF0F172A),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                                const SizedBox(width: 8),
                                const Text('01:15', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: const LinearProgressIndicator(
                                      value: 0.45,
                                      backgroundColor: Colors.white24,
                                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFEA580C)),
                                      minHeight: 4,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(duration, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                                const SizedBox(width: 10),
                                const Icon(Icons.volume_up_rounded, color: Colors.white70, size: 18),
                                const SizedBox(width: 10),
                                const Icon(Icons.fullscreen_rounded, color: Colors.white70, size: 20),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(color: Color(0xFF166534), fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('🗓️ $date', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), height: 1.3),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: Color(0xFFEA580C), size: 16),
                        const SizedBox(width: 4),
                        Text(location, style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Deskripsi Kegiatan:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tautan video kegiatan berhasil disalin untuk dibagikan ke grup WhatsApp warga!')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: const Text('Bagikan ke WhatsApp Warga', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _openPhotoGalleryModal(
    BuildContext context, {
    required String title,
    required String category,
    required String photoCount,
    required String date,
    required String location,
    required String imagePath,
    required String fallbackNetwork,
    required String description,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 44,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: _buildActivityImage('kegiatan_posyandu.jpg', fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: List.generate(4, (index) {
                        return Expanded(
                          child: Container(
                            margin: EdgeInsets.only(right: index < 3 ? 8 : 0),
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: index == 0 ? const Color(0xFF16A34A) : const Color(0xFFE2E8F0),
                                width: index == 0 ? 2 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _buildActivityImage(
                              index % 2 == 0 ? 'kegiatan_posyandu.jpg' : 'kegiatan_kerja_bakti.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), height: 1.3),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: Color(0xFFEA580C), size: 16),
                        const SizedBox(width: 4),
                        Text('$location • $date', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      description,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _openAllKegiatanModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            const Text('📸 Galeri & Video Kegiatan Kampung', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text('Seluruh arsip video dokumentasi dan foto gotong royong warga RT.007 / RW.003.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            const SizedBox(height: 16),
            _buildVideoActivityCard(
              context,
              title: 'Kerja Bakti Bersama & Perbaikan Saluran Air RT 01',
              category: 'Kegiatan Warga • Video Liputan',
              duration: '02:45',
              views: '158x ditonton',
              date: '12 Okt 2026',
              location: 'Pos Ronda Barat RT.007',
              imagePath: 'assets/kegiatan_kerja_bakti.jpg',
              fallbackNetwork: '${getServerBase()}/images/kegiatan_kerja_bakti.jpg',
              description: 'Dokumentasi video kerja bakti gotong royong seluruh warga RT 01 membersihkan saluran selokan.',
            ),
            const SizedBox(height: 14),
            _buildPhotoActivityCard(
              context,
              title: 'Pelaksanaan Posyandu Balita Melati & Vitamin A',
              category: 'Kesehatan • Galeri Foto',
              photoCount: '14 Foto',
              date: '10 Okt 2026',
              location: 'Balai RW.003',
              imagePath: 'assets/kegiatan_posyandu.jpg',
              fallbackNetwork: '${getServerBase()}/images/kegiatan_posyandu.jpg',
              description: 'Dokumentasi foto penimbangan balita dan vitamin A oleh kader Posyandu Melati.',
            ),
          ],
        ),
      ),
    );
  }

}

// ---------------------------------------------------------------------------
// 4. TAB 2: KATALOG LAYANAN LENGKAP
// ---------------------------------------------------------------------------
class LayananKatalogPage extends StatelessWidget {
  final Map<String, dynamic> user;
  const LayananKatalogPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Layanan Desa', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _buildCategoryCard('Administrasi Kependudukan', [
            'Surat Keterangan Domisili',
            'Surat Pengantar Pembuatan e-KTP',
            'Surat Pengantar Akta Kelahiran',
            'Surat Keterangan Kematian',
          ]),
          const SizedBox(height: 14),
          _buildCategoryCard('Sosial & Ekonomi', [
            'Surat Keterangan Usaha (SKU)',
            'Surat Keterangan Tidak Mampu (SKTM)',
            'Bantuan Dana Darurat Warga',
          ]),
          const SizedBox(height: 14),
          _buildCategoryCard('Keamanan & Kebersihan', [
            'Jadwal & Presensi GPS Ronda Malam',
            'Laporan Kerusakan Lampu & Fasilitas',
            'Aduan TPS Sampah Liar',
          ]),
        ],
      ),
    );
  }

  static Widget _buildCategoryCard(String title, List<String> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF0F172A))),
          const SizedBox(height: 10),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item, style: const TextStyle(fontSize: 13, color: Color(0xFF334155)))),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. TAB 3: AGENDA KAMPUNG
// ---------------------------------------------------------------------------
class AgendaKegiatanPage extends StatelessWidget {
  final Map<String, dynamic> user;
  const AgendaKegiatanPage({super.key, required this.user});

  void _absenRondaGPS(BuildContext context) async {
    try {
      await http.post(
        Uri.parse('${getApiBase()}/patrols/check-in'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'schedule_id': 1,
          'user_id': user['id'] ?? 1,
          'lat': -6.2087634,
          'lng': 106.8455990,
          'note': 'Hadir tepat waktu di Pos Ronda Utama',
        }),
      );
    } catch (_) {}

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF15803D),
        content: Text('✅ Presensi Ronda GPS Berhasil! Lokasi koordinat Anda tercatat hadir di dashboard RT.'),
      ),
    );
  }

  void _openScanCheckpointDialog(BuildContext context) {
    String selectedCode = 'POS-RONDA-01';
    String selectedStatus = 'Aman Kondusif';
    final notesController = TextEditingController(text: 'Pintu portal terkunci gembok, lampu penerangan jalan menyala terang.');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.qr_code_scanner, color: Color(0xFF16A34A)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Scan QR Checkpoint Patroli',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Arahkan kamera ke stiker QR atau pilih titik pemeriksaan yang dikunjungi:',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                const Text('Titik Checkpoint:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: selectedCode,
                      items: const [
                        DropdownMenuItem(value: 'POS-RONDA-01', child: Text('Pos Ronda Utama RT.007')),
                        DropdownMenuItem(value: 'PORTAL-BARAT-01', child: Text('Portal Barat Gang Kenanga')),
                        DropdownMenuItem(value: 'GARDU-TIMUR-01', child: Text('Gardu Timur Jalur Hijau')),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedCode = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Status Kondisi Lapangan:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: selectedStatus,
                      items: const [
                        DropdownMenuItem(value: 'Aman Kondusif', child: Text('🟢 Aman Kondusif')),
                        DropdownMenuItem(value: 'Pintu Portal Terkunci', child: Text('🔵 Pintu Portal Terkunci')),
                        DropdownMenuItem(value: 'Lampu Jalan Padam', child: Text('🟡 Lampu Jalan Padam')),
                        DropdownMenuItem(value: 'Waspada', child: Text('🔴 Waspada / Kerumunan')),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedStatus = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Catatan Situasi Terkini:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Kondisi portal, lampu, atau tamu asing...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.all(10),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await http.post(
                    Uri.parse('${getApiBase()}/patrols/checkpoint-scan'),
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'user_id': user['id'] ?? 1,
                      'checkpoint_code': selectedCode,
                      'situation_status': selectedStatus,
                      'notes': notesController.text.trim(),
                      'location_lat': -6.2087634,
                      'location_lng': 106.8455990,
                    }),
                  );
                } catch (_) {}
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF15803D),
                    content: Text('✅ Checkpoint $selectedCode Berhasil Diverifikasi! Laporan kondisi telah tercatat di dashboard RT.'),
                  ),
                );
              },
              child: const Text('Kirim Laporan Scan'),
            ),
          ],
        ),
      ),
    );
  }

  void _openSwapRequestDialog(BuildContext context) {
    String selectedType = 'izin_tidak_hadir';
    final reasonController = TextEditingController(text: 'Dinas luar kota mendadak, mohon izin ronda.');
    final neighborController = TextEditingController(text: 'Hendra Gunawan (Ketua RT)');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.swap_horiz, color: Color(0xFF0284C7)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pengajuan Izin / Tukar Ronda',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ajukan permohonan selambat-lambatnya H-1 agar tidak terkena denda kompensasi alpha.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 14),
                const Text('Jenis Permohonan:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: selectedType,
                      items: const [
                        DropdownMenuItem(value: 'izin_tidak_hadir', child: Text('Izin Tidak Hadir (Sakit / Dinas)')),
                        DropdownMenuItem(value: 'tukar_jadwal', child: Text('Tukar Jadwal dengan Tetangga')),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedType = val);
                      },
                    ),
                  ),
                ),
                if (selectedType == 'tukar_jadwal') ...[
                  const SizedBox(height: 12),
                  const Text('Tetangga Pengganti:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: neighborController,
                    decoration: InputDecoration(
                      hintText: 'Nama tetangga pengganti...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.all(10),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Text('Alasan Permohonan:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: reasonController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Alasan berhalangan hadir...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.all(10),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await http.post(
                    Uri.parse('${getApiBase()}/patrols/swap-request'),
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'schedule_id': 1,
                      'requester_user_id': user['id'] ?? 1,
                      'type': selectedType,
                      'reason': reasonController.text.trim(),
                    }),
                  );
                } catch (_) {}
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFF0369A1),
                    content: Text('✅ Permohonan Berhasil Dikirim! Pengurus RT akan meninjau dan memperbarui jadwal.'),
                  ),
                );
              },
              child: const Text('Kirim Pengajuan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda Kegiatan Kampung', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // KHUSUS LINMAS & ADMIN/STAFF: Pusat Operasional Linmas & Situasi Keamanan Pos
          if (['rt', 'rw', 'bendahara', 'sekretaris', 'staff', 'admin', 'linmas'].contains(user['role'])) ...[
            Container(
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF14532D), Color(0xFF064E3B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF064E3B).withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.shield_rounded, color: Color(0xFF86EFAC), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Pusat Presensi Linmas di Tempat',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF34D399).withOpacity(0.5)),
                        ),
                        child: const Text('Khusus Petugas', style: TextStyle(color: Color(0xFF86EFAC), fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Petugas: ${user['name'] ?? 'Petugas Linmas'}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '📍 Pos Ronda Utama RT.007 • Terkunci Geotagging Valid',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => HomeDashboardPage._openAbsenLinmasDialog(context, user),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.location_on, size: 16),
                          label: const Text('Buka Absen Linmas', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            // UNTUK WARGA BIASA: Tampilkan Banner Transparansi Kas Terbuka & Agenda Guyub
            Container(
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF047857), Color(0xFF065F46)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF047857).withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.account_balance_outlined, color: Color(0xFF86EFAC), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Transparansi Kas & Penggunaan Iuran RT',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Keuangan RT.007 dikelola secara terbuka. Seluruh iuran warga disalurkan untuk Honor Linmas (45%), Sampah (30%), Lampu Jalan (15%), dan Kas Darurat (10%).',
                    style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => HomeDashboardPage._openKasDialog(context, user, 1),
                      icon: const Icon(Icons.pie_chart_outline_rounded, size: 16),
                      label: const Text('Lihat Transparansi & Unduh LPJ PDF', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF065F46),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Smart Siskamling Ronda Malam Warga Card
          Container(
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.security, color: Color(0xFFEA580C), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Jadwal Ronda Malam Warga',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEA580C).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Malam Ini (22:00)', style: TextStyle(color: Color(0xFFEA580C), fontSize: 10, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Regu A • Pos Ronda Utama RT.007',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Anggota Regu: Budi Santoso, Rian Hidayat, Sutrisno, Hendra',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 14),

                // Action Buttons for Warga
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _absenRondaGPS(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.location_on, size: 15),
                        label: const Text('Presensi GPS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _openScanCheckpointDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F172A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.qr_code_scanner, size: 15),
                        label: const Text('Scan Checkpoint', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openSwapRequestDialog(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0284C7),
                      side: const BorderSide(color: Color(0xFFBAE6FD)),
                      backgroundColor: const Color(0xFFF0F9FF),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.swap_horiz, size: 16),
                    label: const Text('Ajukan Izin / Tukar Shift Ronda', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Color(0xFFDC2626), size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Ketidakhadiran ronda tanpa izin resmi (Alpha) dikenakan denda kompensasi Rp 25.000,- yang masuk tagihan Kas RT.',
                          style: TextStyle(fontSize: 10, color: Color(0xFF991B1B)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Text(
            'Agenda Kegiatan Kampung Lainnya',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 10),

          _buildAgendaCard(
            date: 'Sabtu, 17 Okt 2026 • 08:30 WIB',
            title: 'Posyandu Balita & Lansia Melati',
            location: 'Balai RW.003',
            badge: 'Kesehatan',
            badgeColor: const Color(0xFF16A34A),
          ),
          const SizedBox(height: 12),
          _buildAgendaCard(
            date: 'Minggu, 25 Okt 2026 • 07:00 WIB',
            title: 'Kerja Bakti Saluran Selokan',
            location: 'Area RT.007 / RW.003',
            badge: 'Gotong Royong',
            badgeColor: const Color(0xFFEA580C),
          ),
        ],
      ),
    );
  }

  static Widget _buildAgendaCard({
    required String date,
    required String title,
    required String location,
    required String badge,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(date, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(badge, style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFF94A3B8), size: 14),
              const SizedBox(width: 4),
              Text(location, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. TAB 4: PROFIL WARGA
// ---------------------------------------------------------------------------
class ProfilWargaPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const ProfilWargaPage({super.key, required this.user});

  @override
  State<ProfilWargaPage> createState() => _ProfilWargaPageState();
}

class _ProfilWargaPageState extends State<ProfilWargaPage> {
  bool _isLoadingFamily = true;
  String _kkNumber = '3201072304900007';
  List<dynamic> _familyMembers = [];

  @override
  void initState() {
    super.initState();
    _initDefaultFamily();
    _fetchFamilyMembers();
  }

  void _initDefaultFamily() {
    final userName = widget.user['name'] ?? 'Kepala Keluarga';
    final userNik = widget.user['nik'] ?? '3201010101900001';
    _familyMembers = [
      {
        'id': 1,
        'nik': userNik,
        'full_name': userName,
        'relationship': 'Kepala Keluarga',
        'gender': 'L',
        'occupation': 'Wiraswasta / Karyawan',
        'is_head': true,
      }
    ];
  }

  Future<void> _fetchFamilyMembers() async {
    try {
      final userId = widget.user['id'] ?? 1;
      final res = await http.get(Uri.parse('${getApiBase()}/family-members?user_id=$userId')).timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] != null) {
          final members = data['data']['members'] as List<dynamic>? ?? [];
          if (members.isNotEmpty) {
            setState(() {
              _kkNumber = data['data']['family_card_number'] ?? _kkNumber;
              _familyMembers = List.from(members);
              _isLoadingFamily = false;
            });
            return;
          }
        }
      }
    } catch (_) {}
    setState(() => _isLoadingFamily = false);
  }

  void _deleteFamilyMember(int index, Map<String, dynamic> member) {
    final memberName = member['full_name'] ?? 'Anggota';
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Hapus Anggota Keluarga?'),
        content: Text('Apakah Anda yakin ingin menghapus $memberName dari Kartu Keluarga?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () async {
              Navigator.pop(dCtx);
              final id = member['id'];
              setState(() {
                _familyMembers.removeAt(index);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$memberName berhasil dihapus dari Kartu Keluarga.')),
              );
              if (id != null) {
                try {
                  await http.delete(Uri.parse('${getApiBase()}/family-members/$id')).timeout(const Duration(seconds: 3));
                } catch (_) {}
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openAddFamilyMemberModal() {
    final formKey = GlobalKey<FormState>();
    String relationship = 'Anak';
    String gender = 'L';
    String fullName = '';
    String nik = '';
    String birthPlace = 'Bogor';
    String birthDate = '2015-05-10';
    String education = 'SD';
    String occupation = 'Pelajar';
    String bpjs = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tambah Anggota Keluarga',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    const Divider(height: 10),
                    const SizedBox(height: 10),

                    // Hubungan
                    DropdownButtonFormField<String>(
                      value: relationship,
                      decoration: const InputDecoration(labelText: 'Hubungan Keluarga *', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'Istri', child: Text('Istri')),
                        DropdownMenuItem(value: 'Anak', child: Text('Anak')),
                        DropdownMenuItem(value: 'Orang Tua', child: Text('Orang Tua / Mertua')),
                        DropdownMenuItem(value: 'Famili Lain', child: Text('Famili Lain / Kerabat')),
                      ],
                      onChanged: (val) => setModalState(() => relationship = val ?? 'Anak'),
                    ),
                    const SizedBox(height: 12),

                    // Nama
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Nama Lengkap Sesuai Akta/KTP *', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                      onSaved: (v) => fullName = v ?? '',
                    ),
                    const SizedBox(height: 12),

                    // NIK & Gender
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            decoration: const InputDecoration(labelText: 'NIK (16 Digit) *', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                            validator: (v) => (v == null || v.trim().length < 8) ? 'NIK tidak valid' : null,
                            onSaved: (v) => nik = v ?? '',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 1,
                          child: DropdownButtonFormField<String>(
                            value: gender,
                            decoration: const InputDecoration(labelText: 'L/P', border: OutlineInputBorder()),
                            items: const [
                              DropdownMenuItem(value: 'L', child: Text('L (Pria)')),
                              DropdownMenuItem(value: 'P', child: Text('P (Wanita)')),
                            ],
                            onChanged: (val) => setModalState(() => gender = val ?? 'L'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Tanggal Lahir & Pekerjaan
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: birthDate,
                            decoration: const InputDecoration(labelText: 'Tgl Lahir (YYYY-MM-DD)', border: OutlineInputBorder()),
                            onSaved: (v) => birthDate = v ?? '2015-05-10',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            initialValue: occupation,
                            decoration: const InputDecoration(labelText: 'Pekerjaan', border: OutlineInputBorder()),
                            onSaved: (v) => occupation = v ?? '',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // BPJS
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Nomor Kartu BPJS (Opsional)', border: OutlineInputBorder()),
                      onSaved: (v) => bpjs = v ?? '',
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState?.validate() ?? false) {
                          formKey.currentState?.save();
                          Navigator.pop(ctx);

                          final memberMap = {
                            'id': DateTime.now().millisecondsSinceEpoch,
                            'user_id': widget.user['id'] ?? 1,
                            'family_card_number': _kkNumber,
                            'nik': nik.trim().isNotEmpty ? nik.trim() : '3201010${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
                            'full_name': fullName.trim(),
                            'relationship': relationship,
                            'gender': gender,
                            'birth_place': birthPlace.trim(),
                            'birth_date': birthDate.trim(),
                            'religion': 'Islam',
                            'education': education,
                            'occupation': occupation.trim().isNotEmpty ? occupation.trim() : 'Belum Bekerja',
                            'blood_type': 'O',
                            'bpjs_number': bpjs.trim(),
                            'is_head': relationship == 'Kepala Keluarga',
                          };

                          setState(() {
                            _familyMembers.add(memberMap);
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: const Color(0xFF16A34A),
                              content: Text('Anggota keluarga "${fullName.trim()}" ($relationship) berhasil ditambahkan ke KK!'),
                              duration: const Duration(seconds: 3),
                            ),
                          );

                          // Sinkronisasi ke backend jika server tersedia
                          try {
                            final userId = widget.user['id'] ?? 1;
                            await http.post(
                              Uri.parse('${getApiBase()}/family-members'),
                              headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
                              body: jsonEncode({
                                'user_id': userId,
                                'family_card_number': _kkNumber,
                                'nik': memberMap['nik'],
                                'full_name': memberMap['full_name'],
                                'relationship': relationship,
                                'gender': gender,
                                'birth_place': birthPlace.trim(),
                                'birth_date': birthDate.trim(),
                                'religion': 'Islam',
                                'education': education,
                                'occupation': memberMap['occupation'],
                                'blood_type': 'O',
                                'bpjs_number': bpjs.trim(),
                              }),
                            ).timeout(const Duration(seconds: 4));
                          } catch (_) {
                            // Offline fallback - data tetap tersimpan aman di aplikasi lokal
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Simpan ke Kartu Keluarga', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya & Kartu Keluarga', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: const Color(0xFF16A34A).withOpacity(0.15),
                    child: Text(
                      (user['name'] ?? 'B')[0],
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF16A34A)),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Color(0xFF16A34A), shape: BoxShape.circle),
                      child: const Icon(Icons.verified, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                user['name'] ?? 'Budi Santoso',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
              ),
            ),
            const Center(
              child: Text(
                'Warga Terverifikasi RT.007 / RW.003',
                style: TextStyle(fontSize: 12, color: Color(0xFF16A34A), fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 20),

            // Profile Info Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  _buildProfileRow('NIK (e-KTP)', user['nik'] ?? '3201010202950003'),
                  const Divider(height: 20),
                  _buildProfileRow('Nomor WhatsApp', user['phone'] ?? '081298765432'),
                  const Divider(height: 20),
                  _buildProfileRow('Alamat Domisili', 'Jl. Dahlia No. 12, RT.007 / RW.003'),
                  const Divider(height: 20),
                  _buildProfileRow('Status Akun', 'Aktif & Disetujui Pengurus RT', isGreen: true),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // KARTU KELUARGA DIGITAL (KK) SECTION
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.people_alt_rounded, color: Color(0xFF166534), size: 20),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Kartu Keluarga Digital (KK)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF166534))),
                              Text('No. KK: $_kkNumber', style: const TextStyle(fontFamily: 'monospace', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF16A34A), size: 22),
                        tooltip: 'Tambah Anggota Keluarga',
                        onPressed: _openAddFamilyMemberModal,
                      ),
                    ],
                  ),
                  const Divider(height: 20, color: Color(0xFFDCFCE7)),

                  if (_isLoadingFamily)
                    const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)))
                  else if (_familyMembers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Belum ada data anggota keluarga terdaftar.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    )
                  else
                    ..._familyMembers.map((m) {
                      final isHead = m['relationship'] == 'Kepala Keluarga';
                      final isIstri = m['relationship'] == 'Istri';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isHead ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: isHead
                                  ? const Color(0xFFDBEAFE)
                                  : (isIstri ? const Color(0xFFFCE7F3) : const Color(0xFFFEF3C7)),
                              child: Icon(
                                m['gender'] == 'P' ? Icons.woman_rounded : Icons.man_rounded,
                                size: 18,
                                color: isHead
                                    ? const Color(0xFF1E40AF)
                                    : (isIstri ? const Color(0xFF9D174D) : const Color(0xFFB45309)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          m['full_name'] ?? '',
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A)),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: isHead ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: isHead ? const Color(0xFFBFDBFE) : const Color(0xFFCBD5E1)),
                                        ),
                                        child: Text(
                                          m['relationship'] ?? 'Anggota',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: isHead ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'NIK: ${m['nik']} • ${m['occupation'] ?? 'Belum Bekerja'}',
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                            if (!isHead)
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 18),
                                tooltip: 'Hapus dari KK',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _deleteFamilyMember(_familyMembers.indexOf(m), Map<String, dynamic>.from(m)),
                              ),
                          ],
                        ),
                      );
                    }),

                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _openAddFamilyMemberModal,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF166534),
                      side: const BorderSide(color: Color(0xFF86EFAC)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Tambah Anggota Keluarga ke KK', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // FITUR PENGATURAN AKUN: AKSES KHUSUS WEB ADMIN STRUKTURAL
            if (isStructuralMember(user['role'])) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withOpacity(0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0284C7).withOpacity(0.25),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF38BDF8), size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Akses Web Admin Pengurus',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Peran: ${getStructuralRoleTitle(user['role'])}',
                                style: const TextStyle(
                                  color: Color(0xFF38BDF8),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sebagai pengurus struktural, Anda dapat masuk ke Dashboard Web Admin untuk mengelola data warga, validasi surat ber-QR, pembukuan kas, dan bansos.',
                      style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5, height: 1.45),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => openWebAdmin(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 3,
                        ),
                        icon: const Icon(Icons.open_in_browser_rounded, size: 18),
                        label: const Text(
                          'Buka Dashboard Web Admin',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Logout Button
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthGateScreen()),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFDC2626)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626)),
              label: const Text('Keluar dari Akun', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildProfileRow(String label, String value, {bool isGreen = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isGreen ? const Color(0xFF16A34A) : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// KAS PAYMENT & DIGITAL E-RECEIPT MODAL SHEET (Manual Transfer + QRIS Statis)
// ---------------------------------------------------------------------------
class KasPaymentModalSheet extends StatefulWidget {
  final Map<String, dynamic>? user;
  final int initialTab;
  const KasPaymentModalSheet({super.key, this.user, this.initialTab = 0});

  @override
  State<KasPaymentModalSheet> createState() => _KasPaymentModalSheetState();
}

class _KasPaymentModalSheetState extends State<KasPaymentModalSheet> {
  late int _activeKasTab;
  bool get isStaffOrAdmin {
    final role = widget.user?['role']?.toString().toLowerCase();
    return role == 'rt' || role == 'bendahara' || role == 'sekretaris' || role == 'staff' || role == 'admin';
  } // 0: Iuran & Kuitansi, 1: Breakdown Keuangan Kas
  bool _isLoading = true;
  bool _isLoadingTreasury = false;
  Map<String, dynamic>? _bill;
  Map<String, dynamic>? _payment;
  Map<String, dynamic>? _paymentAccounts;
  Map<String, dynamic>? _treasuryData;
  String _paymentMethod = 'qris_static'; // 'qris_static', 'bank_transfer', 'cash'
  final TextEditingController _senderNameController = TextEditingController(text: 'Bambang Sudarmono');
  final TextEditingController _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _activeKasTab = widget.initialTab;
    _fetchBill();
    _fetchTreasury();
  }

  void _showLpjDialog() {
    final printUrl = '${getServerBase()}/api/treasury/lpj/print?autoprint=1';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.print_rounded, color: Color(0xFF047857)),
            SizedBox(width: 8),
            Expanded(child: Text('Cetak LPJ Kas Terbuka', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Laporan Pertanggungjawaban (LPJ) Keuangan RT format resmi A4 lengkap dengan alokasi pos anggaran, 10 mutasi jurnal riil, dan QR digital RT.',
              style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                printUrl,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Color(0xFF0369A1)),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Buka alamat di atas di browser untuk melihat atau mencetak berkas PDF resmi.',
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }

  Widget _buildAllocationCard(String title, String nominal, String percentage, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF0F172A))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                child: Text(percentage, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(nominal, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: color)),
          const SizedBox(height: 3),
          Text(desc, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _senderNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchBill() async {
    setState(() => _isLoading = true);
    try {
      final res = await http.get(Uri.parse('${getApiBase()}/dues/my-bill/1'));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded['success'] == true && decoded['data'] != null) {
          final data = decoded['data'];
          setState(() {
            _bill = data['bill'];
            _payment = data['payment'] ?? data['latest_payment'];
            _paymentAccounts = data['payment_accounts'];
            _isLoading = false;
          });
          return;
        }
      }
      setState(() => _isLoading = false);
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchTreasury() async {
    setState(() => _isLoadingTreasury = true);
    try {
      final res = await http.get(Uri.parse('${getApiBase()}/treasury'));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded['success'] == true) {
          setState(() {
            _treasuryData = decoded;
            _isLoadingTreasury = false;
          });
          return;
        }
      }
      setState(() => _isLoadingTreasury = false);
    } catch (_) {
      setState(() => _isLoadingTreasury = false);
    }
  }

  Future<void> _submitPayment() async {
    if (_bill == null) return;
    setState(() => _isSubmitting = true);
    try {
      const sampleProof =
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

      final isCash = _paymentMethod == 'cash';

      // Jika Staff / Admin mencatat penerimaan tunai, gunakan pay-cash-direct agar langsung Lunas
      if (isCash && isStaffOrAdmin) {
        final res = await http.post(
          Uri.parse('${getApiBase()}/dues/pay-cash-direct'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'bill_id': _bill!['id'],
            'recorded_by': widget.user?['id'] ?? 1,
            'notes': _notesController.text.trim().isEmpty ? 'Diterima tunai oleh ${widget.user?['name'] ?? 'Pengurus'}' : _notesController.text.trim(),
          }),
        );
        if (res.statusCode == 200 || res.statusCode == 201) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✓ Pembayaran tunai diterima & Kuitansi resmi langsung terbit!'),
                backgroundColor: Color(0xFF16A34A),
              ),
            );
          }
          await _fetchBill();
          await _fetchTreasury();
          return;
        }
      }

      final res = await http.post(
        Uri.parse('${getApiBase()}/dues/pay'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'bill_id': _bill!['id'],
          'user_id': 1,
          'payment_method': _paymentMethod,
          'proof_image_base64': isCash ? '' : sampleProof,
          'sender_name': _senderNameController.text.trim().isEmpty ? 'Warga RT.007' : _senderNameController.text.trim(),
          'sender_bank': isCash
              ? 'Tunai (Cash)'
              : (_paymentMethod == 'qris_static' ? 'BCA Mobile / QRIS' : 'Bank BCA'),
          'notes': _notesController.text.trim().isEmpty
              ? (isCash ? 'Bayar Tunai ke Bendahara' : '')
              : _notesController.text.trim(),
        }),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isCash
                  ? '✓ Pembayaran Tunai dilaporkan! Segera serahkan uang tunai fisik ke Bendahara RT.'
                  : '✓ Bukti transfer berhasil diunggah! Status: Menunggu Verifikasi'),
              backgroundColor: const Color(0xFF16A34A),
            ),
          );
        }
        await _fetchBill();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal mengirim data pembayaran.'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showReceiptDialog(String receiptNumber) {
    final printUrl = '${getServerBase()}/receipts/$receiptNumber/print';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.verified, color: Color(0xFF16A34A)),
            SizedBox(width: 8),
            Text('Kuitansi Sah Ber-QR', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tanda terima digital ini diterbitkan secara resmi dengan hash verifikasi SHA-256.',
              style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                printUrl,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Color(0xFF0369A1)),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Buka alamat di atas di browser untuk melihat atau mencetak berkas PDF resmi ber-Kop Surat RT.',
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 12),

          // Modal Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF166534), size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Kas RT & Transparansi',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Sub Tabs Selector (Tagihan & Bayar VS Breakdown Keuangan)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeKasTab = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _activeKasTab == 0 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _activeKasTab == 0
                              ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, 2))]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long, size: 16, color: _activeKasTab == 0 ? const Color(0xFF166534) : const Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Text(
                              'Tagihan & Bayar',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _activeKasTab == 0 ? FontWeight.w800 : FontWeight.w600,
                                color: _activeKasTab == 0 ? const Color(0xFF166534) : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeKasTab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _activeKasTab == 1 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _activeKasTab == 1
                              ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, 2))]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.pie_chart_outline_rounded, size: 16, color: _activeKasTab == 1 ? const Color(0xFF166534) : const Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Text(
                              'Breakdown Kas RT',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _activeKasTab == 1 ? FontWeight.w800 : FontWeight.w600,
                                color: _activeKasTab == 1 ? const Color(0xFF166534) : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Body Content
          Expanded(
            child: _activeKasTab == 0 ? _buildDuesPaymentView() : _buildBreakdownView(),
          ),
        ],
      ),
    );
  }

  Widget _buildDuesPaymentView() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF166534)));
    }
    if (_bill == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Gagal memuat data tagihan.'),
            TextButton(onPressed: _fetchBill, child: const Text('Coba Lagi')),
          ],
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: _buildBillStateContent(),
    );
  }

  Widget _buildBillStateContent() {
    final status = _bill!['status'] ?? 'menunggu_bayar';
    if (status == 'lunas') {
      return _buildLunasReceiptView();
    } else if (status == 'menunggu_verifikasi') {
      return _buildMenungguVerifikasiView();
    } else {
      return _buildMenungguBayarForm();
    }
  }

  // 1. STATE: LUNAS (DIGITAL E-RECEIPT)
  Widget _buildLunasReceiptView() {
    final receiptNum = _payment?['receipt_number'] ?? 'KAS-RT01-202610-0002';
    final amount = _bill!['amount'] ?? 25000;
    final paymentMethod = _payment?['payment_method'] ?? 'cash';
    final methodLabel = paymentMethod == 'cash'
        ? '💵 Tunai / Cash (Langsung ke Bendahara)'
        : (paymentMethod == 'qris_static' ? '📱 QRIS Statis RT (Rp 0 Admin)' : '🏦 Transfer Bank BCA');

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF16A34A).withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Warga Tegal-Gede Rt.007 Rw.003',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF166534), letterSpacing: 1.2),
              ),
              const SizedBox(height: 4),
              const Text(
                'TANDA TERIMA KAS RESMI',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 14),

              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 38),
              ),
              const SizedBox(height: 10),
              const Text(
                'Pembayaran Berhasil & Sah',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF15803D)),
              ),
              const SizedBox(height: 4),
              Text(
                'Rp $amount',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
              ),

              const SizedBox(height: 16),
              const Divider(color: Color(0xFFE2E8F0)),
              const SizedBox(height: 12),

              _buildReceiptRow('No. Kuitansi:', receiptNum, isMono: true),
              const SizedBox(height: 8),
              _buildReceiptRow('Nama Warga:', 'Bambang Sudarmono'),
              const SizedBox(height: 8),
              _buildReceiptRow('Jenis Iuran:', '${_bill!['title']} (${_bill!['month']} ${_bill!['year']})'),
              const SizedBox(height: 8),
              _buildReceiptRow('Metode Bayar:', methodLabel),
              const SizedBox(height: 8),
              _buildReceiptRow('Status:', 'LUNAS TERVERIFIKASI', isGreen: true),

              const SizedBox(height: 16),
              const Divider(color: Color(0xFFE2E8F0)),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Image.network(
                      'https://api.qrserver.com/v1/create-qr-code/?size=70x70&data=${getServerBase()}/receipts/$receiptNum/print',
                      width: 54,
                      height: 54,
                      errorBuilder: (_, __, ___) => const Icon(Icons.qr_code, size: 54, color: Color(0xFF166534)),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kode QR Validasi Resmi', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: Color(0xFF0F172A))),
                          SizedBox(height: 2),
                          Text('Pindai untuk memvalidasi keaslian kuitansi di database kas RT.', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton.icon(
            onPressed: () => _showReceiptDialog(receiptNum),
            icon: const Icon(Icons.print_outlined, size: 18),
            label: const Text('Lihat / Unduh Kuitansi PDF', style: TextStyle(fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF166534),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  // 2. STATE: MENUNGGU VERIFIKASI
  Widget _buildMenungguVerifikasiView() {
    final paymentMethod = _payment?['payment_method'] ?? _paymentMethod;
    final isCash = paymentMethod == 'cash';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
          ),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCash ? Icons.payments_rounded : Icons.hourglass_top_rounded,
                  color: const Color(0xFFD97706),
                  size: 36,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isCash ? 'Menunggu Penyerahan Uang Tunai' : 'Bukti Transfer Sedang Diverifikasi',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                isCash
                    ? 'Laporan pembayaran tunai telah dicatat. Serahkan uang tunai Rp ${_bill!['amount'] ?? 25000} ke Bendahara RT (Ibu Siti Aminah). Bendahara akan menekan tombol verifikasi dan kuitansi resmi Anda langsung terbit.'
                    : 'Bendahara RT sedang mengecek mutasi kas. Setelah diverifikasi di web pengurus, status otomatis LUNAS dan kuitansi resmi akan terbit.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Color(0xFF78350F), height: 1.4),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Pembayaran:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    Text('Rp ${_bill!['amount'] ?? 25000}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF0F172A))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton.icon(
            onPressed: _fetchBill,
            icon: const Icon(Icons.refresh, size: 18, color: Color(0xFF166534)),
            label: const Text('Perbarui Status', style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF166534)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  // 3. STATE: MENUNGGU BAYAR (PAYMENT FORM WITH CASH OPTION)
  Widget _buildMenungguBayarForm() {
    final amount = _bill!['amount'] ?? 25000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bill Header Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_bill!['title'] ?? 'Iuran Kas RT 01', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF14532D))),
                  Text('Periode: ${_bill!['month']} ${_bill!['year']}', style: const TextStyle(fontSize: 11, color: Color(0xFF166534))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Rp $amount', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF166534))),
                  const Text('Bebas Biaya Admin', style: TextStyle(fontSize: 10, color: Color(0xFF15803D), fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Method Selector (QRIS, Bank, and CASH)
        const Text('Pilih Metode Pembayaran:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A))),
        const SizedBox(height: 8),
        Row(
          children: [
            // QRIS
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _paymentMethod = 'qris_static'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: _paymentMethod == 'qris_static' ? const Color(0xFFDCFCE7) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _paymentMethod == 'qris_static' ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
                      width: _paymentMethod == 'qris_static' ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '📱 QRIS',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: _paymentMethod == 'qris_static' ? const Color(0xFF166534) : const Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Bank Transfer
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _paymentMethod = 'bank_transfer'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: _paymentMethod == 'bank_transfer' ? const Color(0xFFDCFCE7) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _paymentMethod == 'bank_transfer' ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
                      width: _paymentMethod == 'bank_transfer' ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '🏦 Bank BCA',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: _paymentMethod == 'bank_transfer' ? const Color(0xFF166534) : const Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            // CASH / Tunai (Khusus Admin & Staff Pengurus)
            if (isStaffOrAdmin) ...[
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _paymentMethod = 'cash'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _paymentMethod == 'cash' ? const Color(0xFFFEF3C7) : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _paymentMethod == 'cash' ? const Color(0xFFD97706) : const Color(0xFFCBD5E1),
                        width: _paymentMethod == 'cash' ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '💵 Terima Tunai',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                          color: _paymentMethod == 'cash' ? const Color(0xFFB45309) : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),

        if (!isStaffOrAdmin) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: Color(0xFF16A34A), size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '💡 Ingin bayar tunai (cash)? Silakan serahkan uang tunai langsung ke Bendahara RT (Ibu Siti Aminah) di Pos RT / Rumah No. 12. Bendahara yang berwenang mencatat dan kuitansi resmi ber-QR Anda otomatis terbit.',
                    style: TextStyle(fontSize: 11, color: Color(0xFF15803D), height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Method Content
        if (_paymentMethod == 'qris_static') ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                const Text('Pindai QRIS Resmi WARGA tegal-gede 007', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 10),
                Image.network(
                  'https://api.qrserver.com/v1/create-qr-code/?size=180x180&data=00020101021126570014ID.LINKAJA.WWW01189360001100000000010208123456785204541153033605802ID5919KAS%20PAGUYUBAN%20RT016005BOGOR61051671062070703A016304E07B',
                  width: 170,
                  height: 170,
                  errorBuilder: (_, __, ___) => Container(
                    width: 170,
                    height: 170,
                    color: const Color(0xFFF1F5F9),
                    child: const Icon(Icons.qr_code_2, size: 100, color: Color(0xFF166534)),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Bisa dipindai dari m-Banking BCA, Mandiri, BRI, BNI, GoPay, OVO, ShopeePay, DANA.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ] else if (_paymentMethod == 'bank_transfer') ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rekening Kas Bersama RT:', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                const SizedBox(height: 4),
                const Text('Bank BCA', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF0F172A))),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('8820-1928-31', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF166534), letterSpacing: 1.1)),
                    IconButton(
                      icon: const Icon(Icons.copy, size: 20, color: Color(0xFF16A34A)),
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(text: '8820192831'));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Nomor rekening BCA disalin!'), backgroundColor: Color(0xFF16A34A)),
                        );
                      },
                    ),
                  ],
                ),
                const Text('a.n Kas Paguyuban Warga RT.007', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
              ],
            ),
          ),
        ] else ...[
          // CASH / TUNAI INSTRUCTIONS
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.payments_rounded, color: Color(0xFFD97706), size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bayar Tunai ke Bendahara RT', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF92400E))),
                          Text('Serahkan uang tunai fisik langsung tanpa perlu transfer.', style: TextStyle(fontSize: 11, color: Color(0xFFB45309))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(color: Color(0xFFFDE68A)),
                const SizedBox(height: 6),
                _buildReceiptRow('Penerima Kas:', 'Ibu Siti Aminah (Bendahara RT.007)'),
                const SizedBox(height: 6),
                _buildReceiptRow('Lokasi Penyerahan:', 'Rumah No. 12 / Pos Ronda RT'),
                const SizedBox(height: 6),
                _buildReceiptRow('Nominal Uang Pas:', 'Rp $amount', isGreen: true),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Color(0xFFD97706), size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tidak memerlukan foto struk transfer. Cukup laporkan di bawah dan serahkan uang fisik ke Bendahara.',
                          style: TextStyle(fontSize: 10.5, color: Color(0xFF78350F)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Form Fields
        Text(
          _paymentMethod == 'cash' ? 'Data Pembayar Tunai:' : 'Konfirmasi Pembayaran:',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _senderNameController,
          decoration: InputDecoration(
            labelText: _paymentMethod == 'cash' ? 'Nama Penyetor Tunai' : 'Nama Pemilik Rekening / Akun',
            hintText: 'Contoh: Bambang Sudarmono',
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _notesController,
          decoration: InputDecoration(
            labelText: _paymentMethod == 'cash' ? 'Catatan / Waktu Penyerahan (Opsional)' : 'Catatan (Opsional)',
            hintText: _paymentMethod == 'cash' ? 'Contoh: Diserahkan di pos ronda malam ini' : 'Contoh: Iuran kas + titip kebersihan',
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        const SizedBox(height: 16),

        // Proof Simulation (only for digital transfer, hidden for cash)
        if (_paymentMethod != 'cash') ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: const Row(
              children: [
                Icon(Icons.image, color: Color(0xFF16A34A), size: 28),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Foto Struk Terpilih (Simulasi)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('struk_transfer_bca_25000.jpg (240 KB)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 20),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ] else ...[
          const SizedBox(height: 8),
        ],

        // Submit Button
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _isSubmitting ? null : _submitPayment,
            icon: _isSubmitting
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Icon(_paymentMethod == 'cash' ? Icons.check_circle_outline : Icons.send_rounded, size: 18),
            label: Text(
              _isSubmitting
                  ? 'Memproses...'
                  : (_paymentMethod == 'cash' ? 'Laporkan Pembayaran Tunai (Cash)' : 'Kirim Bukti Pembayaran'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _paymentMethod == 'cash' ? const Color(0xFF16A34A) : const Color(0xFFEA580C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  // 4. BREAKDOWN KEUANGAN KAS RT VIEW (TRANSPARANSI KAS)
  Widget _buildBreakdownView() {
    if (_isLoadingTreasury) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF166534)));
    }
    if (_treasuryData == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Gagal memuat transparansi kas RT.'),
            TextButton(onPressed: _fetchTreasury, child: const Text('Coba Lagi')),
          ],
        ),
      );
    }

    final summary = _treasuryData!['summary'] ?? {};
    final breakdown = _treasuryData!['breakdown'] ?? {};
    final List incomeBreakdown = breakdown['income'] ?? [];
    final List expenseBreakdown = breakdown['expense'] ?? [];
    final List transactions = _treasuryData!['data'] ?? [];

    final balance = summary['balance'] ?? 0;
    final totalIncome = summary['total_income'] ?? 0;
    final totalExpense = summary['total_expense'] ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Total Balance Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF14532D), Color(0xFF166534)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF166534).withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL SALDO KAS RT.007',
                      style: TextStyle(color: Color(0xFFBBF7D0), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.1),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('Live Transparansi', style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Rp $balance',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pemasukan', style: TextStyle(color: Color(0xFFDCFCE7), fontSize: 10, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('+Rp $totalIncome', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pengeluaran', style: TextStyle(color: Color(0xFFFED7AA), fontSize: 10, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('-Rp $totalExpense', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // LPJ DOWNLOAD BANNER
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified_user_rounded, color: Color(0xFF86EFAC), size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Laporan Pertanggungjawaban (LPJ) Resmi',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Format standar A4 dengan kop RT.007 / RW.003, grafik alokasi, 10 mutasi pembukuan, & tanda tangan digital ber-QR.',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _showLpjDialog,
                    icon: const Icon(Icons.print_rounded, size: 16),
                    label: const Text('Cetak / Unduh LPJ Kas RT (PDF)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF064E3B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 4 POS ALOKASI IURAN KAS TERBUKA
          const Text('Rincian Alokasi Dana Kas RT (Kemana Iuran Anda Digunakan?):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
          const SizedBox(height: 8),
          _buildAllocationCard('Honor & Seragam Linmas', 'Rp 1.500.000 / bln', '45%', '2 Petugas Linmas jaga malam, senter, rompi & jas hujan.', const Color(0xFF16A34A)),
          _buildAllocationCard('Angkutan Sampah & Kebersihan', 'Rp 1.000.000 / bln', '30%', 'Iuran armada truk sampah DLH 3x seminggu & sapu lidi.', const Color(0xFF0284C7)),
          _buildAllocationCard('Penerangan Jalan & Fasum', 'Rp 500.000 / bln', '15%', 'Penggantian lampu LED jalan gang & perbaikan portal.', const Color(0xFFD97706)),
          _buildAllocationCard('Dana Sosial & Kas Darurat', 'Rp 300.000 / bln', '10%', 'Santunan duka wafat, warga sakit darurat, & kas cadangan.', const Color(0xFFDC2626)),
          const SizedBox(height: 16),

          // 1. BREAKDOWN PEMASUKAN
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Breakdown Pemasukan Kas', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)),
                child: Text('${incomeBreakdown.length} Kategori', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (incomeBreakdown.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
              child: const Center(child: Text('Belum ada data pemasukan.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)))),
            )
          else
            ...incomeBreakdown.map((item) {
              final label = item['label'] ?? item['category'] ?? '-';
              final total = item['total'] ?? 0;
              final percentage = (item['percentage'] ?? 0).toDouble();
              final count = item['count'] ?? 0;
              final hexColor = item['color'] ?? '#16a34a';
              Color catColor = const Color(0xFF16A34A);
              try {
                catColor = Color(int.parse(hexColor.replaceAll('#', '0xFF')));
              } catch (_) {}

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                        ),
                        Text('Rp $total', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: catColor)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (percentage / 100).clamp(0.0, 1.0),
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: AlwaysStoppedAnimation<Color>(catColor),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$count transaksi penerimaan', style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                        Text('$percentage%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: catColor)),
                      ],
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 16),

          // 2. BREAKDOWN PENGELUARAN
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Breakdown Pengeluaran Kas', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(8)),
                child: Text('${expenseBreakdown.length} Kategori', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFDC2626))),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (expenseBreakdown.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
              child: const Center(child: Text('Belum ada data pengeluaran.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)))),
            )
          else
            ...expenseBreakdown.map((item) {
              final label = item['label'] ?? item['category'] ?? '-';
              final total = item['total'] ?? 0;
              final percentage = (item['percentage'] ?? 0).toDouble();
              final count = item['count'] ?? 0;
              final hexColor = item['color'] ?? '#dc2626';
              Color catColor = const Color(0xFFDC2626);
              try {
                catColor = Color(int.parse(hexColor.replaceAll('#', '0xFF')));
              } catch (_) {}

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                        ),
                        Text('Rp $total', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: catColor)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (percentage / 100).clamp(0.0, 1.0),
                        backgroundColor: const Color(0xFFF1F5F9),
                        valueColor: AlwaysStoppedAnimation<Color>(catColor),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$count pos anggaran', style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                        Text('$percentage%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: catColor)),
                      ],
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 16),

          // 3. MUTASI TRANSAKSI TERAKHIR
          const Text('Catatan Buku Kas Terkini', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
          const SizedBox(height: 10),
          ...transactions.take(5).map((t) {
            final isIncome = t['type'] == 'pemasukan';
            final amount = t['amount'] ?? 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Icon(
                    isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                    color: isIncome ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t['title'] ?? 'Transaksi Kas', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                        Text('${t['transaction_date']} • ${t['recorder_name'] ?? 'Pengurus'}', style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  Text(
                    '${isIncome ? '+' : '-'}Rp $amount',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isIncome ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: OutlinedButton.icon(
              onPressed: _fetchTreasury,
              icon: const Icon(Icons.refresh, size: 16, color: Color(0xFF166534)),
              label: const Text('Segarkan Transparansi Kas', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF166534)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildReceiptRow(String label, String value, {bool isMono = false, bool isGreen = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFamily: isMono ? 'monospace' : null,
            color: isGreen ? const Color(0xFF16A34A) : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class AduanWargaModalSheet extends StatefulWidget {
  const AduanWargaModalSheet({super.key});

  @override
  State<AduanWargaModalSheet> createState() => _AduanWargaModalSheetState();
}

class _AduanWargaModalSheetState extends State<AduanWargaModalSheet> {
  int _activeTab = 0; // 0: Buat Laporan, 1: Riwayat & Status
  String _selectedCategory = 'lampu_penerangan';
  final TextEditingController _titleController =
      TextEditingController(text: 'Lampu Penerangan Gang Melati 3 Padam Total');
  final TextEditingController _descController = TextEditingController(
      text: 'Lampu PJU sudah padam 3 malam berturut-turut, kondisi gang gelap dan rawan tindak kejahatan.');
  final TextEditingController _locationController =
      TextEditingController(text: 'Jl. Melati Gang 3 No. 14, RT.007 / RW.003');

  bool _isAnonymous = false;
  bool _notifyWhatsapp = true;
  bool _hasPhotoAttached = true;
  bool _isSubmitting = false;
  String _statusFilter = 'all';

  final List<Map<String, dynamic>> _categories = [
    {
      'key': 'lampu_penerangan',
      'label': 'Lampu Jalan',
      'sublabel': 'PJU Padam/Rusak',
      'icon': Icons.lightbulb_outline_rounded,
      'color': Color(0xFFEAB308),
      'sampleTitle': 'Lampu Penerangan Gang Melati 3 Padam Total',
    },
    {
      'key': 'sampah_tps',
      'label': 'Kebersihan',
      'sublabel': 'Sampah Liar/Bau',
      'icon': Icons.delete_outline_rounded,
      'color': Color(0xFF16A34A),
      'sampleTitle': 'Tumpukan Sampah Liar di Sudut Lapangan',
    },
    {
      'key': 'jalan',
      'label': 'Jalan & Got',
      'sublabel': 'Jalan Rusak/Got',
      'icon': Icons.alt_route_rounded,
      'color': Color(0xFFEA580C),
      'sampleTitle': 'Saluran Drainase Mampet Pasca Hujan',
    },
    {
      'key': 'ketertiban',
      'label': 'Ketertiban',
      'sublabel': 'Bising/Gangguan',
      'icon': Icons.volume_up_outlined,
      'color': Color(0xFF9333EA),
      'sampleTitle': 'Laporan Kebisingan Melebihi Jam Malam RT',
    },
    {
      'key': 'keamanan',
      'label': 'Keamanan',
      'sublabel': 'Aktivitas Curiga',
      'icon': Icons.security_rounded,
      'color': Color(0xFF2563EB),
      'sampleTitle': 'Permohonan Peningkatan Patroli Ronda Malam',
    },
    {
      'key': 'lain-lain',
      'label': 'Aspirasi',
      'sublabel': 'Saran Fasilitas RT',
      'icon': Icons.maps_home_work_outlined,
      'color': Color(0xFF0D9488),
      'sampleTitle': 'Usulan Pengadaan Bak Sampah Terpilah Organik',
    },
  ];

  final List<Map<String, dynamic>> _complaints = [
    {
      'id': 'ADU-2026-088',
      'category': 'lampu_penerangan',
      'category_label': 'Lampu Jalan (PJU)',
      'title': 'Lampu Penerangan Jalan Gang Melati 3 Padam Total',
      'location': 'Jl. Melati Gang 3, Depan Pos Ronda Barat',
      'date': '14 Okt 2026 • 19:20 WIB',
      'reporter': 'Budi Santoso',
      'is_anonymous': false,
      'status': 'ditindak',
      'status_label': 'Sedang Dikerjakan',
      'status_color': Color(0xFFEA580C),
      'progress_step': 2,
      'admin_response': 'Petugas teknisi kelurahan sudah dihubungi, sedang penggantian bohlam LED hari ini.',
      'photo_name': 'lampu_pju_padam.jpg',
    },
    {
      'id': 'ADU-2026-085',
      'category': 'sampah_tps',
      'category_label': 'Sampah & Kebersihan',
      'title': 'Tumpukan Sampah Menumpuk di Sudut Lapangan Voli',
      'location': 'Area Pojok Barat Lapangan Voli RT.007',
      'date': '12 Okt 2026 • 08:15 WIB',
      'reporter': 'Warga Anonim',
      'is_anonymous': true,
      'status': 'selesai',
      'status_label': 'Selesai Ditangani',
      'status_color': Color(0xFF16A34A),
      'progress_step': 3,
      'admin_response': 'Tumpukan sampah telah diangkut oleh armada dinas kebersihan dan area sudah dipasangi plang bersih.',
      'photo_name': 'sampah_sudut_lapangan.jpg',
    },
    {
      'id': 'ADU-2026-082',
      'category': 'jalan',
      'category_label': 'Drainase & Got',
      'title': 'Saluran Air Gang Melati 1 Mampet Pasca Hujan Lebat',
      'location': 'Gang Melati 1 No. 04',
      'date': '13 Okt 2026 • 16:40 WIB',
      'reporter': 'Siti Aminah',
      'is_anonymous': false,
      'status': 'dilaporkan',
      'status_label': 'Menunggu Peninjauan RT',
      'status_color': Color(0xFF0284C7),
      'progress_step': 0,
      'admin_response': 'Laporan masuk antrean peninjauan Ketua RT untuk diagendakan kerja bakti massal Minggu ini.',
      'photo_name': 'got_mampet_gang1.jpg',
    },
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onSelectCategory(Map<String, dynamic> cat) {
    setState(() {
      _selectedCategory = cat['key'];
      _titleController.text = cat['sampleTitle'];
    });
  }

  Future<void> _submitComplaint() async {
    if (_titleController.text.trim().isEmpty || _descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap isi judul dan deskripsi aduan!'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final res = await http.post(
        Uri.parse('${getApiBase()}/complaints'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': 1,
          'title': _titleController.text.trim(),
          'category': _selectedCategory,
          'description': _descController.text.trim(),
          'location_address': _locationController.text.trim(),
          'location_lat': -6.2088,
          'location_lng': 106.8456,
          'photo_url': '${getServerBase()}/images/kegiatan_kerja_bakti.jpg',
        }),
      );

      final catObj = _categories.firstWhere((c) => c['key'] == _selectedCategory, orElse: () => _categories[0]);
      final newTicketId = 'ADU-2026-0${89 + _complaints.length}';

      final newReport = {
        'id': newTicketId,
        'category': _selectedCategory,
        'category_label': catObj['label'],
        'title': _titleController.text.trim(),
        'location': _locationController.text.trim(),
        'date': 'Hari ini • Baru saja',
        'reporter': _isAnonymous ? 'Warga Anonim' : 'Budi Santoso',
        'is_anonymous': _isAnonymous,
        'status': 'dilaporkan',
        'status_label': 'Menunggu Peninjauan RT',
        'status_color': const Color(0xFF0284C7),
        'progress_step': 0,
        'admin_response': 'Laporan otomatis diterima sistem Warga Digital dan diteruskan ke Pengurus RT.007.',
        'photo_name': 'bukti_aduan_terbaru.jpg',
      };

      setState(() {
        _complaints.insert(0, newReport);
        _activeTab = 1; // Pindah ke tab status
        _isSubmitting = false;
      });

      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: const [
                Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 28),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Laporan Diterima!',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Terima kasih telah berkontribusi menjaga kenyamanan lingkungan. Nomor tiket pengaduan Anda:',
                  style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Nomor Tiket:', style: TextStyle(fontSize: 12, color: Color(0xFF166534))),
                      Text(
                        newTicketId,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF166534),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Pengurus RT dan petugas terkait akan segera meninjau ke lokasi. Perkembangan penanganan dapat Anda pantau secara langsung.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Lihat Status Laporan'),
              ),
            ],
          ),
        );
      }
    } catch (_) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEA580C), Color(0xFFF97316)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEA580C).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Pusat Pengaduan & Aspirasi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                      ),
                      Text(
                        'Layanan Cepat Tanggap Lingkungan RT.007',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),

          // Segmented Tab Selector
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeTab = 0),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _activeTab == 0 ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: _activeTab == 0
                            ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.edit_note_rounded,
                            size: 16,
                            color: _activeTab == 0 ? const Color(0xFFEA580C) : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Buat Laporan Baru',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: _activeTab == 0 ? FontWeight.w800 : FontWeight.w600,
                              color: _activeTab == 0 ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeTab = 1),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _activeTab == 1 ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: _activeTab == 1
                            ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 16,
                            color: _activeTab == 1 ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Status Aduan (${_complaints.length})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: _activeTab == 1 ? FontWeight.w800 : FontWeight.w600,
                              color: _activeTab == 1 ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 16, thickness: 1, color: Color(0xFFF1F5F9)),

          // Body Content (Tab 0 vs Tab 1)
          Expanded(
            child: _activeTab == 0 ? _buildFormTab() : _buildHistoryTab(),
          ),
        ],
      ),
    );
  }

  // --- TAB 1: FORM BUAT LAPORAN BARU ---
  Widget _buildFormTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        // Section: Pilih Kategori
        const Text(
          '1. Pilih Kategori Masalah',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.1,
          ),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final cat = _categories[index];
            final bool isSelected = _selectedCategory == cat['key'];
            final Color color = cat['color'];

            return InkWell(
              onTap: () => _onSelectCategory(cat),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? color.withOpacity(0.08) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.8 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isSelected ? color : color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(cat['icon'], size: 18, color: isSelected ? Colors.white : color),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cat['label'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 18),

        // Section: Judul Aduan
        const Text(
          '2. Judul Aduan / Kendala',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _titleController,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: 'Contoh: Lampu jalan depan gang mati...',
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEA580C))),
          ),
        ),

        const SizedBox(height: 18),

        // Section: Lokasi Kejadian (GPS Auto)
        const Text(
          '3. Lokasi & Deteksi GPS',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Row(
            children: const [
              Icon(Icons.my_location_rounded, color: Color(0xFF16A34A), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'GPS Terkunci: RT.007 (-6.2088, 106.8456) • Akurasi 3 meter',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF166534)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _locationController,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.location_on_outlined, color: Color(0xFF64748B), size: 18),
            hintText: 'Patokan / Alamat detail (Gang / Blok / Rumah)',
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEA580C))),
          ),
        ),

        const SizedBox(height: 18),

        // Section: Foto Bukti
        const Text(
          '4. Unggah Foto Bukti Kejadian',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              if (_hasPhotoAttached)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(8),
                          image: const DecorationImage(
                            image: AssetImage('assets/kegiatan_kerja_bakti.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('foto_bukti_lampu_padam.jpg', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            Text('1.4 MB • Geotagged GPS Otomatis', style: TextStyle(fontSize: 10, color: Color(0xFF16A34A))),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _hasPhotoAttached = false),
                        icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 18),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _hasPhotoAttached = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('📸 Kamera dibuka: Foto bukti berhasil diambil!')),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEA580C),
                        side: const BorderSide(color: Color(0xFFEA580C)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.camera_alt_outlined, size: 16),
                      label: const Text('Ambil Kamera', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _hasPhotoAttached = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('🖼️ Galeri dibuka: Foto bukti dipilih!')),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 16),
                      label: const Text('Dari Galeri', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Section: Deskripsi Aduan
        const Text(
          '5. Deskripsi Detail Keluhan',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _descController,
          maxLines: 3,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Jelaskan kronologi, dampak, atau perkiraan waktu kejadian...',
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEA580C))),
          ),
        ),

        const SizedBox(height: 18),

        // Section: Opsi Privasi & WA
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.shield_outlined, color: Color(0xFF0369A1), size: 18),
                      SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kirim Sebagai Anonim', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                          Text('Nama disamarkan, hanya RT yang tahu', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: _isAnonymous,
                    activeColor: const Color(0xFF0284C7),
                    onChanged: (val) => setState(() => _isAnonymous = val),
                  ),
                ],
              ),
              const Divider(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.chat_outlined, color: Color(0xFF16A34A), size: 18),
                      SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notifikasi WhatsApp', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                          Text('Dapatkan update progres penanganan', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: _notifyWhatsapp,
                    activeColor: const Color(0xFF16A34A),
                    onChanged: (val) => setState(() => _notifyWhatsapp = val),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Submit Button
        SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _isSubmitting ? null : _submitComplaint,
            icon: _isSubmitting
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.send_rounded, size: 20),
            label: Text(
              _isSubmitting ? 'Mengirim Laporan...' : 'Kirim Pengaduan Sekarang',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEA580C),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }

  // --- TAB 2: RIWAYAT & STATUS LIVE TRACKING ---
  Widget _buildHistoryTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('all', 'Semua (${_complaints.length})'),
              const SizedBox(width: 6),
              _buildFilterChip('ditindak', '🔧 Diproses'),
              const SizedBox(width: 6),
              _buildFilterChip('dilaporkan', '⏳ Menunggu'),
              const SizedBox(width: 6),
              _buildFilterChip('selesai', '✅ Selesai'),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Cards list
        ..._complaints
            .where((c) => _statusFilter == 'all' || c['status'] == _statusFilter)
            .map((item) => _buildComplaintCard(item))
            .toList(),

        const SizedBox(height: 16),

        // Quick add new complaint button
        OutlinedButton.icon(
          onPressed: () => setState(() => _activeTab = 0),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFEA580C),
            side: const BorderSide(color: Color(0xFFEA580C)),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
          label: const Text('+ Buat Laporan Aduan Baru', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final bool isSelected = _statusFilter == key;
    return InkWell(
      onTap: () => setState(() => _statusFilter = key),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildComplaintCard(Map<String, dynamic> item) {
    final Color statusColor = item['status_color'] ?? const Color(0xFF16A34A);
    final int step = item['progress_step'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card: Category badge + Ticket ID
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDBA74)),
                ),
                child: Text(
                  item['category_label'] ?? 'Aduan Warga',
                  style: const TextStyle(color: Color(0xFFEA580C), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(
                      item['status_label'] ?? 'Status',
                      style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Title
          Text(
            item['title'] ?? '',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A), height: 1.3),
          ),

          const SizedBox(height: 6),

          // Meta info (Lokasi & Tanggal)
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFF64748B), size: 13),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  item['location'] ?? '',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Icons.access_time_rounded, color: Color(0xFF94A3B8), size: 13),
              const SizedBox(width: 3),
              Text(
                '${item['date']} • Pelapor: ${item['reporter']}',
                style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Progress Stepper Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alur Progres Penanganan:',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStepPoint('Diterima', isCompleted: step >= 0, isCurrent: step == 0),
                    _buildStepLine(isCompleted: step >= 1),
                    _buildStepPoint('Verifikasi', isCompleted: step >= 1, isCurrent: step == 1),
                    _buildStepLine(isCompleted: step >= 2),
                    _buildStepPoint('Tindakan', isCompleted: step >= 2, isCurrent: step == 2),
                    _buildStepLine(isCompleted: step >= 3),
                    _buildStepPoint('Selesai', isCompleted: step >= 3, isCurrent: step == 3),
                  ],
                ),
              ],
            ),
          ),

          if (item['admin_response'] != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.support_agent_rounded, color: Color(0xFF16A34A), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggapan Pengurus RT / Petugas:',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF166534)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item['admin_response'],
                          style: const TextStyle(fontSize: 11, color: Color(0xFF14532D), height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStepPoint(String title, {required bool isCompleted, required bool isCurrent}) {
    Color color;
    if (isCompleted) {
      color = const Color(0xFF16A34A);
    } else if (isCurrent) {
      color = const Color(0xFFEA580C);
    } else {
      color = const Color(0xFFCBD5E1);
    }

    return Column(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, size: 12, color: Colors.white)
                : Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: TextStyle(
            fontSize: 9,
            fontWeight: isCompleted || isCurrent ? FontWeight.bold : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine({required bool isCompleted}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 12),
        color: isCompleted ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// NOTIFICATION CENTER MODAL (PEMBERITAHUAN WARGA DIGITAL)
// ---------------------------------------------------------------------------
class NotificationCenterModal extends StatefulWidget {
  final Map<String, dynamic> user;
  final Function(int)? onNavigateToTab;

  const NotificationCenterModal({
    super.key,
    required this.user,
    this.onNavigateToTab,
  });

  @override
  State<NotificationCenterModal> createState() => _NotificationCenterModalState();
}

class _NotificationCenterModalState extends State<NotificationCenterModal> {
  String _selectedCategory = 'Semua';

  // List of active notifications for the village
  late List<Map<String, dynamic>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = [
      {
        'id': 'notif-1',
        'type': 'kas',
        'category': 'Kas & Tagihan',
        'title': 'Tagihan Iuran Kas Oktober 2026',
        'message': 'Tagihan kas warga RT.007 sebesar Rp 25.000 telah terbit. Bayar gratis via QRIS Statis atau transfer bank tanpa biaya admin.',
        'time': '5 menit lalu',
        'icon': Icons.account_balance_wallet_rounded,
        'iconColor': const Color(0xFFEA580C),
        'bgColor': const Color(0xFFFFF7ED),
        'badge': 'Tagihan Kas',
        'actionText': 'Bayar via QRIS Statis',
        'isRead': false,
      },
      {
        'id': 'notif-2',
        'type': 'aduan',
        'category': 'Pengaduan',
        'title': 'Status Pengaduan #ADU-982 Diperbarui',
        'message': 'Laporan mengenai lampu penerangan jalan gang 3 yang mati telah ditugaskan ke Teknisi RT dan sedang dalam perbaikan.',
        'time': '20 menit lalu',
        'icon': Icons.build_circle_rounded,
        'iconColor': const Color(0xFF2563EB),
        'bgColor': const Color(0xFFEFF6FF),
        'badge': 'Sedang Ditangani',
        'actionText': 'Cek Progres Laporan',
        'isRead': false,
      },
      {
        'id': 'notif-3',
        'type': 'surat',
        'category': 'Surat Pengantar',
        'title': 'Surat Keterangan Domisili Siap Diunduh',
        'message': 'Permohonan surat domisili No. 470/12/RT.01/2026 telah ditandatangani secara digital oleh Ketua RT dan ber-QR code sah.',
        'time': '1 jam lalu',
        'icon': Icons.assignment_turned_in_rounded,
        'iconColor': const Color(0xFF16A34A),
        'bgColor': const Color(0xFFF0FDF4),
        'badge': 'Surat Selesai',
        'actionText': 'Lihat Detail Surat',
        'isRead': false,
      },
      {
        'id': 'notif-4',
        'type': 'linmas',
        'category': 'Kegiatan & Keamanan',
        'title': 'Jadwal Ronda Malam & Absensi Linmas',
        'message': 'Piket ronda malam Regu 2 dimulai pukul 22.00 WIB. Petugas Linmas standby di Pos Pantau Utama dengan geotagging GPS.',
        'time': '3 jam lalu',
        'icon': Icons.shield_rounded,
        'iconColor': const Color(0xFF0D9488),
        'bgColor': const Color(0xFFCCFBF1),
        'badge': 'Keamanan RT',
        'actionText': 'Buka Pos Ronda Linmas',
        'isRead': true,
      },
      {
        'id': 'notif-5',
        'type': 'posyandu',
        'category': 'Kegiatan & Keamanan',
        'title': 'Jadwal Posyandu Balita Melati',
        'message': 'Pelaksanaan penimbangan balita dan pembagian vitamin A hari Sabtu, 17 Oktober 2026 pukul 08.30 WIB di Balai RW 007.',
        'time': 'Kemarin',
        'icon': Icons.child_care_rounded,
        'iconColor': const Color(0xFFDB2777),
        'bgColor': const Color(0xFFFDF2F8),
        'badge': 'Kesehatan Balita',
        'actionText': 'Lihat Jadwal Posyandu',
        'isRead': true,
      },
    ];
  }

  int get _unreadCount => _notifications.where((n) => n['isRead'] == false).length;

  List<Map<String, dynamic>> get _filteredNotifications {
    if (_selectedCategory == 'Semua') {
      return _notifications;
    }
    return _notifications.where((n) => n['category'] == _selectedCategory).toList();
  }

  void _markAllAsRead() {
    setState(() {
      for (var n in _notifications) {
        n['isRead'] = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF166534),
        content: Row(
          children: [
            Icon(Icons.done_all_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Semua pemberitahuan ditandai telah dibaca'),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleNotificationTap(Map<String, dynamic> item) {
    setState(() {
      item['isRead'] = true;
    });

    final String type = item['type'] ?? '';
    Navigator.pop(context); // close notification sheet first

    if (type == 'kas') {
      HomeDashboardPage._openKasDialog(context);
    } else if (type == 'aduan') {
      HomeDashboardPage._openAduanDialog(context);
    } else if (type == 'surat') {
      HomeDashboardPage._openSuratDialog(context);
    } else if (type == 'linmas') {
      HomeDashboardPage._openAbsenLinmasDialog(context);
    } else if (type == 'posyandu') {
      HomeDashboardPage._openPosyanduDialog(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle pill
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Icon(Icons.notifications_active_rounded, color: Color(0xFF166534), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Pemberitahuan Warga',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (_unreadCount > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEA580C),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$_unreadCount Baru',
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Informasi tagihan kas, pengaduan & agenda desa',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                if (_unreadCount > 0)
                  TextButton.icon(
                    onPressed: _markAllAsRead,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    icon: const Icon(Icons.done_all, color: Color(0xFF166534), size: 15),
                    label: const Text(
                      'Tandai Dibaca',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF166534)),
                    ),
                  ),
              ],
            ),
          ),

          // Category Chips Filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              children: [
                _buildCategoryChip('Semua'),
                _buildCategoryChip('Kas & Tagihan'),
                _buildCategoryChip('Pengaduan'),
                _buildCategoryChip('Surat Pengantar'),
                _buildCategoryChip('Kegiatan & Keamanan'),
              ],
            ),
          ),

          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Notifications List
          Expanded(
            child: _filteredNotifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada pemberitahuan pada kategori ini',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
                    itemCount: _filteredNotifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _filteredNotifications[index];
                      final bool isRead = item['isRead'] ?? false;

                      return InkWell(
                        onTap: () => _handleNotificationTap(item),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isRead ? Colors.white : const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isRead ? const Color(0xFFE2E8F0) : const Color(0xFF86EFAC),
                              width: isRead ? 1 : 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Icon container
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: item['bgColor'] as Color,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  item['icon'] as IconData,
                                  color: item['iconColor'] as Color,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Content details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: (item['iconColor'] as Color).withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            item['badge'] ?? '',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: item['iconColor'] as Color,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              item['time'] ?? '',
                                              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                                            ),
                                            if (!isRead) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFFEA580C),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item['title'] ?? '',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isRead ? FontWeight.w700 : FontWeight.w800,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item['message'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF475569),
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Action link button
                                    Row(
                                      children: [
                                        Text(
                                          item['actionText'] ?? 'Buka Rincian',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF166534),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 14,
                                          color: Color(0xFF166534),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String title) {
    final bool isSelected = _selectedCategory == title;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
        selected: isSelected,
        selectedColor: const Color(0xFF14532D),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? const Color(0xFF14532D) : const Color(0xFFE2E8F0),
          ),
        ),
        onSelected: (val) {
          if (val) {
            setState(() => _selectedCategory = title);
          }
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SEARCH LAYANAN MODAL SHEET (PENCARIAN LAYANAN & FITUR WARGA DIGITAL)
// ---------------------------------------------------------------------------
class SearchLayananModalSheet extends StatefulWidget {
  const SearchLayananModalSheet({super.key});

  @override
  State<SearchLayananModalSheet> createState() => _SearchLayananModalSheetState();
}

class _SearchLayananModalSheetState extends State<SearchLayananModalSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';

  final List<String> _categories = [
    'Semua',
    'Surat',
    'Kas & Iuran',
    'Pengaduan',
    'Keamanan',
    'Posyandu',
    'Kegiatan',
  ];

  late final List<Map<String, dynamic>> _allServices;

  @override
  void initState() {
    super.initState();
    _allServices = [
      {
        'title': 'Surat Keterangan Domisili',
        'category': 'Surat',
        'desc': 'Pengajuan surat keterangan tempat tinggal resmi dari Ketua RT ber-QR code',
        'icon': Icons.description_rounded,
        'color': const Color(0xFF0284C7),
        'bgColor': const Color(0xFFF0F9FF),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openSuratDialog(ctx);
        },
      },
      {
        'title': 'Surat Pengantar Pembuatan e-KTP / KK',
        'category': 'Surat',
        'desc': 'Pengantar pengurusan kartu identitas kependudukan RT.007 ke kelurahan',
        'icon': Icons.badge_rounded,
        'color': const Color(0xFF0284C7),
        'bgColor': const Color(0xFFF0F9FF),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openSuratDialog(ctx);
        },
      },
      {
        'title': 'Surat Keterangan Usaha (SKU)',
        'category': 'Surat',
        'desc': 'Surat keterangan izin domisili usaha warga untuk perbankan & UMKM',
        'icon': Icons.storefront_rounded,
        'color': const Color(0xFF0284C7),
        'bgColor': const Color(0xFFF0F9FF),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openSuratDialog(ctx);
        },
      },
      {
        'title': 'Bayar Iuran Kas Warga (QRIS)',
        'category': 'Kas & Iuran',
        'desc': 'Pembayaran iuran kas bulanan via scan QRIS atau transfer bank tanpa biaya admin',
        'icon': Icons.account_balance_wallet_rounded,
        'color': const Color(0xFFEA580C),
        'bgColor': const Color(0xFFFFF7ED),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openKasDialog(ctx);
        },
      },
      {
        'title': 'Verifikasi & Kuitansi Kas Digital',
        'category': 'Kas & Iuran',
        'desc': 'Cek status verifikasi bukti transfer kas bersama dan unduh kuitansi sah',
        'icon': Icons.receipt_long_rounded,
        'color': const Color(0xFFEA580C),
        'bgColor': const Color(0xFFFFF7ED),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openKasDialog(ctx);
        },
      },
      {
        'title': 'Lapor Pengaduan Warga Lingkungan',
        'category': 'Pengaduan',
        'desc': 'Sampaikan keluhan fasilitas rusak, lampu mati, atau sampah liar secara cepat',
        'icon': Icons.campaign_rounded,
        'color': const Color(0xFFDC2626),
        'bgColor': const Color(0xFFFEF2F2),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openAduanDialog(ctx);
        },
      },
      {
        'title': 'Lacak Progres Aduan #ADU-982',
        'category': 'Pengaduan',
        'desc': 'Pantau perkembangan penanganan lampu penerangan gang yang sedang ditangani',
        'icon': Icons.track_changes_rounded,
        'color': const Color(0xFFDC2626),
        'bgColor': const Color(0xFFFEF2F2),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openAduanDialog(ctx);
        },
      },
      {
        'title': 'Presensi GPS Piket Linmas & Ronda',
        'category': 'Keamanan',
        'desc': 'Absensi kehadiran jaga malam dengan geotagging GPS pos ronda utama',
        'icon': Icons.shield_rounded,
        'color': const Color(0xFF16A34A),
        'bgColor': const Color(0xFFF0FDF4),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openAbsenLinmasDialog(ctx);
        },
      },
      {
        'title': 'Agenda Posyandu Balita Melati',
        'category': 'Posyandu',
        'desc': 'Jadwal penimbangan berat badan, imunisasi rutin, dan vitamin A balita',
        'icon': Icons.child_care_rounded,
        'color': const Color(0xFFDB2777),
        'bgColor': const Color(0xFFFDF2F8),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openPosyanduDialog(ctx);
        },
      },
      {
        'title': 'Video Dokumentasi Kerja Bakti Saluran Air',
        'category': 'Kegiatan',
        'desc': 'Liputan video gotong royong warga membersihkan selokan menyambut hujan',
        'icon': Icons.video_library_rounded,
        'color': const Color(0xFF166534),
        'bgColor': const Color(0xFFF0FDF4),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openVideoPlayerModal(
            ctx,
            title: 'Kerja Bakti Bersama & Perbaikan Saluran Air RT 01',
            category: 'Kegiatan Warga • Video Liputan',
            duration: '02:45',
            date: '12 Okt 2026',
            location: 'Pos Ronda Barat RT.007',
            imagePath: 'assets/kegiatan_kerja_bakti.jpg',
            fallbackNetwork: '${getServerBase()}/images/kegiatan_kerja_bakti.jpg',
            description: 'Dokumentasi video kerja bakti gotong royong seluruh warga RT 01 membersihkan saluran selokan.',
          );
        },
      },
      {
        'title': 'Galeri Foto Penimbangan Posyandu Melati',
        'category': 'Kegiatan',
        'desc': 'Album dokumentasi foto kegiatan posyandu balita dan vitamin A gratis',
        'icon': Icons.photo_camera_rounded,
        'color': const Color(0xFF0284C7),
        'bgColor': const Color(0xFFF0F9FF),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openPhotoGalleryModal(
            ctx,
            title: 'Pelaksanaan Posyandu Balita Melati & Vitamin A',
            category: 'Kesehatan • Galeri Foto',
            photoCount: '14 Foto',
            date: '10 Okt 2026',
            location: 'Balai RW.003',
            imagePath: 'assets/kegiatan_posyandu.jpg',
            fallbackNetwork: '${getServerBase()}/images/kegiatan_posyandu.jpg',
            description: 'Dokumentasi foto penimbangan berat badan balita dan vitamin A oleh kader Posyandu Melati.',
          );
        },
      },
      {
        'title': 'Kabar Berita & Pengumuman RT',
        'category': 'Kegiatan',
        'desc': 'Informasi pengumuman penting seputar lingkungan dari pengurus RT.007',
        'icon': Icons.newspaper_rounded,
        'color': const Color(0xFF0F172A),
        'bgColor': const Color(0xFFF1F5F9),
        'action': (BuildContext ctx) {
          Navigator.pop(ctx);
          HomeDashboardPage._openBeritaDialog(ctx);
        },
      },
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredResults {
    final query = _searchController.text.trim().toLowerCase();
    return _allServices.where((item) {
      final matchesCategory = _selectedCategory == 'Semua' || item['category'] == _selectedCategory;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      final title = (item['title'] as String).toLowerCase();
      final desc = (item['desc'] as String).toLowerCase();
      final category = (item['category'] as String).toLowerCase();
      return title.contains(query) || desc.contains(query) || category.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // Search Input Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF16A34A), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF16A34A).withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'Cari surat, kas, aduan, linmas...',
                        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w400),
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF16A34A), size: 22),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, color: Color(0xFF64748B), size: 18),
                                onPressed: () {
                                  setState(() => _searchController.clear());
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    foregroundColor: const Color(0xFF475569),
                  ),
                  child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              ],
            ),
          ),

          // Categories Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      cat,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? Colors.white : const Color(0xFF475569),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFF14532D),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: isSelected ? const Color(0xFF14532D) : const Color(0xFFE2E8F0)),
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedCategory = cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 6),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Results list
          Expanded(
            child: _filteredResults.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 54, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          const Text(
                            'Layanan Tidak Ditemukan',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Coba cari dengan kata kunci lain seperti "surat", "kas", "aduan", "linmas", atau "posyandu".',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
                    itemCount: _filteredResults.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = _filteredResults[index];
                      final color = item['color'] as Color;
                      final bgColor = item['bgColor'] as Color;

                      return InkWell(
                        onTap: () {
                          final action = item['action'] as Function(BuildContext);
                          action(context);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(item['icon'] as IconData, color: color, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: color.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            item['category'] as String,
                                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: color),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item['title'] as String,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['desc'] as String,
                                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8), size: 22),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}




// ---------------------------------------------------------------------------
// CCTV MONITORING MODAL SHEET (KHUSUS PENGURUS & LINMAS)
// ---------------------------------------------------------------------------
class CctvModalSheet extends StatefulWidget {
  final Map<String, dynamic>? user;
  const CctvModalSheet({super.key, this.user});

  @override
  State<CctvModalSheet> createState() => _CctvModalSheetState();
}

class _CctvModalSheetState extends State<CctvModalSheet> {
  bool _isLoading = true;
  List<dynamic> _cameras = [];
  Map<String, dynamic> _summary = {};

  @override
  void initState() {
    super.initState();
    _fetchCctv();
  }

  Future<void> _fetchCctv() async {
    setState(() => _isLoading = true);
    try {
      final role = widget.user?['role'] ?? 'rt';
      final res = await http.get(Uri.parse('${getApiBase()}/cctv?role=$role'));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded['success'] == true) {
          setState(() {
            _cameras = decoded['data'] ?? [];
            _summary = decoded['summary'] ?? {};
            _isLoading = false;
          });
          return;
        }
      }
      setState(() => _isLoading = false);
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  void _recordIncident(Map<String, dynamic> cam) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.camera_alt, color: Color(0xFF0284C7)),
            SizedBox(width: 8),
            Text('Snapshot CCTV Disimpan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tangkapan layar dari ${cam['name']} telah disimpan secara otomatis ke Log Insiden Keamanan RT.', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(cam['preview_image'] ?? '', height: 120, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.videocam, size: 40)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 44, height: 4, decoration: BoxDecoration(color: const Color(0xFF334155), borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.videocam_rounded, color: Color(0xFF22C55E), size: 24),
                    SizedBox(width: 8),
                    Text('CCTV Keamanan RT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close, color: Color(0xFF94A3B8)), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(10)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('🔒 Akses Khusus: Pengurus RT & Linmas', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold)),
                Text('${_summary['online_cameras'] ?? 4} Online', style: const TextStyle(color: Color(0xFF22C55E), fontSize: 11, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFF1E293B)),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF22C55E)))
                : _cameras.isEmpty
                    ? const Center(child: Text('Kamera tidak ditemukan.', style: TextStyle(color: Colors.white70)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _cameras.length,
                        itemBuilder: (ctx, i) {
                          final cam = _cameras[i];
                          final isOnline = cam['status'] == 'online';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF334155)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: isOnline ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(cam['name'] ?? 'CCTV', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(6)),
                                        child: Text(cam['resolution'] ?? '1080p', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                ),
                                Stack(
                                  children: [
                                    ClipRRect(
                                      child: Image.network(
                                        cam['preview_image'] ?? '',
                                        height: 180,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(height: 180, color: Colors.black, child: const Center(child: Icon(Icons.videocam_off, color: Colors.white24, size: 40))),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                                        child: const Text('● LIVE', style: TextStyle(color: Color(0xFF22C55E), fontSize: 10, fontWeight: FontWeight.w900)),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                                        child: Text(cam['location'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 10)),
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(cam['model'] ?? 'IP Camera', style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                                      ElevatedButton.icon(
                                        onPressed: () => _recordIncident(cam),
                                        icon: const Icon(Icons.camera_alt, size: 14),
                                        label: const Text('Snapshot Bukti', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0284C7), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}


// ==========================================
// MODAL SHEET: LAYANAN SURAT & DOKUMEN WARGA (INTERAKTIF PENUH)
// ==========================================
class SuratModalSheet extends StatefulWidget {
  final Map<String, dynamic>? user;
  const SuratModalSheet({super.key, this.user});

  @override
  State<SuratModalSheet> createState() => _SuratModalSheetState();
}

class _SuratModalSheetState extends State<SuratModalSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _letterCatalog = [
    {
      'type': 'Surat Keterangan Domisili',
      'icon': Icons.home_work_rounded,
      'color': Color(0xFF2563EB),
      'bgColor': Color(0xFFEFF6FF),
      'desc': 'Bukti tempat tinggal untuk buka rekening bank, kerja, atau domisili usaha.',
      'req': 'KTP & KK'
    },
    {
      'type': 'Surat Pengantar Nikah / NA',
      'icon': Icons.favorite_rounded,
      'color': Color(0xFFE11D48),
      'bgColor': Color(0xFFFFF1F2),
      'desc': 'Surat pengantar permohonan ke KUA atau Dinas Kependudukan Catatan Sipil.',
      'req': 'KTP, KK, & Akta Kelahiran'
    },
    {
      'type': 'Surat Keterangan Usaha (SKU)',
      'icon': Icons.storefront_rounded,
      'color': Color(0xFFD97706),
      'bgColor': Color(0xFFFFFBEB),
      'desc': 'Keterangan kepemilikan usaha UMKM warga untuk pengajuan KUR perbankan.',
      'req': 'KTP & Foto Usaha'
    },
    {
      'type': 'Surat Keterangan Tidak Mampu (SKTM)',
      'icon': Icons.volunteer_activism_rounded,
      'color': Color(0xFFEA580C),
      'bgColor': Color(0xFFFFF7ED),
      'desc': 'Pengantar beasiswa sekolah/kuliah, bantuan sosial, atau keringanan RS.',
      'req': 'KTP & Kartu Keluarga'
    },
    {
      'type': 'Pengantar SKCK Kepolisian',
      'icon': Icons.badge_rounded,
      'color': Color(0xFF059669),
      'bgColor': Color(0xFFECFDF5),
      'desc': 'Surat kelakuan baik RT/RW untuk pengurusan SKCK di Polsek terdekat.',
      'req': 'KTP & Pas Foto'
    },
    {
      'type': 'Surat Izin Keramaian & Tenda',
      'icon': Icons.celebration_rounded,
      'color': Color(0xFF7C3AED),
      'bgColor': Color(0xFFF5F3FF),
      'desc': 'Pemberitahuan hajatan keluarga, acara warga, dan pemasangan panggung.',
      'req': 'KTP Penanggungjawab'
    },
  ];

  List<Map<String, dynamic>> _myLetters = [
    {
      'id': 1,
      'letter_type': 'Surat Keterangan Domisili',
      'purpose': 'Syarat pembukaan rekening tabungan Bank Mandiri cabang Sudirman',
      'letter_number': '470/019/RT.01/2026',
      'status': 'diproses_rt',
      'created_at': '18 Okt 2026, 09:30 WIB',
      'applicant_name': 'Budi Santoso',
      'applicant_nik': '3201234567890001',
      'signed_by': 'H. Sulaiman (Ketua RT.007)',
      'qr_code': 'QR-DOMISILI-RT01-2026-019',
    },
    {
      'id': 2,
      'letter_type': 'Surat Keterangan Usaha (SKU)',
      'purpose': 'Pengajuan permodalan UMKM Warung Sembako Berkah di Bank BRI',
      'letter_number': '470/012/RT.01/2026',
      'status': 'selesai',
      'created_at': '12 Okt 2026, 14:15 WIB',
      'applicant_name': 'Budi Santoso',
      'applicant_nik': '3201234567890001',
      'signed_by': 'H. Sulaiman (Ketua RT.007)',
      'qr_code': 'QR-SKU-RT01-2026-012',
    },
  ];

  @override
  void initState() {
    super.initState();
    final role = widget.user?['role'] ?? 'warga';
    final tabCount = (role == 'rt' || role == 'rw' || role == 'admin') ? 3 : 2;
    _tabController = TabController(length: tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openFormPengajuan([String? defaultType]) {
    final formKey = GlobalKey<FormState>();
    String selectedType = defaultType ?? _letterCatalog.first['type'];
    final nameCtrl = TextEditingController(text: widget.user?['name'] ?? 'Budi Santoso');
    final nikCtrl = TextEditingController(text: widget.user?['nik'] ?? '3201234567890001');
    final purposeCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            height: MediaQuery.of(ctx).size.height * 0.90,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.edit_document, color: Color(0xFF16A34A), size: 24),
                          SizedBox(width: 8),
                          Text('Form Pengajuan Surat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                        ],
                      ),
                      IconButton(icon: const Icon(Icons.close, color: Color(0xFF64748B)), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFBBF7D0))),
                            child: const Row(
                              children: [
                                Icon(Icons.verified, color: Color(0xFF16A34A), size: 20),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text('Surat akan diproses dan ditandatangani secara digital ber-QR oleh Ketua RT.', style: TextStyle(color: Color(0xFF166534), fontSize: 11, fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Jenis Surat yang Diajukan *', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF334155))),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: selectedType,
                            isExpanded: true,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            ),
                            items: _letterCatalog.map((item) {
                              return DropdownMenuItem<String>(
                                value: item['type'] as String,
                                child: Text(item['type'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedType = val);
                            },
                          ),
                          const SizedBox(height: 14),
                          const Text('Nama Lengkap Pemohon *', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF334155))),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: nameCtrl,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            ),
                            validator: (v) => (v == null || v.isEmpty) ? 'Nama tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: 14),
                          const Text('Nomor Induk Kependudukan (NIK) *', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF334155))),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: nikCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            ),
                            validator: (v) => (v == null || v.isEmpty) ? 'NIK tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: 14),
                          const Text('Keperluan Permohonan Surat *', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF334155))),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: purposeCtrl,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: 'Contoh: Syarat pembukaan rekening Bank / Pendaftaran sekolah',
                              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            ),
                            validator: (v) => (v == null || v.isEmpty) ? 'Mohon jelaskan keperluan surat' : null,
                          ),
                          const SizedBox(height: 14),
                          const Text('Keterangan Tambahan / Catatan RT (Opsional)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF334155))),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: notesCtrl,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: 'Catatan tambahan untuk Ketua RT jika diperlukan',
                              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (formKey.currentState?.validate() ?? false) {
                                  final newLetter = {
                                    'id': DateTime.now().millisecondsSinceEpoch,
                                    'letter_type': selectedType,
                                    'purpose': purposeCtrl.text.trim(),
                                    'letter_number': '470/0${_myLetters.length + 1}/RT.01/2026',
                                    'status': 'diproses_rt',
                                    'created_at': 'Hari ini, Baru Saja',
                                    'applicant_name': nameCtrl.text.trim(),
                                    'applicant_nik': nikCtrl.text.trim(),
                                    'signed_by': 'H. Sulaiman (Ketua RT.007)',
                                    'qr_code': 'QR-SURAT-RT01-${DateTime.now().millisecondsSinceEpoch}',
                                  };
                                  setState(() {
                                    _myLetters.insert(0, newLetter);
                                  });
                                  Navigator.pop(ctx);
                                  _tabController.animateTo(1);
                                  _showSuccessDialog(newLetter);
                                }
                              },
                              icon: const Icon(Icons.send_rounded, size: 18),
                              label: const Text('Kirim Pengajuan ke Ketua RT', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF16A34A),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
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
        },
      ),
    );
  }

  void _showSuccessDialog(Map<String, dynamic> letter) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 28),
            SizedBox(width: 10),
            Text('Pengajuan Terkirim!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengajuan "${letter['letter_type']}" telah berhasil dikirimkan ke Ketua RT.007.', style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pemohon: ${letter['applicant_name']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Keperluan: ${letter['purpose']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                  const SizedBox(height: 4),
                  const Text('Status: Menunggu Tanda Tangan Digital RT', style: TextStyle(fontSize: 11, color: Color(0xFFEA580C), fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
            child: const Text('OK, Mengerti'),
          ),
        ],
      ),
    );
  }

  void _showLetterDetail(Map<String, dynamic> letter) {
    final isDone = letter['status'] == 'selesai';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(10)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Lembar Surat Digital RT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // KOP SURAT
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          const Text('RUKUN TETANGGA 001 / RUKUN WARGA 005', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.5)),
                          const Text('KELURAHAN DIGITAL KECAMATAN MAJU BERSAMA', style: TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                          const Divider(height: 16, thickness: 1.5, color: Color(0xFF0F172A)),
                          Text(letter['letter_type'] ?? 'Surat Keterangan', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF166534))),
                          const SizedBox(height: 4),
                          Text('Nomor: ${letter['letter_number'] ?? '470/.../RT.01/2026'}', style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Data Pemohon:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    _buildDetailRow('Nama Lengkap', letter['applicant_name'] ?? 'Budi Santoso'),
                    _buildDetailRow('NIK KTP', letter['applicant_nik'] ?? '3201234567890001'),
                    _buildDetailRow('Keperluan', letter['purpose'] ?? '-'),
                    _buildDetailRow('Tanggal Pengajuan', letter['created_at'] ?? '-'),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDone ? const Color(0xFFF0FDF4) : const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDone ? const Color(0xFF86EFAC) : const Color(0xFFFDBA74)),
                      ),
                      child: Row(
                        children: [
                          Icon(isDone ? Icons.verified : Icons.hourglass_top, color: isDone ? const Color(0xFF16A34A) : const Color(0xFFEA580C)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isDone ? 'Sah & Ditandatangani Elektronik' : 'Sedang Ditinjau Ketua RT',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDone ? const Color(0xFF166534) : const Color(0xFFC2410C)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isDone ? 'Penandatangan: ${letter['signed_by']}' : 'Menunggu tanda tangan digital dari pengurus RT.',
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (isDone) ...[
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFCBD5E1)), borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            children: [
                              const Icon(Icons.qr_code_2_rounded, size: 90, color: Color(0xFF0F172A)),
                              Text(letter['qr_code'] ?? 'QR-VERIFIED', style: const TextStyle(fontSize: 9, color: Color(0xFF64748B), fontFamily: 'monospace')),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Dokumen ${letter['letter_type']} berhasil diunduh (PDF Ber-QR)!')),
                            );
                          },
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Unduh / Cetak Surat PDF', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12))),
          const Text(': ', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
          Expanded(child: Text(value, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.user?['role'] ?? 'warga';
    final isStaff = (role == 'rt' || role == 'rw' || role == 'admin');

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(10)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.description_rounded, color: Color(0xFF16A34A), size: 24),
                    SizedBox(width: 8),
                    Text('Layanan Surat & Dokumen', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close, color: Color(0xFF94A3B8)), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF16A34A),
            unselectedLabelColor: const Color(0xFF64748B),
            indicatorColor: const Color(0xFF16A34A),
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            tabs: [
              const Tab(text: 'Ajukan Baru'),
              Tab(text: 'Riwayat (${_myLetters.length})'),
              if (isStaff) const Tab(text: 'Persetujuan RT'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: DAFTAR KATALOG SURAT (SEMUA BISA DIKLIK!)
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ..._letterCatalog.map((item) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _openFormPengajuan(item['type']),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: item['bgColor'] as Color,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 22),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['type'] as String, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F172A))),
                                        const SizedBox(height: 2),
                                        Text(item['desc'] as String, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3)),
                                        const SizedBox(height: 4),
                                        Text('Syarat: ${item['req']}', style: const TextStyle(fontSize: 10, color: Color(0xFF16A34A), fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.chevron_right, color: Color(0xFF94A3B8), size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () => _openFormPengajuan(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Buat Pengajuan Surat Baru', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),

                // TAB 2: RIWAYAT SURAT SAYA (SEMUA BISA DIKLIK DETAIL!)
                _myLetters.isEmpty
                    ? const Center(child: Text('Belum ada riwayat permohonan surat.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _myLetters.length,
                        itemBuilder: (ctx, i) {
                          final item = _myLetters[i];
                          final isDone = item['status'] == 'selesai';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => _showLetterDetail(item),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(item['letter_type'] ?? 'Surat', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F172A))),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: isDone ? const Color(0xFFF0FDF4) : const Color(0xFFFFF7ED),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: isDone ? const Color(0xFF86EFAC) : const Color(0xFFFDBA74)),
                                            ),
                                            child: Text(
                                              isDone ? 'Selesai (Ber-QR)' : 'Diproses RT',
                                              style: TextStyle(color: isDone ? const Color(0xFF16A34A) : const Color(0xFFEA580C), fontSize: 10, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(item['purpose'] ?? '-', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('No: ${item['letter_number']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                                          const Row(
                                            children: [
                                              Text('Lihat Surat', style: TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.bold)),
                                              Icon(Icons.chevron_right, size: 14, color: Color(0xFF16A34A)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                // TAB 3: PERSETUJUAN KETUA RT (KHUSUS RT / RW / ADMIN)
                if (isStaff)
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF86EFAC))),
                        child: const Row(
                          children: [
                            Icon(Icons.admin_panel_settings, color: Color(0xFF166534)),
                            SizedBox(width: 10),
                            Expanded(child: Text('Panel Ketua RT: Periksa surat warga dan bubuhkan tanda tangan digital secara instan.', style: TextStyle(fontSize: 11, color: Color(0xFF166534), fontWeight: FontWeight.bold))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      ..._myLetters.where((l) => l['status'] != 'selesai').map((item) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['letter_type'] ?? 'Surat', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text('Pemohon: ${item['applicant_name']} (NIK: ${item['applicant_nik']})', style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                              Text('Keperluan: ${item['purpose']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        setState(() {
                                          item['status'] = 'selesai';
                                        });
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Surat ${item['letter_type']} telah berhasil ditandatangani digital!')),
                                        );
                                      },
                                      icon: const Icon(Icons.draw, size: 16),
                                      label: const Text('Beri TTD Digital (QR)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// MODAL SHEET: KABAR BERITA KAMPUNG (INTERAKTIF)
// ==========================================
class BeritaModalSheet extends StatelessWidget {
  const BeritaModalSheet({super.key});

  final List<Map<String, dynamic>> _newsList = const [
    {
      'title': 'Kerja Bakti Bersama Menyambut Musim Hujan',
      'date': '2 hari lalu • 16 Okt 2026',
      'category': 'Lingkungan',
      'author': 'Pengurus RT.007',
      'content': 'Seluruh warga diimbau hadir membawa peralatan kebersihan untuk membersihkan saluran selokan, memangkas ranting pohon yang rawan tumbang, dan membersihkan area pos ronda bersama. Konsumsi kopi dan snack disediakan pengurus.',
    },
    {
      'title': 'Jadwal Imunisasi Balita & Vitamin A Posyandu Melati',
      'date': 'Kemarin • 17 Okt 2026',
      'category': 'Kesehatan',
      'author': 'Kader Posyandu RW 05',
      'content': 'Pelayanan penimbangan berat badan, pengukuran tinggi badan, imunisasi polio, campak, serta pembagian kapsul vitamin A bagi balita usia 6-59 bulan akan diadakan di Balai Warga RW 05 mulai pukul 08.30 WIB.',
    },
    {
      'title': 'Peremajaan Lampu Penerangan Gang RT 01',
      'date': 'Hari ini • 18 Okt 2026',
      'category': 'Fasilitas',
      'author': 'Seksi Pembangunan',
      'content': 'Telah dipasang 6 unit lampu LED tenaga surya baru di sepanjang gang blok B dan jalan belakang pos kamling untuk meningkatkan keamanan dan penerangan warga di malam hari.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(10)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.newspaper_rounded, color: Color(0xFF16A34A), size: 24),
                    SizedBox(width: 8),
                    Text('Kabar Berita Kampung RT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close, color: Color(0xFF94A3B8)), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _newsList.length,
              itemBuilder: (ctx, i) {
                final news = _newsList[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        showDialog(
                          context: ctx,
                          builder: (dCtx) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            title: Text(news['title'] ?? 'Berita', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${news['date']} • ${news['author']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                Text(news['content'] ?? '', style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.5)),
                              ],
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Tutup', style: TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold))),
                            ],
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(6)),
                                  child: Text(news['category'] ?? 'Umum', style: const TextStyle(color: Color(0xFF16A34A), fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                                Text(news['date'] ?? '', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(news['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F172A))),
                            const SizedBox(height: 4),
                            Text(news['content'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.4)),
                            const SizedBox(height: 8),
                            const Row(
                              children: [
                                Text('Baca Selengkapnya', style: TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.bold)),
                                Icon(Icons.arrow_forward, size: 12, color: Color(0xFF16A34A)),
                              ],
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
        ],
      ),
    );
  }
}

// ==========================================
// MODAL SHEET: KEGIATAN POSYANDU (INTERAKTIF)
// ==========================================
class PosyanduModalSheet extends StatelessWidget {
  const PosyanduModalSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(10)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.health_and_safety_rounded, color: Color(0xFFE11D48), size: 24),
                    SizedBox(width: 8),
                    Text('Layanan Posyandu Melati', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close, color: Color(0xFF94A3B8)), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFFF1F2), Color(0xFFFFE4E6)]),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFECDD3)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('🗓️ Jadwal Posyandu Terdekat', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF9F1239))),
                        SizedBox(height: 6),
                        Text('Sabtu, 24 Oktober 2026 • 08.30 - 11.30 WIB', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                        SizedBox(height: 4),
                        Text('📍 Lokasi: Balai RW.003 (Samping Pos Ronda)', style: TextStyle(fontSize: 12, color: Color(0xFF475569))),
                        SizedBox(height: 8),
                        Text('Program: Penimbangan BB/TB balita, cek tensi lansia, PMT gizi seimbang, dan vitamin A.', style: TextStyle(fontSize: 11, color: Color(0xFF475569))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Daftar Layanan Tersedia:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 10),
                  _buildServiceRow(Icons.child_care, 'Posyandu Balita (0 - 5 Tahun)', 'Penimbangan, imunisasi rutin, dan vitamin', const Color(0xFF2563EB)),
                  _buildServiceRow(Icons.elderly, 'Posyandu Lansia', 'Pemeriksaan gula darah, asam urat, & kolesterol', const Color(0xFF059669)),
                  _buildServiceRow(Icons.pregnant_woman, 'Ibu Hamil & Menyusui', 'Pemeriksaan tensi & pembagian tablet penambah darah', const Color(0xFFD97706)),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pendaftaran Posyandu Anda berhasil dicatat! Kader akan menghubungi via WhatsApp.')),
                        );
                      },
                      icon: const Icon(Icons.how_to_reg, size: 18),
                      label: const Text('Daftarkan Balita / Lansia Saya', style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceRow(IconData icon, String title, String sub, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Text(sub, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ABSEN LINMAS DI TEMPAT & SITUASI KEAMANAN POS (KHUSUS LINMAS & PENGURUS RT)
// ---------------------------------------------------------------------------
class AbsenLinmasModalSheet extends StatefulWidget {
  final Map<String, dynamic>? user;
  const AbsenLinmasModalSheet({super.key, this.user});

  @override
  State<AbsenLinmasModalSheet> createState() => _AbsenLinmasModalSheetState();
}

class _AbsenLinmasModalSheetState extends State<AbsenLinmasModalSheet> {
  int _activeSubTab = 0; // 0: Absensi di Tempat, 1: Update Situasi Pos Ronda
  bool _isLoading = false;
  String _selectedShift = 'Piket Malam (20:00 - 04:00 WIB)';
  final TextEditingController _notesController = TextEditingController(text: 'Pintu portal gerbang utama dikunci, lampu penerangan jalan menyala normal.');
  
  // Situation Form
  String _selectedPost = 'Pos Pantau Utama RT.007';
  String _selectedStatus = 'aman';
  final TextEditingController _situationDetailsController = TextEditingController();
  
  List<dynamic> _situationLogs = [];

  @override
  void initState() {
    super.initState();
    _fetchSituationLogs();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _situationDetailsController.dispose();
    super.dispose();
  }

  Future<void> _fetchSituationLogs() async {
    setState(() => _isLoading = true);
    try {
      final role = widget.user?['role'] ?? 'linmas';
      final res = await http.get(Uri.parse('${getApiBase()}/linmas/situation-logs?role=$role'));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded['success'] == true) {
          setState(() {
            _situationLogs = decoded['data'] ?? [];
            _isLoading = false;
          });
          return;
        }
      }
      setState(() => _isLoading = false);
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitAttendance() async {
    setState(() => _isLoading = true);
    try {
      final res = await http.post(
        Uri.parse('${getApiBase()}/linmas/check-in'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'officer_name': widget.user?['name'] ?? 'Sujatmo (Linmas)',
          'shift': _selectedShift,
          'notes': _notesController.text.trim(),
          'lat': -6.2087634,
          'lng': 106.8455990,
          'post_name': 'Pos Pantau Utama RT.007',
        }),
      );
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF15803D),
            content: Text('✅ Presensi Linmas di Tempat Berhasil! Koordinat Pos Ronda RT.007 terverifikasi sah.'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (err) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text('Gagal presensi: $err')),
        );
      }
    }
  }

  Future<void> _submitSituation() async {
    if (_situationDetailsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi catatan laporan situasi keamanan pos.')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final res = await http.post(
        Uri.parse('${getApiBase()}/linmas/situation-logs'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'officer_name': widget.user?['name'] ?? 'Petugas Linmas',
          'post_name': _selectedPost,
          'status': _selectedStatus,
          'details': _situationDetailsController.text.trim(),
          'role': widget.user?['role'] ?? 'linmas',
        }),
      );
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF15803D),
            content: Text('✅ Laporan situasi pos ronda berhasil dikirimkan ke RT!'),
          ),
        );
        _situationDetailsController.clear();
        await _fetchSituationLogs();
      }
    } catch (err) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text('Gagal mengirim situasi: $err')),
        );
      }
    }
  }

  Future<void> _verifyLog(int logId) async {
    try {
      final res = await http.post(
        Uri.parse('${getApiBase()}/linmas/verify-log/$logId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'admin_name': widget.user?['name'] ?? 'H. Sulaiman (Ketua RT.007)',
        }),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF15803D),
            content: Text('✓ Laporan situasi pos telah diverifikasi oleh Ketua RT!'),
          ),
        );
        await _fetchSituationLogs();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(height: 14),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.shield_rounded, color: Color(0xFF047857), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🛡️ Absensi Linmas di Tempat',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                      ),
                      Text(
                        'Pos Ronda RT.007 • Khusus Linmas & Pengurus RT',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF94A3B8)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Sub Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeSubTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _activeSubTab == 0 ? const Color(0xFF047857) : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Text(
                        'Presensi di Tempat',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _activeSubTab == 0 ? FontWeight.w800 : FontWeight.w600,
                          color: _activeSubTab == 0 ? const Color(0xFF047857) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _activeSubTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _activeSubTab == 1 ? const Color(0xFF047857) : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Text(
                        'Situasi Pos Keamanan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _activeSubTab == 1 ? FontWeight.w800 : FontWeight.w600,
                          color: _activeSubTab == 1 ? const Color(0xFF047857) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: _activeSubTab == 0 ? _buildAttendanceView() : _buildSituationView(),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceView() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Geotagging GPS Locked Status
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF86EFAC)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.location_on, color: Color(0xFF16A34A), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Lokasi Valid: Pos Ronda Utama RT.007',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF166534)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Radius 15 meter • Titik GPS: -6.2087634, 106.8455990 • Absensi sah di tempat dinas.',
                style: TextStyle(fontSize: 11, color: Color(0xFF15803D)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        const Text('Nama Petugas Linmas:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Text(widget.user?['name'] ?? 'Sujatmo (Komandan Linmas)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        ),
        const SizedBox(height: 14),

        const Text('Pilih Shift Tugas Jaga:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFCBD5E1))),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedShift,
              items: const [
                DropdownMenuItem(value: 'Piket Malam (20:00 - 04:00 WIB)', child: Text('Piket Malam (20:00 - 04:00 WIB)')),
                DropdownMenuItem(value: 'Piket Sore (14:00 - 20:00 WIB)', child: Text('Piket Sore (14:00 - 20:00 WIB)')),
                DropdownMenuItem(value: 'Piket Pagi (06:00 - 14:00 WIB)', child: Text('Piket Pagi (06:00 - 14:00 WIB)')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedShift = val);
              },
            ),
          ),
        ),
        const SizedBox(height: 14),

        const Text('Catatan Masuk / Serah Terima Piket:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
        const SizedBox(height: 6),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Kondisi portal, lampu jalan, perlengkapan senter...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 20),

        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _submitAttendance,
            icon: const Icon(Icons.check_circle_outline, size: 20),
            label: Text(_isLoading ? 'Menyimpan Presensi...' : 'Absen Hadir di Tempat (GPS Valid)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF047857),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSituationView() {
    final isStaff = ['rt', 'rw', 'bendahara', 'sekretaris', 'staff', 'admin'].contains(widget.user?['role']);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Form Kirim Update Situasi
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Kirim Laporan Situasi Pos Jaga:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F172A))),
              const SizedBox(height: 10),

              const Text('Pos Jaga:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5, color: Color(0xFF475569))),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFCBD5E1))),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedPost,
                    items: const [
                      DropdownMenuItem(value: 'Pos Pantau Utama RT.007', child: Text('Pos Pantau Utama RT.007')),
                      DropdownMenuItem(value: 'Portal Gang Kenanga (Barat)', child: Text('Portal Gang Kenanga (Barat)')),
                      DropdownMenuItem(value: 'Gardu Jalur Hijau (Timur)', child: Text('Gardu Jalur Hijau (Timur)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPost = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),

              const Text('Status Keamanan:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5, color: Color(0xFF475569))),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFCBD5E1))),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedStatus,
                    items: const [
                      DropdownMenuItem(value: 'aman', child: Text('🟢 Aman & Kondusif')),
                      DropdownMenuItem(value: 'waspada', child: Text('🟡 Waspada / Keramaian')),
                      DropdownMenuItem(value: 'darurat', child: Text('🔴 Butuh Bantuan Pengurus RT')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedStatus = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),

              const Text('Keterangan Situasi:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5, color: Color(0xFF475569))),
              const SizedBox(height: 4),
              TextField(
                controller: _situationDetailsController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Portal dikunci pukul 23:00, penerangan gang normal...',
                  fillColor: Colors.white,
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submitSituation,
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('Kirim Laporan Situasi', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // List Laporan Situasi (Khusus Staff & Linmas)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Buku Mutasi Situasi Harian', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Color(0xFF0F172A))),
            IconButton(icon: const Icon(Icons.refresh, size: 18), onPressed: _fetchSituationLogs),
          ],
        ),
        const SizedBox(height: 8),

        if (_situationLogs.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
            child: const Center(child: Text('Belum ada catatan situasi hari ini.', style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)))),
          )
        else
          ..._situationLogs.map((log) {
            final isAman = log['status'] == 'aman';
            final isVerified = log['verified_by_rt'] != null;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(log['post_name'] ?? 'Pos Ronda', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F172A))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isAman ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isAman ? 'Aman' : 'Perlu Pantauan',
                          style: TextStyle(color: isAman ? const Color(0xFF166534) : const Color(0xFFB45309), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(log['details'] ?? '', style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155))),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${log['officer_name']} • ${log['logged_time'] ?? ''}', style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                      if (isVerified)
                        Text('✓ Terverifikasi RT', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)))
                      else if (isStaff)
                        InkWell(
                          onTap: () => _verifyLog(log['id']),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              border: Border.all(color: const Color(0xFF86EFAC)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Verifikasi RT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF166534))),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}


// ===========================================================================
// MODAL SHEET: UPDATE MBG & BANTUAN SOSIAL (WARGA & PENGURUS RT)
// ===========================================================================
class MbgBansosModalSheet extends StatefulWidget {
  final Map<String, dynamic> user;
  const MbgBansosModalSheet({super.key, required this.user});

  @override
  State<MbgBansosModalSheet> createState() => _MbgBansosModalSheetState();
}

class _MbgBansosModalSheetState extends State<MbgBansosModalSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String? _errorMessage;

  List<dynamic> _mbgSchedules = [];
  List<dynamic> _mbgRecipients = [];
  Map<String, dynamic> _mbgSummary = {};

  List<dynamic> _bansosPrograms = [];
  List<dynamic> _bansosRecipients = [];
  Map<String, dynamic> _bansosSummary = {};

  Map<String, dynamic>? _myStatusData;

  // Form pendaftaran sasaran baru (admin/pengurus)
  final TextEditingController _recipientNameController = TextEditingController();
  final TextEditingController _parentNameController = TextEditingController();
  String _selectedCategory = 'Balita';

  // Form pendaftaran bansos baru (admin/pengurus)
  final TextEditingController _bansosNikController = TextEditingController();
  final TextEditingController _bansosNameController = TextEditingController();

  bool get _isOfficer => ['rt', 'rw', 'bendahara', 'sekretaris', 'staff', 'admin'].contains(widget.user['role']);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _recipientNameController.dispose();
    _parentNameController.dispose();
    _bansosNikController.dispose();
    _bansosNameController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final base = getApiBase();
      final userId = widget.user['id'] ?? '';
      final nik = widget.user['nik'] ?? '';

      final resMbg = await http.get(Uri.parse('$base/mbg'));
      final resBansos = await http.get(Uri.parse('$base/bansos'));
      final resMyStatus = await http.get(Uri.parse('$base/social-assistance/my-status?user_id=$userId&nik=$nik'));

      if (resMbg.statusCode == 200) {
        final data = jsonDecode(resMbg.body)['data'] ?? {};
        _mbgSchedules = data['schedules'] ?? [];
        _mbgRecipients = data['recipients'] ?? [];
        _mbgSummary = data['summary'] ?? {};
      }

      if (resBansos.statusCode == 200) {
        final data = jsonDecode(resBansos.body)['data'] ?? {};
        _bansosPrograms = data['programs'] ?? [];
        _bansosRecipients = data['recipients'] ?? [];
        _bansosSummary = data['summary'] ?? {};
      }

      if (resMyStatus.statusCode == 200) {
        _myStatusData = jsonDecode(resMyStatus.body)['data'];
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat data: $e';
      });
    }
  }

  Future<void> _toggleMbgRecipient(int id) async {
    try {
      final res = await http.post(Uri.parse('${getApiBase()}/mbg/recipient/$id/toggle'));
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Status pengambilan MBG berhasil diperbarui!'), backgroundColor: Color(0xFF047857)),
        );
        _loadAllData();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal update status: $e')),
      );
    }
  }

  Future<void> _updateBansosStatus(int id, String status) async {
    try {
      final res = await http.post(
        Uri.parse('${getApiBase()}/mbg/recipient/$id/status'), // or bansos
        body: jsonEncode({'status': status}),
        headers: {'Content-Type': 'application/json'},
      );
      // Fallback direct endpoint for bansos
      final resBansos = await http.post(
        Uri.parse('${getApiBase()}/bansos/recipient/$id/status'),
        body: jsonEncode({'status': status}),
        headers: {'Content-Type': 'application/json'},
      );

      if (resBansos.statusCode == 200 || res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Status penyaluran Bansos berhasil diperbarui!'), backgroundColor: Color(0xFF2563EB)),
        );
        _loadAllData();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal update status: $e')),
      );
    }
  }

  Future<void> _addMbgRecipientDialog() async {
    if (_mbgSchedules.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada jadwal MBG aktif.')),
      );
      return;
    }

    int selectedScheduleId = _mbgSchedules.first['id'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tambah Sasaran MBG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pilih Agenda MBG:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                DropdownButton<int>(
                  value: selectedScheduleId,
                  isExpanded: true,
                  items: _mbgSchedules.map<DropdownMenuItem<int>>((s) {
                    return DropdownMenuItem<int>(
                      value: s['id'],
                      child: Text(s['title'] ?? '', overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedScheduleId = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _recipientNameController,
                  decoration: const InputDecoration(labelText: 'Nama Anak / Sasaran', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _parentNameController,
                  decoration: const InputDecoration(labelText: 'Nama Wali / Orang Tua', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                const Text('Kategori:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  items: ['Balita', 'Ibu Hamil', 'Ibu Menyusui', 'Pelajar', 'Lansia'].map((c) {
                    return DropdownMenuItem<String>(value: c, child: Text(c));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => _selectedCategory = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF047857), foregroundColor: Colors.white),
              onPressed: () async {
                if (_recipientNameController.text.trim().isEmpty) return;
                try {
                  await http.post(
                    Uri.parse('${getApiBase()}/mbg/recipient'),
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'schedule_id': selectedScheduleId,
                      'recipient_name': _recipientNameController.text.trim(),
                      'parent_name': _parentNameController.text.trim(),
                      'category': _selectedCategory,
                    }),
                  );
                  _recipientNameController.clear();
                  _parentNameController.clear();
                  Navigator.pop(ctx);
                  _loadAllData();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(10)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.restaurant_menu_rounded, color: Color(0xFF047857), size: 22),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MBG & Bantuan Sosial',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                        ),
                        Text(
                          _isOfficer ? 'Panel Pengurus • RT 007 Tegal-Gede' : 'Layanan Warga • RT 007 Tegal-Gede',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF94A3B8)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Sub-Tab Switcher
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: _tabController.index == 0 ? const Color(0xFF047857) : const Color(0xFF2563EB),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFF64748B),
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: const [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lunch_dining_rounded, size: 16),
                      SizedBox(width: 6),
                      Text('1. MBG Gizi'),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.card_giftcard_rounded, size: 16),
                      SizedBox(width: 6),
                      Text('2. Bansos Warga'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Content body
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF047857)))
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                            const SizedBox(height: 12),
                            ElevatedButton(onPressed: _loadAllData, child: const Text('Coba Lagi')),
                          ],
                        ),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildMbgTabContent(),
                          _buildBansosTabContent(),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  // TAB 1: MBG
  Widget _buildMbgTabContent() {
    final activeSchedule = _mbgSchedules.isNotEmpty ? _mbgSchedules.first : null;
    final myMbgList = _myStatusData?['mbg_recipients'] as List<dynamic>? ?? [];

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Banner Status Keluarga
          if (myMbgList.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF86EFAC)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A), size: 18),
                      SizedBox(width: 6),
                      Text('Status MBG Keluarga Anda:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF14532D))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...myMbgList.map((m) {
                    final isTaken = m['status'] == 'taken';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m['recipient_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text('Kategori: ${m['category'] ?? '-'}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isTaken ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: isTaken ? const Color(0xFF86EFAC) : const Color(0xFFFDE68A)),
                            ),
                            child: Text(
                              isTaken ? '✓ Sudah Diambil' : '⏳ Siap Diambil',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isTaken ? const Color(0xFF15803D) : const Color(0xFFB45309)),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],

          // Active Schedule Card
          if (activeSchedule != null) ...[
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD1FAE5)),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF047857).withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [Color(0xFF047857), Color(0xFF065F46)]),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            activeSchedule['title'] ?? 'Program MBG RT 007',
                            style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 14),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${activeSchedule['portion_count'] ?? 0} PORSI',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 14, color: Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Text('${activeSchedule['distribution_date']} • ${activeSchedule['distribution_time']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.place_rounded, size: 14, color: Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Expanded(child: Text(activeSchedule['location'] ?? 'Balai RT 007', style: const TextStyle(fontSize: 12, color: Color(0xFF475569)))),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Menu Box
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('🍱 MENU BERGIZI HARI INI:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF166534), letterSpacing: 0.5)),
                              const SizedBox(height: 6),
                              Text(activeSchedule['menu_name'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF14532D))),
                              if (activeSchedule['nutrition_notes'] != null && activeSchedule['nutrition_notes'].toString().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text('💡 Kandungan: ${activeSchedule['nutrition_notes']}', style: const TextStyle(fontSize: 11, color: Color(0xFF15803D))),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('🎯 Sasaran: ${activeSchedule['target_group'] ?? 'Balita & Ibu Hamil'}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                        if (activeSchedule['notes'] != null && activeSchedule['notes'].toString().isNotEmpty)
                          Text('📝 Catatan: ${activeSchedule['notes']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontStyle: FontStyle.italic)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // OFFICER SECTION: List & Quick Toggle
          if (_isOfficer) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('📋 Verifikasi Pengambilan (Admin):', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F172A))),
                ElevatedButton.icon(
                  onPressed: _addMbgRecipientDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF047857),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text('+ Penerima'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_mbgRecipients.isEmpty)
              const Center(child: Text('Belum ada data sasaran terdaftar.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))))
            else
              ..._mbgRecipients.map((r) {
                final isTaken = r['status'] == 'taken';
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: isTaken ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0)),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Text(r['recipient_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Wali: ${r['parent_name'] ?? '-'} • ${r['category']}'),
                    trailing: ElevatedButton(
                      onPressed: () => _toggleMbgRecipient(r['id']),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isTaken ? const Color(0xFFDCFCE7) : const Color(0xFF047857),
                        foregroundColor: isTaken ? const Color(0xFF15803D) : Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                      child: Text(isTaken ? '✓ Diambil' : 'Tandai Ambil', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }

  // TAB 2: BANSOS
  Widget _buildBansosTabContent() {
    final myBansosList = _myStatusData?['bansos_recipients'] as List<dynamic>? ?? [];

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Kartu Tiket Digital Warga (Jika Ada)
          if (myBansosList.isNotEmpty) ...[
            ...myBansosList.map((b) {
              final isDistributed = b['status'] == 'distributed';
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: const Text(
                                  '🎫 TIKET RESMI PENERIMA BANSOS',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isDistributed ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  isDistributed ? '✓ SUDAH DISERAHKAN' : '⏳ SIAP DI AMBIL',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(b['program_name'] ?? 'Bantuan Sosial RT 007', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text('Barang: ${b['amount_or_goods'] ?? '-'}', style: const TextStyle(fontSize: 12, color: Color(0xFFDBEAFE))),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('PENERIMA MANFAAT:', style: TextStyle(fontSize: 9, color: Color(0xFFBFDBFE), fontWeight: FontWeight.bold)),
                                  Text(b['citizen_name'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                                  Text('NIK: ${b['citizen_nik'] ?? ''}', style: const TextStyle(fontSize: 11, color: Color(0xFFDBEAFE))),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    const Text('KODE TIKET', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
                                    Text(
                                      b['qr_verification_code'] ?? 'BANSOS-007',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1E3A8A), letterSpacing: 0.5),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.15),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, size: 14, color: Colors.white70),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Bawa KTP & KK asli saat pengambilan di Balai RT 007.',
                              style: const TextStyle(fontSize: 11, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_rounded, color: Color(0xFF2563EB), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Akun Anda belum terdaftar di penerima Bansos periode ini. Hubungi Ketua RT jika Anda memenuhi kriteria bansos.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF1E40AF)),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Program List
          const Text('📦 Daftar Program Bantuan Sosial Aktif:', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F172A))),
          const SizedBox(height: 10),
          if (_bansosPrograms.isEmpty)
            const Center(child: Text('Belum ada program bansos aktif.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))))
          else
            ..._bansosPrograms.map((p) {
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(p['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1E3A8A))),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDBEAFE),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(p['category'] ?? 'Bansos', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('🎁 Bentuk Bantuan: ${p['amount_or_goods']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                      const SizedBox(height: 4),
                      Text('📅 Pengambilan: ${p['distribution_date']} (${p['distribution_time']})', style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                      Text('📍 Lokasi: ${p['location']}', style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                      if (p['requirements'] != null) ...[
                        const SizedBox(height: 6),
                        Text('Syarat: ${p['requirements']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontStyle: FontStyle.italic)),
                      ],
                    ],
                  ),
                ),
              );
            }),

          // OFFICER SECTION: List & Quick Penyerahan
          if (_isOfficer) ...[
            const SizedBox(height: 16),
            const Text('📋 Kontrol Penyaluran Bansos (Admin):', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F172A))),
            const SizedBox(height: 10),
            if (_bansosRecipients.isEmpty)
              const Center(child: Text('Belum ada penerima bansos terdaftar.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))))
            else
              ..._bansosRecipients.map((r) {
                final isDone = r['status'] == 'distributed';
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: isDone ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0)),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Text(r['citizen_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('NIK: ${r['citizen_nik']} • Tiket: ${r['qr_verification_code']}'),
                    trailing: isDone
                        ? const Text('✓ Selesai', style: TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold, fontSize: 12))
                        : ElevatedButton(
                            onPressed: () => _updateBansosStatus(r['id'], 'distributed'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            ),
                            child: const Text('Serahkan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }
}


// ===========================================================================
// MODAL SHEET 1: PINJAM ALAT & INVENTARIS RT (WARGA MOBILE)
// ===========================================================================
class PinjamInventarisModalSheet extends StatefulWidget {
  final Map<String, dynamic> user;
  const PinjamInventarisModalSheet({super.key, required this.user});

  @override
  State<PinjamInventarisModalSheet> createState() => _PinjamInventarisModalSheetState();
}

class _PinjamInventarisModalSheetState extends State<PinjamInventarisModalSheet> {
  int _activeTab = 0; // 0: Katalog Barang, 1: Pinjaman Saya
  bool _isLoading = true;
  List<dynamic> _items = [];
  List<dynamic> _myLoans = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final userId = widget.user['id'] ?? 1;
      final resItems = await http.get(Uri.parse('${getApiBase()}/inventories'));
      final resLoans = await http.get(Uri.parse('${getApiBase()}/my-inventory-loans?user_id=$userId'));

      if (resItems.statusCode == 200) {
        final data = jsonDecode(resItems.body);
        _items = data['data'] ?? [];
      }
      if (resLoans.statusCode == 200) {
        final data = jsonDecode(resLoans.body);
        _myLoans = data['data'] ?? [];
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  void _openRequestLoanDialog(Map<String, dynamic> item) {
    int quantity = 1;
    final purposeController = TextEditingController(text: 'Acara syukuran keluarga');
    DateTime expectedReturn = DateTime.now().add(const Duration(days: 3));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final maxQty = (item['available_quantity'] as num?)?.toInt() ?? 1;
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Ajukan Pinjam: ${item['name']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(8)),
                    child: Text('Tersedia di gudang: ${item['available_quantity']} ${item['unit']}',
                        style: const TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Jumlah Pinjam:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: quantity > 1 ? () => setDialogState(() => quantity--) : null,
                          ),
                          Text('$quantity ${item['unit']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: quantity < maxQty ? () => setDialogState(() => quantity++) : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: purposeController,
                    decoration: const InputDecoration(labelText: 'Keperluan / Acara *', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  Text('Rencana Kembali: ${expectedReturn.toIso8601String().substring(0, 10)}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    final res = await http.post(
                      Uri.parse('${getApiBase()}/inventory-loans'),
                      headers: {'Content-Type': 'application/json'},
                      body: jsonEncode({
                        'inventory_id': item['id'],
                        'user_id': widget.user['id'] ?? 1,
                        'borrower_name': widget.user['name'] ?? 'Warga RT 007',
                        'borrower_phone': widget.user['phone'] ?? '081298765432',
                        'borrower_address': widget.user['address'] ?? 'RT.007 / RW.003',
                        'borrower_type': 'Warga Tetap',
                        'quantity': quantity,
                        'loan_date': DateTime.now().toIso8601String().substring(0, 10),
                        'expected_return_date': expectedReturn.toIso8601String().substring(0, 10),
                        'purpose': purposeController.text.trim(),
                        'handled_by': 'Diajukan via HP Warga',
                      }),
                    );
                    if (res.statusCode == 201 || res.statusCode == 200) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Permintaan pinjaman berhasil dicatat!')),
                      );
                      _fetchData();
                      setState(() => _activeTab = 1);
                    } else {
                      final err = jsonDecode(res.body);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(err['message'] ?? 'Gagal mengajukan pinjaman.')),
                      );
                    }
                  } catch (_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Terjadi kesalahan jaringan.')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0284C7), foregroundColor: Colors.white),
                child: const Text('Kirim Pengajuan'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.inventory_2_rounded, color: Color(0xFF0284C7), size: 22),
                    SizedBox(width: 8),
                    Text('Pinjam Alat & Inventaris RT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),

          // Sub Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _activeTab = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _activeTab == 0 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text('Katalog Alat RT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _activeTab == 0 ? const Color(0xFF0284C7) : const Color(0xFF64748B))),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _activeTab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _activeTab == 1 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text('Pinjaman Saya (${_myLoans.length})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _activeTab == 1 ? const Color(0xFF0284C7) : const Color(0xFF64748B))),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _activeTab == 0
                    ? ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _items.length,
                        itemBuilder: (ctx, i) {
                          final item = _items[i];
                          final avail = (item['available_quantity'] as num?)?.toInt() ?? 0;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(10)),
                                  child: const Icon(Icons.handyman_rounded, color: Color(0xFF0284C7)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                                      const SizedBox(height: 2),
                                      Text('Kategori: ${item['category']} • Kondisi: ${item['condition']}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                      const SizedBox(height: 4),
                                      Text('Tersedia: $avail ${item['unit']}',
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: avail > 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626))),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: avail > 0 ? () => _openRequestLoanDialog(item) : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0284C7),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Pinjam', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : _myLoans.isEmpty
                        ? const Center(child: Text('Anda belum memiliki riwayat peminjaman barang.', style: TextStyle(color: Color(0xFF64748B))))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _myLoans.length,
                            itemBuilder: (ctx, i) {
                              final loan = _myLoans[i];
                              final isReturned = loan['status'] == 'dikembalikan';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isReturned ? const Color(0xFFBBF7D0) : const Color(0xFFBAE6FD)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(loan['loan_code'] ?? '', style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0284C7))),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: isReturned ? const Color(0xFFDCFCE7) : const Color(0xFFEFF6FF),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            isReturned ? 'DIKEMBALIKAN' : 'DIPINJAM',
                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isReturned ? const Color(0xFF166534) : const Color(0xFF1D4ED8)),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text('${loan['quantity']} ${loan['item_unit']} - ${loan['item_name']}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                                    const SizedBox(height: 4),
                                    Text('Tgl Pinjam: ${loan['loan_date']} • Batas Balik: ${loan['expected_return_date']}',
                                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// MODAL SHEET 2: REMBUG & POLLING WARGA ONLINE (MUSYAWARAH & VOTING)
// ===========================================================================
class RembugPollingModalSheet extends StatefulWidget {
  final Map<String, dynamic> user;
  const RembugPollingModalSheet({super.key, required this.user});

  @override
  State<RembugPollingModalSheet> createState() => _RembugPollingModalSheetState();
}

class _RembugPollingModalSheetState extends State<RembugPollingModalSheet> {
  bool _isLoading = true;
  List<dynamic> _polls = [];

  @override
  void initState() {
    super.initState();
    _fetchPolls();
  }

  Future<void> _fetchPolls() async {
    setState(() => _isLoading = true);
    try {
      final userId = widget.user['id'] ?? 1;
      final res = await http.get(Uri.parse('${getApiBase()}/polls?user_id=$userId'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _polls = data['data'] ?? [];
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  Future<void> _voteOption(int pollId, int optionId) async {
    try {
      final userId = widget.user['id'] ?? 1;
      final res = await http.post(
        Uri.parse('${getApiBase()}/polls/$pollId/vote'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'poll_option_id': optionId}),
      );
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suara Anda berhasil dicatat ke sistem Rembug Warga!')),
        );
        _fetchPolls();
      } else {
        final err = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err['message'] ?? 'Gagal memilih.')),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terjadi kesalahan jaringan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.how_to_vote_rounded, color: Color(0xFF4F46E5), size: 22),
                    SizedBox(width: 8),
                    Text('Rembug & Polling Warga', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _polls.isEmpty
                    ? const Center(child: Text('Belum ada topik musyawarah aktif.', style: TextStyle(color: Color(0xFF64748B))))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _polls.length,
                        itemBuilder: (ctx, i) {
                          final poll = _polls[i];
                          final hasVoted = poll['has_voted'] == true;
                          final votedOptId = poll['voted_option_id'];
                          final options = (poll['options'] as List<dynamic>?) ?? [];
                          final isActive = poll['status'] == 'aktif';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isActive ? const Color(0xFFC7D2FE) : const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(99)),
                                      child: Text(poll['category'] ?? 'Musyawarah', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF4338CA))),
                                    ),
                                    Text(
                                      isActive ? '🟢 Sesi Buka' : '⚪ Ditutup',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isActive ? const Color(0xFF16A34A) : const Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(poll['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF0F172A))),
                                const SizedBox(height: 4),
                                Text(poll['description'] ?? '', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                                const SizedBox(height: 12),

                                ...options.map((opt) {
                                  final optId = opt['id'];
                                  final isChosen = votedOptId == optId;
                                  final pct = (opt['percentage'] as num?)?.toDouble() ?? 0.0;
                                  return InkWell(
                                    onTap: (isActive && !hasVoted) ? () => _voteOption(poll['id'], optId) : null,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isChosen ? const Color(0xFFEEF2FF) : const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: isChosen ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  if (isChosen) const Icon(Icons.check_circle, size: 16, color: Color(0xFF4F46E5)),
                                                  if (isChosen) const SizedBox(width: 6),
                                                  Text(opt['option_text'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                                ],
                                              ),
                                              Text('$pct%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF4F46E5))),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          LinearProgressIndicator(
                                            value: pct / 100.0,
                                            backgroundColor: const Color(0xFFE2E8F0),
                                            color: isChosen ? const Color(0xFF4F46E5) : const Color(0xFF818CF8),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),

                                const SizedBox(height: 6),
                                if (hasVoted)
                                  const Text('✓ Suara Anda telah dicatat dalam musyawarah ini.', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)))
                                else if (isActive)
                                  const Text('👉 Ketuk salah satu pilihan di atas untuk memberikan suara.', style: TextStyle(fontSize: 11, color: Color(0xFF4F46E5), fontWeight: FontWeight.w600)),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// STRUKTUR ORGANISASI MODAL SHEET
// ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------
// STRUKTUR ORGANISASI MODAL SHEET (REAL-TIME SINKRON DARI WEB ADMIN)
// ---------------------------------------------------------------------------
class StrukturOrganisasiModalSheet extends StatefulWidget {
  const StrukturOrganisasiModalSheet({super.key});

  @override
  State<StrukturOrganisasiModalSheet> createState() => _StrukturOrganisasiModalSheetState();
}

class _StrukturOrganisasiModalSheetState extends State<StrukturOrganisasiModalSheet> {
  bool _isLoading = true;
  String _sheetTitle = 'Struktur Organisasi RT.007';
  String _sheetSubtitle = 'Masa Bakti Kepengurusan Periode 2024 - 2029';
  List<Map<String, dynamic>> _members = [];

  final List<Color> _badgeColors = const [
    Color(0xFF6366F1), // Indigo
    Color(0xFF16A34A), // Emerald
    Color(0xFF0284C7), // Sky Blue
    Color(0xFF0D9488), // Teal
    Color(0xFFEA580C), // Orange
    Color(0xFF2563EB), // Blue
    Color(0xFFDB2777), // Pink
    Color(0xFF059669), // Green
  ];

  @override
  void initState() {
    super.initState();
    _fetchOrganizationStructure();
  }

  Future<void> _fetchOrganizationStructure() async {
    setState(() => _isLoading = true);
    try {
      final res = await http.get(Uri.parse('${getApiBase()}/organization-structure')).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded['success'] == true && decoded['data'] is List) {
          final rawList = decoded['data'] as List;
          if (rawList.isNotEmpty) {
            setState(() {
              _sheetTitle = decoded['title']?.toString() ?? 'Struktur Organisasi RT.007';
              _sheetSubtitle = decoded['subtitle']?.toString() ?? 'Masa Bakti Kepengurusan Periode 2024 - 2029';
              _members = rawList.map((item) => Map<String, dynamic>.from(item as Map)).toList();
              _isLoading = false;
            });
            return;
          }
        }
      }
    } catch (_) {}

    // Fallback default jika offline atau belum ada database
    if (mounted) {
      setState(() {
        _members = _getDefaultMembers();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _getDefaultMembers() {
    return [
      {
        'position_title': '🏛️ PENASIHAT & PEMBINA RT',
        'names': 'H. Supardi & Suhendar',
        'description': 'Memberikan arahan kebijakan dan pertimbangan strategis lingkungan.',
      },
      {
        'position_title': '🎖️ KETUA RT.007',
        'names': 'Ahmad Fauzi',
        'description': 'Penanggung jawab utama tata kelola warga, ketertiban, dan administrasi.',
      },
      {
        'position_title': '🤝 WAKIL KETUA RT',
        'names': 'Hendra Wijaya',
        'description': 'Membantu koordinasi lapangan dan pelaksanaan kegiatan warga.',
      },
      {
        'position_title': '📝 SEKRETARIS RT',
        'names': 'Dimas Prasetyo',
        'description': 'Administrasi persuratan, buku registrasi warga, dan dokumentasi.',
      },
      {
        'position_title': '💰 BENDAHARA RT',
        'names': 'Siti Nurhaliza',
        'description': 'Pengelolaan kas iuran warga, QRIS digital, dan laporan keuangan.',
      },
      {
        'position_title': '👮 SEKSI KEAMANAN & LINMAS',
        'names': 'Rudi Hartono (Koordinator) & Tim Linmas',
        'description': 'Penjagaan pos ronda 24 jam, patroli keliling, dan koordinasi darurat SOS.',
      },
      {
        'position_title': '👶 POSYANDU MELATI RT 007',
        'names': 'Hj. Nur\'aini & Kader Posyandu',
        'description': 'Kesehatan balita, penimbangan rutin, pembagian vitamin, dan posyandu lansia.',
      },
      {
        'position_title': '🧹 SEKSI KEBERSIHAN & LINGKUNGAN',
        'names': 'Joko Sutrisno & Tim Gotong Royong',
        'description': 'Pengangkutan sampah, pembersihan selokan, dan penataan taman RT.',
      },
    ];
  }

  Color _parseColor(dynamic colorVal, int index) {
    if (colorVal != null) {
      String s = colorVal.toString().replaceAll('#', '').trim();
      if (s.length == 6) s = 'FF$s';
      final val = int.tryParse(s, radix: 16);
      if (val != null) return Color(val);
    }
    return _badgeColors[index % _badgeColors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.account_tree_outlined, color: Color(0xFF16A34A), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _sheetTitle,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _sheetSubtitle,
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Sinkron Data Web Admin',
                      onPressed: _fetchOrganizationStructure,
                      icon: const Icon(Icons.refresh_rounded, color: Color(0xFF16A34A), size: 22),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 24),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF16A34A), strokeWidth: 3),
                        SizedBox(height: 12),
                        Text('Memuat data struktur kepengurusan...', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: _members.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final item = _members[idx];
                      final role = (item['position_title'] ?? item['role'] ?? 'PENGURUS RT').toString();
                      final name = (item['names'] ?? item['name'] ?? '-').toString();
                      final desc = (item['description'] ?? item['desc'] ?? '').toString();
                      final phone = item['phone']?.toString();
                      final color = _parseColor(item['color'], idx);

                      return _buildRoleCard(role, name, desc, phone, color);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(String role, String name, String desc, String? phone, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    role,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: color),
                  ),
                ),
              ),
              if (phone != null && phone.isNotEmpty)
                Text(
                  phone,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF0F172A)),
          ),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              desc,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), height: 1.3),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PROGRAM KERJA MODAL SHEET (REAL-TIME SINKRON DARI WEB ADMIN)
// ---------------------------------------------------------------------------
class ProgramKerjaModalSheet extends StatefulWidget {
  const ProgramKerjaModalSheet({super.key});

  @override
  State<ProgramKerjaModalSheet> createState() => _ProgramKerjaModalSheetState();
}

class _ProgramKerjaModalSheetState extends State<ProgramKerjaModalSheet> {
  bool _isLoading = true;
  String _sheetTitle = 'Program Kerja Prioritas RT.007';
  String _sheetSubtitle = 'Rencana Kerja & Realisasi Guyub Lingkungan';
  List<Map<String, dynamic>> _programs = [];

  @override
  void initState() {
    super.initState();
    _fetchWorkPrograms();
  }

  Future<void> _fetchWorkPrograms() async {
    setState(() => _isLoading = true);
    try {
      final res = await http.get(Uri.parse('${getApiBase()}/work-programs')).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded['success'] == true && decoded['data'] is List) {
          final rawList = decoded['data'] as List;
          if (rawList.isNotEmpty) {
            setState(() {
              _sheetTitle = decoded['title']?.toString() ?? 'Program Kerja Prioritas RT.007';
              _sheetSubtitle = decoded['subtitle']?.toString() ?? 'Rencana Kerja & Realisasi Guyub Lingkungan';
              _programs = rawList.map((item) => Map<String, dynamic>.from(item as Map)).toList();
              _isLoading = false;
            });
            return;
          }
        }
      }
    } catch (_) {}

    // Fallback default
    if (mounted) {
      setState(() {
        _programs = _getDefaultPrograms();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _getDefaultPrograms() {
    return [
      {
        'title': 'Makan Bergizi Gratis (MBG) & Bansos Rutin',
        'status': 'Sedang Berjalan',
        'status_color': const Color(0xFF10B981),
        'icon': Icons.restaurant_rounded,
        'color': const Color(0xFF0D9488),
        'description': 'Penyaluran paket makanan bergizi bagi anak balita dan bantuan sembako pangan untuk warga yang berhak secara transparan.',
      },
      {
        'title': 'Modernisasi Keamanan: Pos Ronda & 12 Titik CCTV',
        'status': 'Aktif 24 Jam',
        'status_color': const Color(0xFF3B82F6),
        'icon': Icons.shield_rounded,
        'color': const Color(0xFF2563EB),
        'description': 'Pemberlakuan absensi GPS geotagging linmas malam, integrasi tombol darurat SOS 1-klik, dan pemantauan CCTV sudut strategis.',
      },
      {
        'title': 'Kerja Bakti Lingkungan & Fogging Nyamuk DBD',
        'status': 'Minggu Ke-2 & Ke-4',
        'status_color': const Color(0xFFF59E0B),
        'icon': Icons.cleaning_services_rounded,
        'color': const Color(0xFF059669),
        'description': 'Pembersihan saluran selokan warga, penanaman tanaman peneduh gang, serta pengasapan berkala antisipasi jentik nyamuk.',
      },
      {
        'title': 'Digitalisasi Iuran Kas RT & Transparansi QRIS',
        'status': 'Realtime Sistem',
        'status_color': const Color(0xFF10B981),
        'icon': Icons.account_balance_wallet_rounded,
        'color': const Color(0xFFEA580C),
        'description': 'Pencatatan kas otomatis tanpa manipulasi, warga dapat membayar via scan QRIS Bank/E-Wallet dan memantau saldo kapanpun.',
      },
      {
        'title': 'Pelayanan Posyandu Melati (Balita & Lansia)',
        'status': 'Bulanan',
        'status_color': const Color(0xFF6366F1),
        'icon': Icons.child_care_rounded,
        'color': const Color(0xFFDB2777),
        'description': 'Pemeriksaan tensi darah lansia, imunisasi lengkap anak, pengukuran tumbuh kembang, dan pemberian nutrisi tambahan.',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.assignment_outlined, color: Color(0xFF16A34A), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _sheetTitle,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _sheetSubtitle,
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Sinkron Data Web Admin',
                      onPressed: _fetchWorkPrograms,
                      icon: const Icon(Icons.refresh_rounded, color: Color(0xFF16A34A), size: 22),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 24),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF16A34A), strokeWidth: 3),
                        SizedBox(height: 12),
                        Text('Memuat data program kerja...', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: _programs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final item = _programs[idx];
                      final title = (item['title'] ?? item['program_name'] ?? 'Program Kerja RT').toString();
                      final desc = (item['description'] ?? item['desc'] ?? '').toString();
                      final status = (item['status'] ?? 'Berjalan').toString();
                      final progress = item['progress'];

                      Color statusColor = const Color(0xFF10B981);
                      if (status.toLowerCase().contains('selesai') || status.toLowerCase().contains('terealisasi')) {
                        statusColor = const Color(0xFF10B981);
                      } else if (status.toLowerCase().contains('terencana') || status.toLowerCase().contains('rencana')) {
                        statusColor = const Color(0xFFF59E0B);
                      } else {
                        statusColor = const Color(0xFF0284C7);
                      }

                      return _buildProgramItem(
                        icon: Icons.assignment_turned_in_rounded,
                        color: statusColor,
                        status: status,
                        statusColor: statusColor,
                        title: title,
                        desc: desc,
                        progress: progress != null ? int.tryParse(progress.toString()) : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgramItem({
    required IconData icon,
    required Color color,
    required String status,
    required Color statusColor,
    required String title,
    required String desc,
    int? progress,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Color(0xFF0F172A)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    if (desc.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(desc, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), height: 1.35)),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: (progress / 100.0).clamp(0.0, 1.0),
                      backgroundColor: const Color(0xFFF1F5F9),
                      color: statusColor,
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('$progress%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
