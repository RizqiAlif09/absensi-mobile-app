import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import 'services/attendance_api.dart';

void main() {
  runApp(const AttendanceApp());
}

class AppColors {
  static const green = Color(0xFF28664F);
  static const greenDark = Color(0xFF1D4C3B);
  static const paleGreen = Color(0xFFEAF1E9);
  static const background = Color(0xFFF7F5EF);
  static const text = Color(0xFF26332D);
  static const muted = Color(0xFF748078);
  static const red = Color(0xFFB4233A);
  static const paleRed = Color(0xFFFDECEF);
}

Color cardColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF111827)
      : Colors.white;
}

Color primaryText(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFF1F5F9)
      : AppColors.text;
}

Color secondaryText(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFA8B5C8)
      : AppColors.muted;
}

bool isDarkTheme(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color accentColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF8FD4B2) : AppColors.green;

Color accentSurface(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF142641) : AppColors.paleGreen;

Color successColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF6EE7B7) : const Color(0xFF26714D);

Color successSurface(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF12352D) : const Color(0xFFE7F1E9);

Color dangerColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFFFFA3B1) : AppColors.red;

Color dangerSurface(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF3B202B) : AppColors.paleRed;

Color warningColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFFF6D77A) : const Color(0xFF8A6413);

Color heroBackgroundColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF0D1B30) : AppColors.greenDark;

Color heroMutedColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFFB9CBE2) : const Color(0xFFD7E7DC);

Color onAccentColor(BuildContext context) =>
    isDarkTheme(context) ? const Color(0xFF071426) : Colors.white;

class AttendanceApp extends StatefulWidget {
  const AttendanceApp({super.key});

  @override
  State<AttendanceApp> createState() => _AttendanceAppState();
}

class _AttendanceAppState extends State<AttendanceApp> {
  bool _isDark = false;
  bool _isRestoringSession = true;
  bool _isSplashVisible = true;
  Map<String, dynamic>? _user;
  String? _sessionError;
  final _api = AttendanceApi();

  @override
  void initState() {
    super.initState();
    _restoreSession();
    _hideSplashAfterDelay();
  }

  Future<void> _hideSplashAfterDelay() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    setState(() => _isSplashVisible = false);
  }

  Future<void> _restoreSession() async {
    try {
      if (!await _api.hasToken()) {
        if (mounted) setState(() => _isRestoringSession = false);
        return;
      }
      final user = await _api.currentUser();
      if (!mounted) return;
      setState(() {
        _user = user;
        _isRestoringSession = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _sessionError = error.toString();
        _isRestoringSession = false;
      });
    }
  }

  Future<void> _signOut() async {
    await _api.clearToken();
    if (!mounted) return;
    setState(() {
      _user = null;
      _sessionError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final brightness = _isDark ? Brightness.dark : Brightness.light;
    final themeAccent = _isDark ? const Color(0xFF8FD4B2) : AppColors.green;
    final themeSurface =
        _isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF);
    final themeBackground =
        _isDark ? const Color(0xFF070B12) : AppColors.background;
    return MaterialApp(
      title: 'AttendaCore',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeAccent,
          brightness: brightness,
          surface: themeSurface,
        ).copyWith(
          primary: themeAccent,
          onPrimary: _isDark ? const Color(0xFF071426) : Colors.white,
          secondary: _isDark ? const Color(0xFF8FD4B2) : AppColors.greenDark,
          surface: themeSurface,
          onSurface: _isDark ? const Color(0xFFF1F5F9) : AppColors.text,
          error: _isDark ? const Color(0xFFFFA3B1) : AppColors.red,
          outlineVariant:
              _isDark ? const Color(0xFF34445B) : const Color(0xFFE3EAE4),
        ),
        scaffoldBackgroundColor: themeBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          foregroundColor: _isDark ? const Color(0xFFF1F5F9) : AppColors.text,
        ),
        cardTheme: CardThemeData(
          color: themeSurface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        dividerTheme: DividerThemeData(
          color: _isDark ? const Color(0xFF34445B) : const Color(0xFFE7ECE8),
          thickness: 1,
          space: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardColorForBrightness(brightness),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color:
                  _isDark ? const Color(0xFF34445B) : const Color(0xFFE3EAE4),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color:
                  _isDark ? const Color(0xFF34445B) : const Color(0xFFE3EAE4),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: themeAccent, width: 1.5),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: themeSurface,
          surfaceTintColor: Colors.transparent,
          indicatorColor:
              _isDark ? const Color(0xFF142641) : const Color(0xFFE7F0E9),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? themeAccent
                  : (_isDark
                      ? const Color(0xFFA8B5C8)
                      : const Color(0xFF79847D)),
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ),
      ),
      home: _isRestoringSession || _isSplashVisible
          ? const SplashScreen()
          : _user != null
              ? HomeShell(
                  api: _api,
                  user: _user!,
                  isDark: _isDark,
                  onToggleTheme: () => setState(() => _isDark = !_isDark),
                  onSignOut: _signOut,
                )
              : LoginScreen(
                  errorMessage: _sessionError,
                  onSignIn: (employeeCode, pin) async {
                    final user = await _api.login(
                      employeeCode: employeeCode,
                      pin: pin,
                    );
                    if (!mounted) return;
                    setState(() {
                      _user = user;
                      _sessionError = null;
                    });
                  },
                  onSignUp: (name, employeeCode, pin) async {
                    final user = await _api.registerEmployee(
                      name: name,
                      employeeCode: employeeCode,
                      pin: pin,
                    );
                    if (!mounted) return;
                    setState(() {
                      _user = user;
                      _sessionError = null;
                    });
                  },
                ),
    );
  }
}

