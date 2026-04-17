import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../features/auth/providers/auth_provider.dart';

final themeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);
final notifProvider = StateProvider<bool>((ref) => true);

class PartnerScreen extends ConsumerStatefulWidget {
  const PartnerScreen({super.key});

  @override
  ConsumerState<PartnerScreen> createState() => _PartnerScreenState();
}

class _PartnerScreenState extends ConsumerState<PartnerScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _ConnectTab(),
          _ProfileTab(),
          _SettingsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.link_outlined),
            selectedIcon: Icon(Icons.link_rounded),
            label: 'Bağlan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Ayarlar',
          ),
        ],
      ),
    );
  }
}

// ─── BAĞLAN TABI ────────────────────────────────────────────────────────────

class _ConnectTab extends ConsumerStatefulWidget {
  const _ConnectTab();

  @override
  ConsumerState<_ConnectTab> createState() => _ConnectTabState();
}

class _ConnectTabState extends ConsumerState<_ConnectTab> {
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final code = _codeCtrl.text.trim();
    if (code.length != 6) {
      setState(() => _error = '6 haneli kod gir.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final currentUser = ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) return;
    final error = await ref.read(firebaseServiceProvider).connectPartner(
      myUid: currentUser.uid,
      partnerCode: code,
    );
    if (mounted) setState(() { _loading = false; _error = error; });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider).valueOrNull;
    final myCode = user?.partnerCode ?? '...';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(child: Text('🔥', style: TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Text('StreakBuddy',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface)),
              ],
            ),
            const SizedBox(height: 32),

