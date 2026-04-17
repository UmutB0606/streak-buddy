import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/firebase_service.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleAuth(bool isRegister) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final authService = ref.read(authServiceProvider);
      final firebaseService = ref.read(firebaseServiceProvider);
      User? user;
      if (isRegister) {
        final cred = await authService.registerWithEmail(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
          displayName: _nameCtrl.text.trim(),
        );
        user = cred.user;
      } else {
        final cred = await authService.signInWithEmail(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
        );
        user = cred.user;
      }
      if (user != null) await firebaseService.createUserIfNotExists(user);
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? 'Bir hata oluştu.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleGoogle() async {
    setState(() => _loading = true);
    try {
      final authService = ref.read(authServiceProvider);
      final firebaseService = ref.read(firebaseServiceProvider);
      final cred = await authService.signInWithGoogle();
      if (cred?.user != null) {
        await firebaseService.createUserIfNotExists(cred!.user!);
      } else {
        _showError('Google girişi iptal edildi.');
      }
    } catch (e) {
      _showError('Google girişi başarısız: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showForgotPassword(BuildContext context) {
  final ctrl = TextEditingController();
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Şifremi Unuttum'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'E-posta adresini gir, şifre sıfırlama linki gönderelim.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'E-posta'),
            autofocus: true,
          ),
          const SnackBar(
  content: Text('Mail gönderildi! Spam klasörünü de kontrol et 📧'),
  duration: Duration(seconds: 4),
)
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
        FilledButton(
          onPressed: () async {
            try {
              await FirebaseAuth.instance.sendPasswordResetEmail(
                email: ctrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Şifre sıfırlama maili gönderildi! 📧')),
              );
            } on FirebaseAuthException catch (e) {
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.message ?? 'Hata oluştu')),
              );
            }
          },
          child: const Text('Gönder'),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                // Logo
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Center(
                    child: Text('🔥', style: TextStyle(fontSize: 32)),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'StreakBuddy',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E)),
                ),
                const Text(
                  'Arkadaşınla birlikte alışkanlık kazan.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 32),

                // Tabs
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.2)),
                  ),
                  child:TabBar(
  controller: _tabController,
  indicator: BoxDecoration(
    color: const Color(0xFF7C3AED),
    borderRadius: BorderRadius.circular(10),
  ),
  indicatorSize: TabBarIndicatorSize.tab,
  labelColor: Colors.white,
  unselectedLabelColor: const Color(0xFF7C3AED),
  dividerColor: Colors.transparent,
  tabs: const [Tab(text: 'Giriş Yap'), Tab(text: 'Kayıt Ol')],
),
                ),
                const SizedBox(height: 24),

                // Tab içerikleri
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  child: ListenableBuilder(
                    listenable: _tabController,
                    builder: (context, _) {
                      return _tabController.index == 0
                          ? _buildLoginForm()
                          : _buildRegisterForm();
                    },
                  ),
                ),

                const SizedBox(height: 24),
                const Row(children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('veya', style: TextStyle(color: Colors.grey)),
                  ),
                  Expanded(child: Divider()),
                ]),
                const SizedBox(height: 16),

                // Google butonu
                OutlinedButton(
                  onPressed: _loading ? null : _handleGoogle,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    side: BorderSide(color: const Color(0xFF7C3AED).withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    backgroundColor: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 24, height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C3AED),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Center(
                          child: Text('G', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text('Google ile devam et', style: TextStyle(color: Color(0xFF1A1A2E), fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
  return Column(
    children: [
      TextFormField(
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
          labelText: 'E-posta',
          prefixIcon: Icon(Icons.email_outlined),
        ),
        validator: (v) => v!.contains('@') ? null : 'Geçerli e-posta gir',
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _passwordCtrl,
        obscureText: true,
        decoration: const InputDecoration(
          labelText: 'Şifre',
          prefixIcon: Icon(Icons.lock_outline),
        ),
        validator: (v) => v!.length >= 6 ? null : 'En az 6 karakter',
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () => _showForgotPassword(context),
          child: const Text('Şifremi Unuttum', style: TextStyle(color: Color(0xFF7C3AED))),
        ),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _loading ? null : () => _handleAuth(false),
        style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
        child: _loading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Text('Giriş Yap', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    ],
  );
}
  Widget _buildRegisterForm() {
    return Column(
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Ad Soyad',
            prefixIcon: Icon(Icons.person_outline),
          ),
          validator: (v) => v!.isNotEmpty ? null : 'İsim gerekli',
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'E-posta',
            prefixIcon: Icon(Icons.email_outlined),
          ),
          validator: (v) => v!.contains('@') ? null : 'Geçerli e-posta gir',
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _passwordCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Şifre',
            prefixIcon: Icon(Icons.lock_outline),
          ),
          validator: (v) => v!.length >= 6 ? null : 'En az 6 karakter',
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _loading ? null : () => _handleAuth(true),
          style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
          child: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Kayıt Ol', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}