Color cardColorForBrightness(Brightness brightness) {
  return brightness == Brightness.dark ? const Color(0xFF111827) : Colors.white;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _textOffset;
  late final Animation<double> _textOpacity;
  late final Animation<double> _progressOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );
    _textOffset = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.85, curve: Curves.easeOut),
      ),
    );
    _textOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 0.85, curve: Curves.easeOut),
    );
    _progressOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 1.0, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D264A), Color(0xFF051022)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _logoOpacity,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Image.asset(
                      'assets/images/logo_icon.png',
                      width: 190,
                      height: 190,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                SlideTransition(
                  position: _textOffset,
                  child: FadeTransition(
                    opacity: _textOpacity,
                    child: Column(
                      children: [
                        const Text(
                          'AttendaCore',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'ABSENSI KARYAWAN',
                          style: TextStyle(
                            color: Color(0xFF9FB3CC),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 34),
                FadeTransition(
                  opacity: _progressOpacity,
                  child: const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF7DD3FC),
                      ),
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
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.onSignIn,
    required this.onSignUp,
    this.errorMessage,
    super.key,
  });

  final Future<void> Function(String employeeCode, String pin) onSignIn;
  final Future<void> Function(
    String name,
    String employeeCode,
    String pin,
  ) onSignUp;
  final String? errorMessage;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _employeeIdController = TextEditingController();
  final _pinController = TextEditingController();
  bool _isSubmitting = false;
  bool _isPinVisible = false;
  String? _errorMessage;

  @override
  void dispose() {
    _employeeIdController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await widget.onSignIn(
        _employeeIdController.text.trim(),
        _pinController.text,
      );
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: heroBackgroundColor(context),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: Image.asset(
                              'assets/images/logo_icon.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AttendaCore',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'ABSENSI KARYAWAN',
                              style: TextStyle(
                                color: heroMutedColor(context),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Selamat datang',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: primaryText(context),
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.7,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Masuk untuk mencatat kehadiran Anda.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: secondaryText(context),
                          height: 1.45,
                        ),
                  ),
                  const SizedBox(height: 26),
                  const FieldLabel('ID pekerja'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _employeeIdController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan ID pekerja',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Masukkan ID pekerja'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  const FieldLabel('PIN'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _pinController,
                    obscureText: !_isPinVisible,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Masukkan PIN',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _isPinVisible = !_isPinVisible),
                        icon: const Icon(Icons.visibility_outlined),
                        tooltip: 'Tampilkan atau sembunyikan PIN',
                      ),
                    ),
                    validator: (value) => value == null || value.length < 4
                        ? 'PIN minimal 4 digit'
                        : null,
                    onFieldSubmitted: (_) => _signIn(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => showInfo(
                        context,
                        'Lupa PIN?',
                        'Hubungi HR melalui kanal internal perusahaan untuk meminta reset PIN.',
                      ),
                      child: const Text('Lupa PIN?'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_errorMessage != null || widget.errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: dangerSurface(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorMessage ?? widget.errorMessage!,
                        style: TextStyle(color: dangerColor(context)),
                      ),
                    ),
                  PrimaryButton(
                    label: _isSubmitting ? 'Memeriksa...' : 'Masuk',
                    onPressed: _isSubmitting ? null : _signIn,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun? ',
                        style: TextStyle(color: secondaryText(context)),
                      ),
                      TextButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                    builder: (_) => RegisterScreen(
                                      onRegister: widget.onSignUp,
                                    ),
                                  ),
                                ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Daftar akun karyawan'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_user_outlined,
                          size: 15, color: secondaryText(context)),
                      const SizedBox(width: 7),
                      Text(
                        'Khusus karyawan terdaftar',
                        style: TextStyle(
                          color: secondaryText(context),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({required this.onRegister, super.key});

  final Future<void> Function(
    String name,
    String employeeCode,
    String pin,
  ) onRegister;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _employeeCodeController = TextEditingController();
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _employeeCodeController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await widget.onRegister(
        _nameController.text.trim(),
        _employeeCodeController.text.trim(),
        _pinController.text,
      );
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar karyawan'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                children: [
                  Text(
                    'Buat akun karyawan',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: primaryText(context),
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: accentSurface(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: accentColor(context), size: 19),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Pendaftaran membuat akun karyawan baru (role worker) dan tidak dapat membuat admin.',
                            style: TextStyle(
                              color: primaryText(context),
                              height: 1.4,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const FieldLabel('Nama lengkap'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan nama lengkap',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Masukkan nama lengkap'
                        : null,
                  ),
                  const SizedBox(height: 15),
                  const FieldLabel('ID pekerja'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _employeeCodeController,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: EMP-00128',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Masukkan ID pekerja'
                        : null,
                  ),
                  const SizedBox(height: 15),
                  const FieldLabel('PIN'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      hintText: 'Buat PIN minimal 4 digit',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) => value == null || value.length < 4
                        ? 'PIN minimal 4 digit'
                        : null,
                  ),
                  const SizedBox(height: 15),
                  const FieldLabel('Konfirmasi PIN'),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _confirmPinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan ulang PIN',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) => value != _pinController.text
                        ? 'Konfirmasi PIN belum cocok.'
                        : null,
                    onFieldSubmitted: (_) => _register(),
                  ),
                  const SizedBox(height: 20),
                  if (_errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: dangerSurface(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: dangerColor(context)),
                      ),
                    ),
                  PrimaryButton(
                    label: _isSubmitting ? 'Mendaftarkan...' : 'Daftar akun',
                    onPressed: _isSubmitting ? null : _register,
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      'Sudah punya akun? Masuk',
                      style: TextStyle(
                        color: secondaryText(context),
                        fontSize: 13,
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
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.api,
    required this.user,
    required this.isDark,
    required this.onToggleTheme,
    required this.onSignOut,
    super.key,
  });

  final AttendanceApi api;
  final Map<String, dynamic> user;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final Future<void> Function() onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedTab = 0;
  bool _isLoading = true;
  bool _isLocating = false;
  bool _isHistoryLoading = true;
  String? _loadError;
  String? _historyError;
  String? _locationStatus;
  Map<String, dynamic> _today = const {};
  Map<String, dynamic> _history = const {};
  Map<String, dynamic> _overtime = const {};
  Map<String, dynamic> _corrections = const {};
  late String _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    _refresh();
    _refreshUserLocation(requestPermission: false);
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _isHistoryLoading = true;
      _loadError = null;
      _historyError = null;
    });
    try {
      final today = await widget.api.today();
      final workDate = today['workDate']?.toString();
      final serverMonth = workDate != null && workDate.length >= 7
          ? workDate.substring(0, 7)
          : _month;
      final results = await Future.wait<Map<String, dynamic>>([
        widget.api.history(serverMonth),
        widget.api.overtime(serverMonth),
        widget.api.corrections(),
      ]);
      if (!mounted) return;
      setState(() {
        _today = today;
        _month = serverMonth;
        _history = results[0];
        _overtime = results[1];
        _corrections = results[2];
        _isLoading = false;
        _isHistoryLoading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      if (error is AttendanceApiException && error.statusCode == 401) {
        await widget.onSignOut();
        return;
      }
      setState(() {
        _loadError = error.toString();
        _isLoading = false;
        _historyError = error.toString();
        _isHistoryLoading = false;
      });
    }
  }

  Future<void> _loadHistoryMonth(String month) async {
    setState(() {
      _month = month;
      _isHistoryLoading = true;
      _historyError = null;
    });
    try {
      final results = await Future.wait<Map<String, dynamic>>([
        widget.api.history(month),
        widget.api.overtime(month),
      ]);
      if (!mounted) return;
      setState(() {
        _history = results[0];
        _overtime = results[1];
        _isHistoryLoading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      if (error is AttendanceApiException && error.statusCode == 401) {
        await widget.onSignOut();
        return;
      }
      setState(() {
        _historyError = error.toString();
        _isHistoryLoading = false;
      });
    }
  }

  Future<void> _refreshUserLocation({required bool requestPermission}) async {
    if (_isLocating) return;
    setState(() {
      _isLocating = true;
      _locationStatus =
          requestPermission ? 'Meminta izin lokasi…' : 'Memeriksa status GPS…';
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (!mounted) return;
        setState(() {
          _locationStatus = 'GPS perangkat nonaktif. Aktifkan layanan lokasi.';
        });
        if (requestPermission) await Geolocator.openLocationSettings();
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        setState(() {
          _locationStatus = 'Izin lokasi diperlukan untuk menghubungkan GPS.';
        });
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _locationStatus =
              'Izin lokasi ditolak permanen. Aktifkan di Pengaturan.';
        });
        if (requestPermission) await Geolocator.openAppSettings();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;
      final location = readObject(_today['location']);
      final officeLatitude = readDouble(location['latitude']);
      final officeLongitude = readDouble(location['longitude']);
      final radiusM = readInt(location['radiusM']);
      final distanceM = officeLatitude == null || officeLongitude == null
          ? null
          : Geolocator.distanceBetween(
              position.latitude,
              position.longitude,
              officeLatitude,
              officeLongitude,
            ).round();
      setState(() {
        _today = {
          ..._today,
          'distanceM': distanceM,
          'accuracyM': position.accuracy.round(),
          'userLatitude': position.latitude,
          'userLongitude': position.longitude,
          'isMocked': position.isMocked,
        };
        _locationStatus = distanceM == null
            ? 'GPS aktif. Lokasi kantor belum ditetapkan.'
            : isWithinOfficeRadius(
                distanceM: distanceM.toDouble(),
                accuracyM: position.accuracy,
                radiusM: radiusM.toDouble(),
              )
                ? 'GPS aktif. Anda berada dalam radius kantor.'
                : 'GPS aktif. Anda berada di luar radius kantor.';
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _locationStatus = 'Lokasi GPS belum dapat dibaca. Coba lagi.';
      });
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _openAttendance() async {
    final canCheckIn = _today['canCheckIn'] == true;
    final canCheckOut = _today['canCheckOut'] == true;
    if (!canCheckIn && !canCheckOut) return;
    final type = canCheckIn ? AttendanceType.checkIn : AttendanceType.checkOut;
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => ScanScreen(api: widget.api, type: type),
      ),
    );
    if (!mounted || result == null) return;
    setState(() => _selectedTab = 0);
    await _refresh();
  }

  Future<void> _requestCorrection(Map<String, dynamic> record) async {
    final attendanceId = record['id']?.toString();
    if (attendanceId == null || attendanceId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID absensi tidak tersedia.')),
      );
      return;
    }
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajukan koreksi'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Alasan koreksi',
            hintText: 'Jelaskan data yang perlu diperiksa',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted) return;
    if (reason == null) return;
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alasan koreksi wajib diisi.')),
      );
      return;
    }
    try {
      await widget.api.submitCorrection(
        attendanceId: attendanceId,
        reason: reason,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengajuan terkirim ke HR.')),
      );
      await _refresh();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final serverWorkDate = _today['workDate']?.toString();
    final latestMonth = serverWorkDate != null && serverWorkDate.length >= 7
        ? serverWorkDate.substring(0, 7)
        : _month;
    final pages = [
      HomeScreen(
        name: widget.user['name']?.toString() ?? 'Pekerja',
        today: _today,
        isLoading: _isLoading,
        isLocating: _isLocating,
        locationStatus: _locationStatus,
        loadError: _loadError,
        onAttend: _openAttendance,
        onEnableLocation: () => _refreshUserLocation(requestPermission: true),
        onRefresh: _refresh,
        onOpenNotifications: _openNotifications,
        onOpenRules: () => showInfo(
          context,
          'Aturan jam kerja',
          'Jam kerja dan jendela absensi ditentukan server dalam zona WIB.',
        ),
      ),
      HistoryScreen(
        data: _history,
        month: _month,
        latestMonth: latestMonth,
        isLoading: _isHistoryLoading,
        error: _historyError,
        onChangeMonth: _loadHistoryMonth,
        onRefresh: () => _loadHistoryMonth(_month),
        onRequestCorrection: _requestCorrection,
      ),
      OvertimeScreen(data: _overtime),
      ProfileScreen(
        api: widget.api,
        user: widget.user,
        today: _today,
        corrections: readItems(_corrections),
        isDark: widget.isDark,
        onToggleTheme: widget.onToggleTheme,
        onSignOut: widget.onSignOut,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _selectedTab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        backgroundColor: cardColor(context),
        indicatorColor: accentSurface(context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule_rounded),
            label: 'Lembur',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(
          today: _today,
          corrections: readItems(_corrections),
        ),
      ),
    );
  }
}