            Text('Arkadaşını davet et',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface)),
            const SizedBox(height: 4),
            Text('Kodunu paylaş, birlikte streak başlatın.',
                style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), fontSize: 14)),
            const SizedBox(height: 24),

            // Kendi kodu
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Senin kodun',
                      style: TextStyle(color: cs.onPrimary.withValues(alpha: 0.6), fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(myCode,
                          style: TextStyle(
                              color: cs.onPrimary, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 8)),
                      const Spacer(),
                      IconButton(
                        icon: Icon(Icons.copy_rounded, color: cs.onPrimary),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: myCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Kod kopyalandı! 📋')),
                          );
                        },
                      ),
                    ],
                  ),
                  Text('Bu kodu arkadaşına gönder, o da sana göndersin.',
                      style: TextStyle(color: cs.onPrimary.withValues(alpha: 0.6), fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Text('Arkadaşının kodunu gir',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: cs.onSurface)),
            const SizedBox(height: 12),
            TextField(
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              decoration: InputDecoration(
                hintText: 'ABC123',
                counterText: '',
                errorText: _error,
                filled: true,
                fillColor: cs.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              style: TextStyle(
                  fontSize: 24, letterSpacing: 6, fontWeight: FontWeight.bold, color: cs.onSurface),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loading ? null : _connect,
              style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
              child: _loading
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Bağlan 🤝', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── PROFİL TABI ────────────────────────────────────────────────────────────

class _ProfileTab extends ConsumerStatefulWidget {
  const _ProfileTab();

  @override
  ConsumerState<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<_ProfileTab> {
  bool _avatarLoading = false;

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked == null) return;
    setState(() => _avatarLoading = true);
    try {
      final bytes = await picked.readAsBytes();
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final storageRef = FirebaseStorage.instance.ref().child('avatars/$uid.jpg');
      await storageRef.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      final url = await storageRef.getDownloadURL();
      await FirebaseAuth.instance.currentUser!.updatePhotoURL(url);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil fotoğrafı güncellendi!')),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    } finally {
      if (mounted) setState(() => _avatarLoading = false);
    }
  }

  void _showEditName() {
    final user = ref.read(currentUserProvider).valueOrNull;
    final ctrl = TextEditingController(text: user?.displayName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ad Soyad Güncelle'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Yeni ad'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          FilledButton(
            onPressed: () async {
              await FirebaseAuth.instance.currentUser?.updateDisplayName(ctrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ad güncellendi!')),
              );
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _showEditEmail() {
    final passCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('E-posta Değiştir'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Güvenlik için mevcut şifreni gir.',
                style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mevcut şifre')),
            const SizedBox(height: 8),
            TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Yeni e-posta')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          FilledButton(
            onPressed: () async {
              try {
                final user = FirebaseAuth.instance.currentUser!;
                final cred = EmailAuthProvider.credential(
                    email: user.email!, password: passCtrl.text);
                await user.reauthenticateWithCredential(cred);
                await user.verifyBeforeUpdateEmail(emailCtrl.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Doğrulama maili gönderildi!')),
                );
              } on FirebaseAuthException catch (e) {
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.message ?? 'Hata')),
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
    final cs = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider).valueOrNull;
    final photoUrl = FirebaseAuth.instance.currentUser?.photoURL;
    final displayName = FirebaseAuth.instance.currentUser?.displayName ?? user?.displayName ?? '';
    final email = user?.email ?? '';
    final initials = displayName.isNotEmpty
        ? displayName.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'U';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text('Profil',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface)),
            const SizedBox(height: 24),

            // Avatar
            Center(
              child: GestureDetector(
                onTap: _avatarLoading ? null : _pickAvatar,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: cs.primary.withValues(alpha: 0.15),
                      backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                      child: photoUrl == null
                          ? Text(initials,
                              style: TextStyle(
                                  color: cs.primary, fontSize: 30, fontWeight: FontWeight.bold))
                          : null,
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                        child: _avatarLoading
                            ? const Padding(
                                padding: EdgeInsets.all(6),
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.camera_alt, size: 17, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(displayName,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface)),
            ),
            Center(
              child: Text(email,
                  style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), fontSize: 13)),
            ),
            const SizedBox(height: 28),

            _SectionLabel('Hesap Bilgileri'),
            _Tile(
              icon: Icons.person_outline_rounded,
              title: 'Ad Soyad',
              subtitle: displayName,
              onTap: _showEditName,
            ),
            _Tile(
              icon: Icons.email_outlined,
              title: 'E-posta Değiştir',
              subtitle: email,
              onTap: _showEditEmail,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── AYARLAR TABI ───────────────────────────────────────────────────────────

class _SettingsTab extends ConsumerWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final notifOn = ref.watch(notifProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text('Ayarlar',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface)),
            const SizedBox(height: 24),

            _SectionLabel('Görünüm'),
            _Tile(
              icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              title: 'Tema',
              subtitle: isDark ? 'Koyu tema aktif' : 'Açık tema aktif',
              trailing: Switch(
                value: isDark,
                onChanged: (val) => ref.read(themeProvider.notifier).state =
                    val ? ThemeMode.dark : ThemeMode.light,
                activeColor: cs.primary,
              ),
            ),
            const SizedBox(height: 16),

            _SectionLabel('Bildirimler'),
            _Tile(
              icon: Icons.notifications_outlined,
              title: 'Streak Hatırlatıcısı',
              subtitle: notifOn ? 'Her gün saat 21:00' : 'Kapalı',
              trailing: Switch(
                value: notifOn,
                onChanged: (val) => ref.read(notifProvider.notifier).state = val,
                activeColor: cs.primary,
              ),
            ),
            const SizedBox(height: 16),

            _SectionLabel('Uygulama'),
            _Tile(
              icon: Icons.info_outline_rounded,
              title: 'Hakkında',
              subtitle: 'StreakBuddy v1.0.0',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'StreakBuddy',
                applicationVersion: '1.0.0',
              ),
            ),
            const SizedBox(height: 16),

            _SectionLabel('Tehlikeli Alan'),
_Tile(
  icon: Icons.person_remove_outlined,
  title: 'Partner Bağlantısını Kes',
  subtitle: 'Streakler etkilenmez',
  iconColor: Colors.orange,
  onTap: () => _showDisconnect(context, ref),
),
const SizedBox(height: 16),

            _SectionLabel('Hesap'),
            _Tile(
              icon: Icons.logout_rounded,
              title: 'Çıkış Yap',
              iconColor: Colors.red,
              onTap: () => _showSignOut(context, ref),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Hesabından çıkmak istediğine emin misin?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authServiceProvider).signOut();
            },
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
  }

 void _showDisconnect(BuildContext context, WidgetRef ref) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Partner Bağlantısını Kes'),
      content: const Text('Partnerlik bağlantısı kesilecek. Streakler etkilenmez.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.orange),
          onPressed: () async {
            Navigator.pop(ctx);
            final user = ref.read(currentUserProvider).valueOrNull;
            if (user == null || !user.hasPartner) return;
            try {
              await ref.read(firebaseServiceProvider).disconnectPartner(
                user.uid,
                user.partnerId!,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Partner bağlantısı kesildi ✓')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Hata: $e')),
                );
              }
            }
          },
          child: const Text('Kes'),
        ),
      ],
    ),
  );
}
}

// ─── ORTAK BİLEŞENLER ───────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: TextStyle(color: cs.primary, fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tileColor = iconColor ?? cs.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: ListTile(
        leading: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: tileColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: tileColor, size: 20),
        ),
        title: Text(title,
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: cs.onSurface)),
        subtitle: subtitle != null
            ? Text(subtitle!,
                style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), fontSize: 12))
            : null,
        trailing: trailing ??
            (onTap != null
                ? Icon(Icons.chevron_right, color: cs.onSurface.withValues(alpha: 0.3))
                : null),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}