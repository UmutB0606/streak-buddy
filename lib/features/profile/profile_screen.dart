import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../auth/providers/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../partner/screens/partner_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final notifOn = ref.watch(notifProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      color: Theme.of(context).colorScheme.primary,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          _AvatarWidget(user: user),
                          const SizedBox(height: 10),
                          Text(
                            user.displayName,
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            user.email,
                            style: const TextStyle(color: Colors.white60, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Partner kodu
                        _PartnerCodeCard(code: user.partnerCode),
                        const SizedBox(height: 20),

                        _SectionTitle('Hesap'),
                        _SettingsTile(
                          icon: Icons.person_outline,
                          title: 'Ad Soyad',
                          subtitle: user.displayName,
                          onTap: () => _showEditName(context, ref),
                        ),
                        _SettingsTile(
                          icon: Icons.email_outlined,
                          title: 'E-posta Değiştir',
                          subtitle: user.email,
                          onTap: () => _showEditEmail(context),
                        ),
                        const SizedBox(height: 16),

                        _SectionTitle('Uygulama'),
                        _SettingsTile(
                          icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                          title: 'Tema',
                          subtitle: isDark ? 'Koyu tema aktif' : 'Açık tema aktif',
                          trailing: Switch(
                            value: isDark,
                            onChanged: (val) => ref.read(themeProvider.notifier).state =
                                val ? ThemeMode.dark : ThemeMode.light,
                            activeColor: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        _SettingsTile(
                          icon: Icons.notifications_outlined,
                          title: 'Bildirimler',
                          subtitle: notifOn ? 'Aktif' : 'Kapalı',
                          trailing: Switch(
                            value: notifOn,
                            onChanged: (val) => ref.read(notifProvider.notifier).state = val,
                            activeColor: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _SectionTitle('Tehlikeli Alan'),
                        _SettingsTile(
  icon: Icons.delete_forever_rounded,
  title: 'Hesabı Sil',
  subtitle: 'Tüm veriler kalıcı olarak silinir',
  iconColor: Colors.red,
  onTap: () => _showDeleteAccount(context, ref),
),
                        _SettingsTile(
                          icon: Icons.person_remove_outlined,
                          title: 'Partner Bağlantısını Kes',
                          subtitle: "Streakler etkilenmez",
                          iconColor: Colors.orange,
                          onTap: () => _showDisconnect(context, ref),
                        ),
                        const SizedBox(height: 8),

                        OutlinedButton.icon(
                          onPressed: () => _showSignOut(context, ref),
                          icon: const Icon(Icons.logout, color: Colors.red),
                          label: const Text('Çıkış Yap', style: TextStyle(color: Colors.red)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  void _showEditName(BuildContext context, WidgetRef ref) {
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

  void _showEditEmail(BuildContext context) {
    final passCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('E-posta Değiştir'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Güvenlik için mevcut şifreni gir.', style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Mevcut şifre')),
            const SizedBox(height: 8),
            TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Yeni e-posta')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          FilledButton(
            onPressed: () async {
              try {
                final user = FirebaseAuth.instance.currentUser!;
                final cred = EmailAuthProvider.credential(email: user.email!, password: passCtrl.text);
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
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Partner bağlantısı kesildi ✓')),
                );
              } catch (e) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Hata: $e')),
                );
              }
            },
            child: const Text('Kes'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccount(BuildContext context, WidgetRef ref) {
  final passCtrl = TextEditingController();
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hesabı Sil'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Bu işlem geri alınamaz! Tüm veriler silinir.',
            style: TextStyle(color: Colors.red, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: passCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Şifreni gir'),
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () async {
            try {
              final user = FirebaseAuth.instance.currentUser!;
              final cred = EmailAuthProvider.credential(
                email: user.email!,
                password: passCtrl.text,
              );
              await user.reauthenticateWithCredential(cred);
              if (ctx.mounted) Navigator.pop(ctx);
              await ref.read(firebaseServiceProvider).deleteAccount(user.uid);
            } on FirebaseAuthException catch (e) {
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.message ?? 'Hata')),
              );
            }
          },
          child: const Text('Hesabı Sil'),
        ),
      ],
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
}

class _AvatarWidget extends ConsumerStatefulWidget {
  final dynamic user;
  const _AvatarWidget({required this.user});

  @override
  ConsumerState<_AvatarWidget> createState() => _AvatarWidgetState();
}

class _AvatarWidgetState extends ConsumerState<_AvatarWidget> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked == null) return;
    setState(() => _uploading = true);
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
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = widget.user.displayName.isNotEmpty
        ? widget.user.displayName.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'U';

    return GestureDetector(
      onTap: _uploading ? null : _pickAndUpload,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: Colors.white24,
            backgroundImage: widget.user.photoUrl != null ? NetworkImage(widget.user.photoUrl!) : null,
            child: widget.user.photoUrl == null
                ? Text(initials, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))
                : null,
          ),
          Positioned(
            bottom: 0, right: 0,
            child: Container(
              width: 28, height: 28,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: _uploading
                  ? Padding(
                      padding: const EdgeInsets.all(6),
                      child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary),
                    )
                  : Icon(Icons.camera_alt, size: 16, color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartnerCodeCard extends StatelessWidget {
  final String code;
  const _PartnerCodeCard({required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Partner Kodun', style: TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(code, style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 8)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.copy, color: Colors.white),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kod kopyalandı! 📋')),
                  );
                },
              ),
            ],
          ),
          const Text('Bu kodu arkadaşına gönder.', style: TextStyle(color: Colors.white60, fontSize: 12)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      )),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: ListTile(
        leading: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: tileColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: tileColor, size: 20),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: cs.onSurface)),
        subtitle: subtitle != null
            ? Text(subtitle!, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), fontSize: 12))
            : null,
        trailing: trailing ?? (onTap != null ? Icon(Icons.chevron_right, color: cs.onSurface.withValues(alpha: 0.3)) : null),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}