List<Map<String, dynamic>> readItems(Map<String, dynamic> value) {
  final items = value['items'];
  if (items is! List) return const [];
  return [
    for (final item in items)
      if (item is Map<String, dynamic>)
        item
      else if (item is Map)
        Map<String, dynamic>.from(item),
  ];
}

Map<String, dynamic> readObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

int readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double? readDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

bool isWithinOfficeRadius({
  required double distanceM,
  required double accuracyM,
  required double radiusM,
}) =>
    distanceM.isFinite &&
    accuracyM.isFinite &&
    radiusM.isFinite &&
    distanceM >= 0 &&
    accuracyM > 0 &&
    radiusM > 0 &&
    distanceM + accuracyM <= radiusM;

int? readWibHour(Object? value) {
  if (value == null) return null;
  final raw = value.toString();
  final directTime = RegExp(r'^(\d{1,2}):').firstMatch(raw);
  if (directTime != null && !raw.contains('T')) {
    return int.tryParse(directTime.group(1)!);
  }
  final parsed = DateTime.tryParse(raw);
  return parsed?.toUtc().add(const Duration(hours: 7)).hour;
}

String formatWibTime(Object? value) {
  if (value == null) return '—';
  final raw = value.toString();
  final directTime = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(raw);
  if (directTime != null && !raw.contains('T')) {
    return '${directTime.group(1)!.padLeft(2, '0')}:${directTime.group(2)} WIB';
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  final wib = parsed.toUtc().add(const Duration(hours: 7));
  return '${wib.hour.toString().padLeft(2, '0')}:${wib.minute.toString().padLeft(2, '0')} WIB';
}

String formatWibDate(Object? value) {
  if (value == null) return 'Tanggal absensi';
  final raw = value.toString();
  final dateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(raw);
  final parsed = dateOnly == null ? DateTime.tryParse(raw) : null;
  final date = dateOnly == null
      ? parsed?.toUtc().add(const Duration(hours: 7))
      : DateTime(
          int.parse(dateOnly.group(1)!),
          int.parse(dateOnly.group(2)!),
          int.parse(dateOnly.group(3)!),
        );
  if (date == null) return raw;
  const weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatMonth(String month) {
  final parts = month.split('-');
  if (parts.length != 2) return month;
  final monthNumber = int.tryParse(parts[1]);
  if (monthNumber == null || monthNumber < 1 || monthNumber > 12) return month;
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${months[monthNumber - 1]} ${parts[0]}';
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.name,
    required this.today,
    required this.isLoading,
    required this.isLocating,
    required this.locationStatus,
    required this.loadError,
    required this.onAttend,
    required this.onEnableLocation,
    required this.onRefresh,
    required this.onOpenNotifications,
    required this.onOpenRules,
    super.key,
  });

  final String name;
  final Map<String, dynamic> today;
  final bool isLoading;
  final bool isLocating;
  final String? locationStatus;
  final String? loadError;
  final VoidCallback onAttend;
  final VoidCallback onEnableLocation;
  final VoidCallback onRefresh;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenRules;

  @override
  Widget build(BuildContext context) {
    final attendance = readObject(today['attendance']);
    final location = readObject(today['location']);
    final canCheckIn = today['canCheckIn'] == true;
    final canCheckOut = today['canCheckOut'] == true;
    final checkedIn = attendance['checkInAt'] != null;
    final checkedOut = attendance['checkOutAt'] != null;
    final serverTime = isLoading ? '—:—' : formatWibTime(today['serverTime']);
    final checkInTime = formatWibTime(attendance['checkInAt']);
    final checkOutTime = formatWibTime(attendance['checkOutAt']);
    final lateMinutes = readInt(attendance['lateMinutes']);
    final overtimeMinutes = readInt(attendance['overtimeMinutes']);
    final radiusM =
        location['radiusM'] == null ? 100 : readInt(location['radiusM']);
    final distanceM =
        today['distanceM'] == null ? null : readInt(today['distanceM']);
    final accuracyM =
        today['accuracyM'] == null ? null : readInt(today['accuracyM']);
    final isWithinRadius = distanceM != null &&
        accuracyM != null &&
        isWithinOfficeRadius(
          distanceM: distanceM.toDouble(),
          accuracyM: accuracyM.toDouble(),
          radiusM: radiusM.toDouble(),
        );
    final hour = readWibHour(today['serverTime']);
    final title = checkedOut
        ? 'Terima kasih untuk hari ini'
        : hour == null
            ? 'Selamat datang, $name'
            : hour < 12
                ? 'Selamat pagi, $name'
                : 'Selamat sore, $name';
    final buttonLabel = canCheckIn
        ? 'Absen masuk'
        : canCheckOut
            ? 'Absen keluar'
            : 'Belum waktunya absen';
    final helper = today['availabilityMessage']?.toString() ??
        (checkedOut
            ? 'Kehadiran hari ini sudah tercatat'
            : canCheckIn
                ? 'Verifikasi waktu dan lokasi dengan server'
                : canCheckOut
                    ? 'Waktunya mencatat absen keluar'
                    : 'Ikuti jadwal kerja yang ditetapkan HR');
    final checkInStatus = !checkedIn
        ? 'Belum tercatat'
        : lateMinutes > 0 || attendance['inStatus'] == 'late'
            ? 'Telat $lateMinutes menit'
            : 'Tepat waktu';
    final checkOutStatus = !checkedOut
        ? 'Belum tercatat'
        : overtimeMinutes > 0 || attendance['outStatus'] == 'overtime'
            ? 'Lembur $overtimeMinutes menit'
            : 'Pulang normal';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Row(
          children: [
            Text(
              'AttendaCore',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: accentColor(context),
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
            ),
            const Spacer(),
            IconButton.filledTonal(
              onPressed: onOpenNotifications,
              icon: const Icon(Icons.notifications_none_rounded),
              style: IconButton.styleFrom(
                backgroundColor: cardColor(context),
                foregroundColor: primaryText(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: primaryText(context),
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
        ),
        const SizedBox(height: 5),
        Text(formatWibDate(today['workDate'] ?? today['serverTime']),
            style: TextStyle(color: secondaryText(context), fontSize: 15)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          decoration: BoxDecoration(
            color: heroBackgroundColor(context),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.access_time_rounded,
                      size: 16, color: heroMutedColor(context)),
                  const SizedBox(width: 8),
                  Text(
                    'JAM SERVER · WIB',
                    style: TextStyle(
                      color: heroMutedColor(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.wifi_tethering_rounded,
                      size: 17, color: heroMutedColor(context)),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                serverTime,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                helper,
                style: TextStyle(
                  color: heroMutedColor(context),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (loadError != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: dangerSurface(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    loadError!,
                    style: TextStyle(color: dangerColor(context)),
                  ),
                ),
                IconButton(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                  color: dangerColor(context),
                  tooltip: 'Coba lagi',
                ),
              ],
            ),
          ),
        Row(
          children: [
            Text(
              'Absensi hari ini',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: primaryText(context),
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ScheduleCard(
                label: 'Masuk',
                time: checkInTime,
                status: checkInStatus,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ScheduleCard(
                label: 'Keluar',
                time: checkOutTime,
                status: checkOutStatus,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed:
                !isLoading && (canCheckIn || canCheckOut) ? onAttend : null,
            style: FilledButton.styleFrom(
              backgroundColor: accentColor(context),
              foregroundColor: onAccentColor(context),
              disabledBackgroundColor: accentSurface(context),
              disabledForegroundColor: secondaryText(context),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt_outlined, size: 19),
                const SizedBox(width: 10),
                Text(
                  buttonLabel,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              'Lokasi kantor',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: primaryText(context),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const Spacer(),
            TextButton(
              onPressed: onOpenRules,
              child: const Text('Aturan jam'),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDarkTheme(context)
                  ? const Color(0xFF34445B)
                  : const Color(0xFFE9E9E1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accentSurface(context),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(Icons.location_on_outlined,
                        color: accentColor(context)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      location['name']?.toString() ?? 'Lokasi kerja terdaftar',
                      style: TextStyle(
                        color: primaryText(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  if (isLocating)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accentColor(context),
                      ),
                    )
                  else
                    Icon(
                      isWithinRadius
                          ? Icons.check_circle_rounded
                          : Icons.info_outline_rounded,
                      color: isWithinRadius
                          ? successColor(context)
                          : secondaryText(context),
                      size: 20,
                    ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _LocationMetric(
                      label: 'Jarak',
                      value: distanceM == null ? '—' : '$distanceM m',
                    ),
                  ),
                  Expanded(
                    child: _LocationMetric(
                      label: 'Radius',
                      value: '$radiusM m',
                    ),
                  ),
                  Expanded(
                    child: _LocationMetric(
                      label: 'Akurasi',
                      value: accuracyM == null ? '—' : '±$accuracyM m',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isWithinRadius
                          ? 'Lokasi terdeteksi dalam radius kantor'
                          : locationStatus ??
                              'GPS dan radius akan diperiksa sebelum absensi',
                      style: TextStyle(
                        color: isWithinRadius
                            ? successColor(context)
                            : secondaryText(context),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: isLocating ? null : onEnableLocation,
                    child: Text(isLocating ? 'Memeriksa…' : 'Perbarui GPS'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationMetric extends StatelessWidget {
  const _LocationMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(color: secondaryText(context), fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: primaryText(context),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class MapTile extends StatelessWidget {
  const MapTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(color: accentSurface(context)),
          CustomPaint(
            size: Size.infinite,
            painter: MapGridPainter(
              gridColor: isDarkTheme(context)
                  ? const Color(0xFF26364E)
                  : const Color(0xFFFFFFFF),
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: accentColor(context).withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
          ),
          CircleAvatar(
            radius: 15,
            backgroundColor: accentColor(context),
            child: Icon(Icons.location_on_outlined,
                size: 19, color: onAccentColor(context)),
          ),
        ],
      ),
    );
  }
}

class MapGridPainter extends CustomPainter {
  const MapGridPainter({required this.gridColor});

  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = 6;
    for (var x = 0.0; x < size.width; x += 26) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 26) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant MapGridPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor;
}

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    required this.label,
    required this.time,
    required this.status,
    super.key,
  });

  final String label;
  final String time;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: secondaryText(context))),
          const SizedBox(height: 10),
          Text(
            time,
            style: TextStyle(
              color: primaryText(context),
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            status,
            style: TextStyle(color: secondaryText(context), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    required this.data,
    required this.month,
    required this.latestMonth,
    required this.isLoading,
    required this.error,
    required this.onChangeMonth,
    required this.onRefresh,
    required this.onRequestCorrection,
    super.key,
  });

  final Map<String, dynamic> data;
  final String month;
  final String latestMonth;
  final bool isLoading;
  final String? error;
  final Future<void> Function(String month) onChangeMonth;
  final Future<void> Function() onRefresh;
  final ValueChanged<Map<String, dynamic>> onRequestCorrection;

  @override
  Widget build(BuildContext context) {
    final records =
        readItems(data).map(AttendanceRecord.fromMap).toList(growable: false);
    final totalLate =
        records.fold<int>(0, (total, record) => total + record.lateMinutes);
    final totalOvertime = records.fold<int>(
      0,
      (total, record) => total + record.overtimeMinutes,
    );
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        children: [
          const ScreenHeading(
            title: 'Riwayat absensi',
            subtitle: 'Catatan kehadiran Anda',
            description: 'Pilih bulan, periksa rincian, atau ajukan koreksi.',
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Bulan sebelumnya',
                  onPressed: isLoading
                      ? null
                      : () => onChangeMonth(shiftAttendanceMonth(month, -1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Icon(Icons.calendar_month_outlined,
                    color: accentColor(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    formatMonth(month),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primaryText(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Bulan berikutnya',
                  onPressed: isLoading || month.compareTo(latestMonth) >= 0
                      ? null
                      : () => onChangeMonth(shiftAttendanceMonth(month, 1)),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          if (isLoading) ...[
            const SizedBox(height: 18),
            const LinearProgressIndicator(),
          ],
          if (error != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: dangerSurface(context),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riwayat belum dapat dimuat',
                    style: TextStyle(
                      color: dangerColor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(error!, style: TextStyle(color: primaryText(context))),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: onRefresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!isLoading && error == null) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    label: 'Hadir',
                    value: '${records.length} hari',
                    color: successColor(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SummaryCard(
                    label: 'Telat',
                    value: '$totalLate menit',
                    color: dangerColor(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SummaryCard(
                    label: 'Lembur',
                    value: '$totalOvertime menit',
                    color: accentColor(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              '${records.length} catatan bulan ini',
              style: TextStyle(
                color: primaryText(context),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (records.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor(context),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'Belum ada catatan absensi pada bulan ini. Tarik ke bawah untuk memuat ulang.',
                  style: TextStyle(color: secondaryText(context)),
                ),
              )
            else
              ...records.map(
                (record) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AttendanceRecordTile(
                    record: record,
                    onRequestCorrection: () => onRequestCorrection(record.data),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

String shiftAttendanceMonth(String month, int offset) {
  final parts = month.split('-');
  if (parts.length != 2) return month;
  final year = int.tryParse(parts[0]);
  final monthNumber = int.tryParse(parts[1]);
  if (year == null ||
      monthNumber == null ||
      monthNumber < 1 ||
      monthNumber > 12) {
    return month;
  }
  final shifted = DateTime(year, monthNumber + offset);
  return '${shifted.year}-${shifted.month.toString().padLeft(2, '0')}';
}

class AttendanceRecord {
  AttendanceRecord.fromMap(this.data)
      : id = data['id']?.toString() ?? '',
        workDate = data['workDate']?.toString() ?? '',
        checkInAt = data['checkInAt'],
        checkOutAt = data['checkOutAt'],
        lateMinutes = readInt(data['lateMinutes']),
        overtimeMinutes = readInt(data['overtimeMinutes']),
        inStatus = data['inStatus']?.toString() ?? '',
        outStatus = data['outStatus']?.toString() ?? '';

  final Map<String, dynamic> data;
  final String id;
  final String workDate;
  final Object? checkInAt;
  final Object? checkOutAt;
  final int lateMinutes;
  final int overtimeMinutes;
  final String inStatus;
  final String outStatus;

  String get date => formatWibDate(workDate);

  String get day => workDate.length >= 10 ? workDate.substring(8, 10) : '—';

  String get time =>
      '${formatWibTime(checkInAt)} – ${formatWibTime(checkOutAt)}';

  String get status {
    if (lateMinutes > 0 || inStatus == 'late') {
      return 'Telat $lateMinutes mnt';
    }
    if (overtimeMinutes > 0 || outStatus == 'overtime') {
      return 'Lembur $overtimeMinutes mnt';
    }
    if (checkOutAt == null) return 'Belum absen keluar';
    return 'Tepat waktu';
  }

  Color statusColor(BuildContext context) {
    if (lateMinutes > 0 || inStatus == 'late') return dangerColor(context);
    if (overtimeMinutes > 0 || outStatus == 'overtime') {
      return accentColor(context);
    }
    if (checkOutAt == null) return warningColor(context);
    return successColor(context);
  }
}

class AttendanceRecordTile extends StatelessWidget {
  const AttendanceRecordTile({
    required this.record,
    required this.onRequestCorrection,
    super.key,
  });

  final AttendanceRecord record;
  final VoidCallback onRequestCorrection;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => AttendanceDetailScreen(
            record: record,
            onRequestCorrection: onRequestCorrection,
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentSurface(context),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                record.day,
                style: TextStyle(
                    color: accentColor(context),
                    fontSize: 21,
                    fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.date,
                      style: TextStyle(
                          color: primaryText(context),
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(record.time,
                      style: TextStyle(
                          color: secondaryText(context), fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              record.status,
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: record.statusColor(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class AttendanceDetailScreen extends StatelessWidget {
  const AttendanceDetailScreen({
    required this.record,
    required this.onRequestCorrection,
    super.key,
  });

  final AttendanceRecord record;
  final VoidCallback onRequestCorrection;

  @override
  Widget build(BuildContext context) {
    final checkInStatus = switch (record.inStatus) {
      'late' => 'Terlambat',
      'on_time' => 'Tepat waktu',
      _ => 'Belum tersedia',
    };
    final checkOutStatus = switch (record.outStatus) {
      'overtime' => 'Lembur',
      'normal' => 'Normal',
      _ => 'Belum tersedia',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Detail kehadiran')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: accentSurface(context),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.date,
                  style: TextStyle(
                    color: primaryText(context),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  record.status,
                  style: TextStyle(
                    color: record.statusColor(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                DetailRow(label: 'Tanggal kerja', value: record.workDate),
                const Divider(height: 24),
                DetailRow(
                  label: 'Waktu masuk',
                  value: formatWibTime(record.checkInAt),
                ),
                const Divider(height: 24),
                DetailRow(label: 'Status masuk', value: checkInStatus),
                const Divider(height: 24),
                DetailRow(
                  label: 'Waktu pulang',
                  value: formatWibTime(record.checkOutAt),
                ),
                const Divider(height: 24),
                DetailRow(label: 'Status pulang', value: checkOutStatus),
                const Divider(height: 24),
                DetailRow(
                  label: 'Keterlambatan',
                  value: '${record.lateMinutes} menit',
                ),
                const Divider(height: 24),
                DetailRow(
                  label: 'Lembur',
                  value: '${record.overtimeMinutes} menit',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Rincian ini berasal dari catatan kehadiran pada server.',
            style: TextStyle(color: secondaryText(context)),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: record.id.isEmpty ? null : onRequestCorrection,
            icon: const Icon(Icons.edit_calendar_outlined),
            label: const Text('Ajukan koreksi ke HR'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    super.key,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      constraints: const BoxConstraints(minHeight: 100),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(color: secondaryText(context), fontSize: 12)),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                  color: color, fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class OvertimeScreen extends StatelessWidget {
  const OvertimeScreen({required this.data, super.key});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final totalMinutes = readInt(data['totalMinutes']);
    final items = readItems(data)
        .map(AttendanceRecord.fromMap)
        .where((record) => record.overtimeMinutes > 0)
        .toList(growable: false);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final month = data['month']?.toString() ?? 'Bulan berjalan';
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      children: [
        ScreenHeading(
          title: 'Lembur',
          subtitle: 'Setiap menit tercatat.',
          description: '$month · ${items.length} hari lembur',
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: accentSurface(context),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TOTAL LEMBUR',
                  style: TextStyle(
                      color: accentColor(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 22),
              Text('$totalMinutes menit',
                  style: TextStyle(
                      color: accentColor(context),
                      fontSize: 38,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                  '$hours jam ${minutes.toString().padLeft(2, '0')} menit · dihitung otomatis',
                  style: TextStyle(color: accentColor(context))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: accentColor(context)),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mulai setelah pukul 17:00 WIB',
                        style: TextStyle(
                            color: primaryText(context),
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 10),
                    Text(
                      'Jam keluar − 17:00, dihitung per menit. Mengikuti waktu server, bukan ponsel.',
                      style: TextStyle(
                          color: secondaryText(context), height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Rincian lembur',
          style: TextStyle(
              color: primaryText(context),
              fontSize: 18,
              fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Belum ada catatan lembur pada bulan ini.',
              style: TextStyle(color: secondaryText(context)),
            ),
          )
        else
          ...items.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OvertimeRecord(
                date: record.date,
                time: 'Keluar ${formatWibTime(record.checkOutAt)}',
                minutes: '${record.overtimeMinutes} menit',
              ),
            ),
          ),
      ],
    );
  }
}

class OvertimeRecord extends StatelessWidget {
  const OvertimeRecord({
    required this.date,
    required this.time,
    required this.minutes,
    super.key,
  });

  final String date;
  final String time;
  final String minutes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date,
                    style: TextStyle(
                        color: primaryText(context),
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                Text(time, style: TextStyle(color: secondaryText(context))),
              ],
            ),
          ),
          Text(minutes,
              style: TextStyle(
                  color: accentColor(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 16)),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.api,
    required this.user,
    required this.today,
    required this.corrections,
    required this.isDark,
    required this.onToggleTheme,
    required this.onSignOut,
    super.key,
  });

  final AttendanceApi api;
  final Map<String, dynamic> user;
  final Map<String, dynamic> today;
  final List<Map<String, dynamic>> corrections;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final Future<void> Function() onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Map<String, dynamic> _profile;
  late Map<String, dynamic> _today;
  late List<Map<String, dynamic>> _corrections;
  bool _isRefreshing = false;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    _profile = widget.user;
    _today = widget.today;
    _corrections = widget.corrections;
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) _profile = widget.user;
    if (oldWidget.today != widget.today) _today = widget.today;
    if (oldWidget.corrections != widget.corrections) {
      _corrections = widget.corrections;
    }
  }

  Future<void> _refreshProfile() async {
    if (_isRefreshing) return;
    setState(() {
      _isRefreshing = true;
      _refreshError = null;
    });
    try {
      final result = await Future.wait<Map<String, dynamic>>([
        widget.api.currentUser(),
        widget.api.today(),
        widget.api.corrections(),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = result[0];
        _today = result[1];
        _corrections = readItems(result[2]);
        _isRefreshing = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      if (error is AttendanceApiException && error.statusCode == 401) {
        await widget.onSignOut();
        return;
      }
      setState(() {
        _refreshError = error.toString();
        _isRefreshing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileLocation = readObject(_profile['location']);
    final todayLocation = readObject(_today['location']);
    final employeeCode = _profile['employeeCode']?.toString() ?? '';
    final locationName = todayLocation['name']?.toString() ??
        profileLocation['name']?.toString() ??
        'Lokasi belum ditetapkan';
    final name = _profile['name']?.toString() ?? 'Karyawan';
    final jobTitle = _profile['jobTitle']?.toString() ?? 'Jabatan belum diatur';

    return RefreshIndicator(
      onRefresh: _refreshProfile,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Profil',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: primaryText(context),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang profil dari server',
                onPressed: _isRefreshing ? null : _refreshProfile,
                icon: _isRefreshing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Data akun dan lokasi dimuat dari server. Tarik layar ke bawah atau tekan muat ulang untuk menyinkronkan.',
            style: TextStyle(color: secondaryText(context)),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: accentSurface(context),
                  child:
                      Icon(Icons.person, color: accentColor(context), size: 38),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          color: primaryText(context),
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$employeeCode · $jobTitle',
                        style: TextStyle(color: secondaryText(context)),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        locationName,
                        style: TextStyle(
                          color: accentColor(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_refreshError != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: dangerSurface(context),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Profil tidak berhasil diperbarui: $_refreshError',
                style: TextStyle(color: dangerColor(context)),
              ),
            ),
          ],
          const SizedBox(height: 18),
          ProfileItem(
            icon: Icons.badge_outlined,
            title: 'Detail akun karyawan',
            subtitle: 'ID, jabatan, peran, dan lokasi kerja',
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => EmployeeProfileDetailsScreen(
                  user: _profile,
                  location: todayLocation,
                ),
              ),
            ),
          ),
          ProfileItem(
            icon: Icons.description_outlined,
            title: 'Pengajuan saya',
            subtitle: '${_corrections.length} pengajuan tersimpan',
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => SubmissionsScreen(corrections: _corrections),
              ),
            ),
          ),
          ProfileItem(
            icon: Icons.lock_outline,
            title: 'Ubah PIN',
            subtitle: 'Perbarui PIN login akun Anda',
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => ChangePinScreen(api: widget.api),
              ),
            ),
          ),
          ProfileItem(
            icon: Icons.verified_user_outlined,
            title: 'Privasi data',
            subtitle: 'Penggunaan foto selfie dan lokasi',
            onTap: () => showInfo(
              context,
              'Privasi data',
              'Kamera mengambil satu foto selfie yang dikirim ke server sebagai bukti absensi. '
                  'Lokasi presisi dikirim untuk validasi radius kantor. '
                  'Foto tidak digunakan untuk pemindaian wajah oleh aplikasi.',
            ),
          ),
          ProfileItem(
            icon: Icons.help_outline,
            title: 'Pusat bantuan',
            subtitle: 'Lihat panduan dan informasi lokasi kantor',
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => HelpCenterScreen(
                  employeeCode: employeeCode,
                  locationName: locationName,
                ),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              child: SwitchListTile(
                secondary: Icon(Icons.contrast, color: accentColor(context)),
                title: Text(
                  'Tampilan gelap / terang',
                  style: TextStyle(
                    color: primaryText(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: const Text('Ketuk untuk mengganti tema'),
                value: widget.isDark,
                activeThumbColor: accentColor(context),
                onChanged: (_) => widget.onToggleTheme(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.tonalIcon(
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar akun'),
            style: FilledButton.styleFrom(
              foregroundColor: dangerColor(context),
              backgroundColor: dangerSurface(context),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'AttendaCore  ·  Versi 1.0.0',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText(context), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar akun?'),
        content:
            const Text('Kehadiran dan riwayat Anda tetap tersimpan di server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tetap masuk'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar akun'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true) {
      try {
        await widget.onSignOut();
      } on Exception catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }
}

class EmployeeProfileDetailsScreen extends StatelessWidget {
  const EmployeeProfileDetailsScreen({
    required this.user,
    required this.location,
    super.key,
  });

  final Map<String, dynamic> user;
  final Map<String, dynamic> location;

  @override
  Widget build(BuildContext context) {
    final employeeCode = user['employeeCode']?.toString() ?? '';
    final locationId = readObject(user['location'])['id']?.toString() ?? '';
    final locationName =
        location['name']?.toString() ?? 'Lokasi belum ditetapkan';
    final radiusM = location['radiusM'];
    final role = switch (user['role']?.toString().toLowerCase()) {
      'employee' || 'worker' => 'Karyawan',
      'admin' => 'Admin',
      _ => user['role']?.toString() ?? 'Tidak diketahui',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Detail akun karyawan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                DetailRow(
                  label: 'Nama lengkap',
                  value: user['name']?.toString() ?? 'Belum tersedia',
                ),
                const Divider(height: 24),
                DetailRow(
                  label: 'ID karyawan',
                  value: employeeCode.isEmpty ? 'Belum tersedia' : employeeCode,
                ),
                const Divider(height: 24),
                DetailRow(
                  label: 'Jabatan',
                  value: user['jobTitle']?.toString() ?? 'Belum diatur HR',
                ),
                const Divider(height: 24),
                DetailRow(label: 'Jenis akun', value: role),
                const Divider(height: 24),
                DetailRow(label: 'Lokasi kerja', value: locationName),
                const Divider(height: 24),
                DetailRow(
                  label: 'Radius absensi',
                  value: radiusM == null
                      ? 'Belum tersedia'
                      : '${readInt(radiusM)} meter',
                ),
                if (locationId.isNotEmpty) ...[
                  const Divider(height: 24),
                  DetailRow(label: 'ID lokasi', value: locationId),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: employeeCode.isEmpty
                ? null
                : () async {
                    await Clipboard.setData(
                      ClipboardData(text: employeeCode),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ID karyawan disalin ke clipboard.'),
                      ),
                    );
                  },
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Salin ID karyawan'),
          ),
          const SizedBox(height: 12),
          Text(
            'Data akun dan penempatan kerja dikelola oleh HR. Hubungi HR jika ada informasi yang perlu diperbaiki.',
            style: TextStyle(color: secondaryText(context)),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    required this.today,
    required this.corrections,
    super.key,
  });

  final Map<String, dynamic> today;
  final List<Map<String, dynamic>> corrections;

  @override
  Widget build(BuildContext context) {
    final attendance = readObject(today['attendance']);
    final hasCheckedIn = attendance['checkInAt'] != null;
    final hasCheckedOut = attendance['checkOutAt'] != null;
    final pendingCorrections = corrections
        .where((item) => item['status']?.toString() == 'pending')
        .length;
    final reminderTitle = hasCheckedOut
        ? 'Absensi hari ini selesai'
        : hasCheckedIn
            ? 'Jangan lupa absen keluar'
            : 'Jangan lupa absen masuk';
    final reminderBody = hasCheckedOut
        ? 'Terima kasih. Catatan kehadiran hari ini sudah lengkap.'
        : hasCheckedIn
            ? 'Pastikan Anda mencatat waktu pulang sebelum meninggalkan lokasi kerja.'
            : 'Catat kehadiran saat jendela absensi sesuai jadwal Anda dibuka.';

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        children: [
          Text(
            'Kabar untuk Anda',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText(context),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pengingat dan informasi seputar kehadiran.',
            style: TextStyle(color: secondaryText(context)),
          ),
          const SizedBox(height: 22),
          Text(
            'INFORMASI TERKINI',
            style: TextStyle(
              color: secondaryText(context),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          InfoCard(
            icon: hasCheckedOut
                ? Icons.check_circle_outline
                : Icons.notifications_none,
            title: reminderTitle,
            description: reminderBody,
            detail: formatWibDate(today['workDate'] ?? today['serverTime']),
            color: accentSurface(context),
          ),
          const SizedBox(height: 10),
          InfoCard(
            icon: Icons.access_time_rounded,
            title: 'Batas masuk pukul 08:00',
            description:
                'Kehadiran setelah batas waktu akan dicatat sesuai aturan dan jadwal dari HR.',
            detail: 'Informasi jadwal · WIB',
          ),
          const SizedBox(height: 10),
          InfoCard(
            icon: Icons.description_outlined,
            title: 'Pantau pengajuan koreksi',
            description: pendingCorrections > 0
                ? '$pendingCorrections pengajuan menunggu tinjauan HR.'
                : 'Periksa status pengajuan koreksi Anda pada menu Pengajuan saya.',
            detail: 'Pembaruan pengajuan',
          ),
          const SizedBox(height: 16),
          Text(
            'Informasi ini ditampilkan di aplikasi. Notifikasi push belum diaktifkan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText(context), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class SubmissionsScreen extends StatelessWidget {
  const SubmissionsScreen({required this.corrections, super.key});

  final List<Map<String, dynamic>> corrections;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengajuan saya')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        children: [
          Text(
            'Riwayat pengajuan',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText(context),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Status koreksi kehadiran yang dikirim ke HR.',
            style: TextStyle(color: secondaryText(context)),
          ),
          const SizedBox(height: 20),
          if (corrections.isEmpty)
            InfoCard(
              icon: Icons.inbox_outlined,
              title: 'Belum ada pengajuan',
              description:
                  'Pengajuan koreksi yang Anda kirim akan tampil di sini.',
            )
          else
            ...corrections.map((correction) {
              final status = correction['status']?.toString() ?? 'pending';
              final normalizedStatus = status.toLowerCase();
              final statusColor = normalizedStatus == 'approved'
                  ? successColor(context)
                  : normalizedStatus == 'rejected'
                      ? dangerColor(context)
                      : warningColor(context);
              final statusLabel = switch (normalizedStatus) {
                'approved' => 'Disetujui',
                'rejected' => 'Ditolak',
                'pending' => 'Menunggu tinjauan',
                _ => status,
              };

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatWibDate(
                                correction['createdAt'] ??
                                    correction['created_at'],
                              ),
                              style: TextStyle(
                                color: primaryText(context),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        correction['reason']?.toString() ??
                            'Permintaan koreksi kehadiran',
                        style: TextStyle(
                          color: secondaryText(context),
                          height: 1.4,
                        ),
                      ),
                      if (correction['reviewNote'] != null ||
                          correction['review_note'] != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Catatan HR: ${correction['reviewNote'] ?? correction['review_note']}',
                          style: TextStyle(
                            color: secondaryText(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({
    required this.employeeCode,
    required this.locationName,
    super.key,
  });

  final String employeeCode;
  final String locationName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pusat bantuan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        children: [
          Text(
            'Ada yang bisa dibantu?',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText(context),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Informasi singkat seputar absensi dan akun Anda.',
            style: TextStyle(color: secondaryText(context)),
          ),
          const SizedBox(height: 20),
          InfoCard(
            icon: Icons.support_agent_outlined,
            title: 'HR Kantor Pusat',
            description:
                'Hubungi HR melalui kanal internal perusahaan. Sertakan ID pekerja $employeeCode dan lokasi kerja $locationName.',
            color: accentSurface(context),
          ),
          const SizedBox(height: 10),
          const InfoCard(
            icon: Icons.login_rounded,
            title: 'Jam masuk',
            description:
                'Periksa jadwal yang berlaku. Batas masuk tepat waktu mengikuti pengaturan dari HR dan waktu server WIB.',
          ),
          const SizedBox(height: 10),
          const InfoCard(
            icon: Icons.logout_rounded,
            title: 'Jam keluar & lembur',
            description:
                'Catat waktu pulang melalui aplikasi. Lembur dihitung otomatis berdasarkan aturan dan jadwal dari server.',
          ),
          const SizedBox(height: 10),
          const InfoCard(
            icon: Icons.lock_outline,
            title: 'Lupa PIN atau ganti perangkat?',
            description:
                'Jangan bagikan PIN kepada siapa pun. Jika lupa PIN, minta bantuan HR melalui kanal internal perusahaan.',
          ),
        ],
      ),
    );
  }
}

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({required this.api, super.key});

  final AttendanceApi api;

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _savePin() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    if (_currentPinController.text == _newPinController.text) {
      setState(
          () => _errorMessage = 'PIN baru harus berbeda dari PIN saat ini.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.api.changePin(
        currentPin: _currentPinController.text,
        newPin: _newPinController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN berhasil diubah.')),
      );
      Navigator.of(context).pop();
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _validateCurrentPin(String? value) {
    if (value == null || value.length < 4 || value.length > 12) {
      return 'PIN harus terdiri dari 4–12 karakter.';
    }
    return null;
  }

  String? _validateNewPin(String? value) {
    if (value == null || !RegExp(r'^\d{4,12}$').hasMatch(value)) {
      return 'Masukkan 4–12 digit angka.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah PIN')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
            children: [
              Text(
                'Lindungi akses akun.',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: primaryText(context),
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Gunakan PIN baru yang tidak mudah ditebak.',
                style: TextStyle(color: secondaryText(context)),
              ),
              const SizedBox(height: 22),
              const FieldLabel('PIN saat ini'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _currentPinController,
                obscureText: true,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                decoration:
                    const InputDecoration(hintText: 'Masukkan PIN saat ini'),
                validator: _validateCurrentPin,
              ),
              const SizedBox(height: 16),
              const FieldLabel('PIN baru'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _newPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration:
                    const InputDecoration(hintText: 'Masukkan PIN baru'),
                validator: _validateNewPin,
              ),
              const SizedBox(height: 16),
              const FieldLabel('Ulangi PIN baru'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _confirmPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(hintText: 'Ulangi PIN baru'),
                validator: (value) {
                  final pinError = _validateNewPin(value);
                  if (pinError != null) return pinError;
                  if (value != _newPinController.text) {
                    return 'Konfirmasi PIN belum cocok.';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _savePin(),
              ),
              const SizedBox(height: 16),
              InfoCard(
                icon: Icons.lock_outline,
                title: 'Jaga kerahasiaan PIN',
                description:
                    'Jangan gunakan angka berurutan atau tanggal lahir. PIN hanya disimpan dalam bentuk hash di server.',
                color: accentSurface(context),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: dangerSurface(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: dangerColor(context)),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                label: _isSaving ? 'Menyimpan...' : 'Simpan PIN baru',
                onPressed: _isSaving ? null : _savePin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({
    required this.icon,
    required this.title,
    required this.description,
    this.detail,
    this.color,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? detail;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? cardColor(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor(context), size: 20),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: primaryText(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    color: secondaryText(context),
                    height: 1.4,
                    fontSize: 13,
                  ),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 9),
                  Text(
                    detail!,
                    style: TextStyle(
                      color: secondaryText(context),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileItem extends StatelessWidget {
  const ProfileItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: cardColor(context),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        child: ListTile(
          leading: Icon(icon, color: accentColor(context)),
          title: Text(title,
              style: TextStyle(
                  color: primaryText(context), fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          trailing: Icon(Icons.chevron_right, color: secondaryText(context)),
          onTap: onTap,
        ),
      ),
    );
  }
}

enum AttendanceType { checkIn, checkOut }

class ScanScreen extends StatefulWidget {
  const ScanScreen({
    required this.api,
    required this.type,
    super.key,
  });

  final AttendanceApi api;
  final AttendanceType type;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _imagePicker = ImagePicker();

  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _cameraAvailable = false;
  bool _isSubmitting = false;
  bool _locationVerified = false;
  String? _errorMessage;
  String? _locationStatus;
  String _cameraStatus = 'Menyiapkan kamera depan…';

  String get _action =>
      widget.type == AttendanceType.checkIn ? 'Absen masuk' : 'Absen keluar';

  @override
  void initState() {
    super.initState();
    unawaited(_initCamera());
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _cameraStatus =
                'Kamera depan tidak tersedia. Gunakan kamera sistem saat mengambil selfie.';
          });
        }
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
        _cameraAvailable = true;
        _cameraStatus = 'Kamera depan siap untuk mengambil satu selfie.';
      });
    } on Exception catch (error) {
      if (mounted) {
        setState(() {
          _cameraStatus =
              'Kamera in-app tidak tersedia (${error.toString()}). Selfie akan dibuka melalui kamera sistem.';
        });
      }
    }
  }

  Future<String?> _captureSelfie() async {
    final controller = _cameraController;
    if (controller != null && controller.value.isInitialized) {
      try {
        final file = await controller.takePicture();
        return file.path;
      } on Exception {
        // fallback to image picker below
      }
    }
    final selfie = await _imagePicker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 75,
    );
    return selfie?.path;
  }

  Future<Position> _getPositionInsideOffice() async {
    final today = await widget.api.today();
    final office = readObject(today['location']);
    final officeLatitude = readDouble(office['latitude']);
    final officeLongitude = readDouble(office['longitude']);
    final radiusM = readDouble(office['radiusM']);
    if (officeLatitude == null ||
        officeLatitude < -90 ||
        officeLatitude > 90 ||
        officeLongitude == null ||
        officeLongitude < -180 ||
        officeLongitude > 180 ||
        radiusM == null ||
        !radiusM.isFinite ||
        radiusM <= 0) {
      throw const AttendanceApiException(
        'Lokasi dan radius kantor belum tersedia. Hubungi HR sebelum absen.',
      );
    }

    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AttendanceApiException(
        'Aktifkan layanan lokasi untuk melanjutkan absensi.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const AttendanceApiException(
        'Izin lokasi ditolak. Aktifkan izin lokasi presisi di Pengaturan.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    if (!position.latitude.isFinite ||
        position.latitude < -90 ||
        position.latitude > 90 ||
        !position.longitude.isFinite ||
        position.longitude < -180 ||
        position.longitude > 180 ||
        !position.accuracy.isFinite ||
        position.accuracy <= 0) {
      throw const AttendanceApiException(
        'Lokasi GPS belum valid. Aktifkan lokasi presisi dan coba lagi.',
      );
    }
    if (position.isMocked) {
      throw const AttendanceApiException(
        'Lokasi simulasi ditolak. Gunakan GPS perangkat yang sebenarnya.',
      );
    }

    final distanceM = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      officeLatitude,
      officeLongitude,
    );
    if (!distanceM.isFinite) {
      throw const AttendanceApiException(
        'Jarak ke kantor tidak dapat dihitung. Perbarui lokasi GPS dan coba lagi.',
      );
    }
    if (!isWithinOfficeRadius(
      distanceM: distanceM,
      accuracyM: position.accuracy,
      radiusM: radiusM,
    )) {
      throw AttendanceApiException(
        'Anda belum dapat dipastikan berada di area kantor '
        '(jarak ${distanceM.round()} m, akurasi ±${position.accuracy.round()} m, '
        'radius $radiusM m).',
      );
    }
    return position;
  }

  Future<void> _captureAndSubmit() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _locationVerified = false;
      _locationStatus = 'Memeriksa GPS dan radius kantor…';
    });
    try {
      final position = await _getPositionInsideOffice();
      if (mounted) {
        setState(() {
          _locationVerified = true;
          _locationStatus =
              'Lokasi terverifikasi di dalam radius kantor (±${position.accuracy.round()} m).';
        });
      }
      final photoPath = await _captureSelfie();
      if (photoPath == null) return;
      final result = await widget.api.submitAttendance(
        type: widget.type == AttendanceType.checkIn ? 'check_in' : 'check_out',
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyM: position.accuracy,
        isMocked: position.isMocked,
        idempotencyKey: const Uuid().v4(),
        photoPath: photoPath,
      );
      if (!mounted) return;
      final confirmed = await Navigator.of(context).push<Map<String, dynamic>>(
        MaterialPageRoute(
          builder: (_) => ResultScreen(response: result),
        ),
      );
      if (!mounted || confirmed == null) return;
      Navigator.of(context).pop(confirmed);
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _cameraController;
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(_action),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              'Ambil selfie',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: primaryText(context),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Posisikan wajah di tengah bingkai. Satu foto selfie akan digunakan '
              'untuk mencatat kehadiran.',
              style: TextStyle(color: secondaryText(context), height: 1.4),
            ),
            const SizedBox(height: 18),
            Container(
              height: 350,
              decoration: BoxDecoration(
                color: const Color(0xFF172A24),
                borderRadius: BorderRadius.circular(24),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (controller != null && _cameraReady)
                    FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: controller.value.previewSize?.height ?? 1,
                        height: controller.value.previewSize?.width ?? 1,
                        child: CameraPreview(controller),
                      ),
                    )
                  else
                    Center(
                        child: Icon(Icons.person_outline_rounded,
                            size: 132,
                            color: Colors.white.withValues(alpha: 0.3))),
                  Center(
                    child: Container(
                      width: 196,
                      height: 248,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.85),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(120),
                      ),
                    ),
                  ),
                  if (_cameraReady)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.42),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.camera_front_outlined,
                                color: Colors.white, size: 14),
                            SizedBox(width: 6),
                            Text(
                              'KAMERA DEPAN',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _cameraAvailable ? 'Siap untuk selfie' : _cameraStatus,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: cardColor(context),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isDarkTheme(context)
                      ? const Color(0xFF34445B)
                      : const Color(0xFFE9E9E1),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.camera_alt_outlined,
                      color: accentColor(context), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _cameraStatus,
                      style: TextStyle(
                        color: secondaryText(context),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: accentSurface(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    _locationVerified
                        ? Icons.check_circle_outline_rounded
                        : Icons.location_on_outlined,
                    color: _locationVerified
                        ? successColor(context)
                        : accentColor(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            _locationVerified
                                ? 'Dalam radius kantor'
                                : 'Lokasi kantor',
                            style: TextStyle(
                                color: _locationVerified
                                    ? successColor(context)
                                    : accentColor(context),
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 5),
                        Text(_locationStatus ??
                            'GPS dan radius kantor akan diperiksa sebelum selfie.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: dangerSurface(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_errorMessage!,
                    style: TextStyle(color: dangerColor(context))),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSubmitting ? null : _captureAndSubmit,
                icon: _isSubmitting
                    ? SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: onAccentColor(context),
                        ),
                      )
                    : const Icon(Icons.camera_alt_outlined),
                label: Text(
                  _isSubmitting
                      ? 'Memeriksa lokasi...'
                      : 'Ambil selfie & absen',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: accentColor(context),
                  foregroundColor: onAccentColor(context),
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () => showInfo(
                  context,
                  'Kendala kamera atau lokasi',
                  'Pastikan izin kamera dan lokasi presisi aktif, posisi berada di '
                      'radius kantor, dan lokasi kerja akun sudah ditetapkan oleh HR. '
                      'Aplikasi tersambung otomatis ke server absensi.',
                ),
                child: const Text('Ada kendala verifikasi?'),
              ),
            ),
            Text(
              'GPS dan radius kantor tetap divalidasi oleh server.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryText(context), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({required this.response, super.key});

  final Map<String, dynamic> response;

  @override
  Widget build(BuildContext context) {
    final event = readObject(response['event']);
    final attendance = readObject(response['attendance']);
    final location = readObject(response['location']);
    final resultCode = response['status']?.toString() ??
        event['result']?.toString() ??
        'accepted';
    final wasAccepted = resultCode == 'accepted';
    final isCheckIn =
        (event['eventType'] ?? event['type'])?.toString() == 'check_in';
    final lateMinutes = readInt(
      event['lateMinutes'] ?? attendance['lateMinutes'],
    );
    final overtimeMinutes = readInt(
      event['overtimeMinutes'] ?? attendance['overtimeMinutes'],
    );
    final status = wasAccepted
        ? (event['status']?.toString() ??
            (lateMinutes > 0
                ? 'Telat $lateMinutes menit'
                : overtimeMinutes > 0
                    ? 'Lembur $overtimeMinutes menit'
                    : isCheckIn
                        ? 'Tepat waktu'
                        : 'Pulang normal'))
        : attendanceRejectionMessage(resultCode);
    final time = formatWibTime(
      response['serverTime'] ?? event['serverTime'],
    );
    final verificationMode = response['verificationMode']?.toString() ?? 'mock';
    final description = !wasAccepted
        ? 'Absensi ditolak server dan tidak masuk ke riwayat kehadiran.'
        : verificationMode == 'mock'
            ? 'Selfie tersimpan sebagai bukti absensi. Verifikasi wajah tidak dilakukan.'
            : 'Foto selfie dan data kehadiran diproses serta dicatat oleh server.';
    final radiusValue = location['radiusM'];
    final distanceValue = response['distanceM'] ?? event['distanceM'];
    final locationName =
        location['name']?.toString() ?? 'Lokasi kerja terdaftar';

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil absensi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: wasAccepted
                    ? successSurface(context)
                    : dangerSurface(context),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: cardColor(context),
                    child: Icon(
                      wasAccepted
                          ? Icons.check_rounded
                          : Icons.error_outline_rounded,
                      color: wasAccepted
                          ? successColor(context)
                          : dangerColor(context),
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    !wasAccepted
                        ? 'Absensi tidak tercatat'
                        : isCheckIn
                            ? 'Absen masuk berhasil'
                            : 'Absen keluar berhasil',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primaryText(context),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    status,
                    style: TextStyle(
                      color: wasAccepted
                          ? successColor(context)
                          : dangerColor(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(description,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: secondaryText(context))),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor(context),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  DetailRow(
                    label: 'Tanggal',
                    value: formatWibDate(attendance['workDate']),
                  ),
                  const Divider(height: 24),
                  DetailRow(label: 'Waktu server', value: time),
                  const Divider(height: 24),
                  DetailRow(label: 'Lokasi', value: locationName),
                  const Divider(height: 24),
                  DetailRow(
                    label: 'Jarak ke kantor',
                    value: distanceValue == null || radiusValue == null
                        ? 'Diperiksa oleh server'
                        : '${readInt(distanceValue)} m / radius ${readInt(radiusValue)} m',
                  ),
                  const Divider(height: 24),
                  DetailRow(
                    label: 'Foto selfie',
                    value: 'Terkirim bersama absensi',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Selesai',
              onPressed: () => Navigator.of(context).pop(response),
            ),
            const SizedBox(height: 12),
            Text(
              !wasAccepted
                  ? 'Absensi ini tidak muncul di riwayat karena ditolak server.'
                  : verificationMode == 'mock'
                      ? 'Absensi tercatat; mode mock tidak membuktikan identitas wajah.'
                      : 'Kehadiran berhasil dicatat oleh server.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryText(context), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

String attendanceRejectionMessage(String resultCode) {
  const messages = {
    'rejected_verification_unavailable':
        'Verifikasi absensi belum tersedia di server',
    'rejected_accuracy': 'Akurasi GPS terlalu rendah',
    'rejected_mock_location': 'Lokasi emulator/simulasi ditolak',
    'rejected_liveness': 'Verifikasi liveness ditolak',
    'rejected_outside_radius': 'Di luar radius lokasi kerja',
    'rejected_time_window': 'Di luar jam absensi',
    'rejected_duplicate': 'Absensi sudah tercatat',
    'rejected_no_checkin': 'Absen masuk belum tercatat',
  };
  return messages[resultCode] ?? 'Absensi ditolak server';
}

class DetailRow extends StatelessWidget {
  const DetailRow({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
            child:
                Text(label, style: TextStyle(color: secondaryText(context)))),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
                color: primaryText(context), fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    required this.title,
    required this.subtitle,
    required this.description,
    super.key,
  });

  final String title;
  final String subtitle;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                color: primaryText(context),
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 22),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: primaryText(context),
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
        ),
        const SizedBox(height: 8),
        Text(description,
            style: TextStyle(color: secondaryText(context), height: 1.4)),
      ],
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style:
          TextStyle(color: primaryText(context), fontWeight: FontWeight.w700),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: accentColor(context),
          foregroundColor: onAccentColor(context),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        child: Text(label),
      ),
    );
  }
}

void showInfo(BuildContext context, String title, String message) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Mengerti'),
        ),
      ],
    ),
  );
}
