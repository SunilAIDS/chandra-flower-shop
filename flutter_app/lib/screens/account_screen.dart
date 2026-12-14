import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../state/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'admin_screen.dart';
import 'login_screen.dart';

/// Account — gradient profile hero, settings / help groups, admin entry,
/// logout confirmation and version. Orders live in the Orders tab.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  bool _savingProfile = false;
  bool _savingPassword = false;
  String? _profileMessage;
  String? _passwordMessage;

  bool _notifications = true;
  int _orderCount = 0;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user;
    if (user != null) {
      _nameController.text = user.name;
      _locationController.text = user.location;
    }
    _loadOrderCount();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadOrderCount() async {
    final token = await ApiService.getToken();
    if (token == null) return;
    try {
      final orders = await ApiService.getMyOrders(token);
      if (!mounted) return;
      setState(() => _orderCount = orders.length);
    } catch (_) {}
  }

  Future<bool> _saveProfile() async {
    final user = context.read<UserProvider>().user;
    if (user == null) return false;
    setState(() => _savingProfile = true);
    try {
      final updated = await ApiService.updateProfile(
        await ApiService.getToken() ?? '',
        _nameController.text.trim(),
        _locationController.text.trim().isNotEmpty
            ? _locationController.text.trim()
            : user.location,
      );
      if (!mounted) return false;
      context.read<UserProvider>().user = updated;
      setState(() {
        _savingProfile = false;
        _locationController.text = updated.location;
      });
      return true;
    } catch (_) {
      if (mounted) setState(() => _savingProfile = false);
      return false;
    }
  }

  /// Password validation logic preserved from the previous implementation.
  Future<bool> _savePassword() async {
    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() => _passwordMessage = 'New passwords do not match!');
      return false;
    }
    if (_newPasswordController.text.isEmpty) {
      setState(() => _passwordMessage = 'Please enter a new password.');
      return false;
    }
    setState(() => _savingPassword = true);
    try {
      await ApiService.changePassword(
        await ApiService.getToken() ?? '',
        _oldPasswordController.text,
        _newPasswordController.text,
      );
      if (!mounted) return false;
      setState(() {
        _savingPassword = false;
        _oldPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        _passwordMessage = 'Password updated successfully!';
      });
      return true;
    } catch (_) {
      if (mounted) {
        setState(() {
          _savingPassword = false;
          _passwordMessage = 'Failed to update password. Check old password.';
        });
      }
      return false;
    }
  }

  Future<void> _logout() async {
    await ApiService.clearToken();
    if (!mounted) return;
    context.read<UserProvider>().user = null;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
        ),
        title: Text('Log out?', style: AppText.headlineMd()),
        content: Text(
          'You will need to sign in again to browse and place orders.',
          style: AppText.body(color: AppColors.textSecondary),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Cancel',
                  height: 44,
                  onPressed: () => Navigator.pop(ctx, false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  label: 'Log out',
                  height: 44,
                  onPressed: () => Navigator.pop(ctx, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed == true) await _logout();
  }

  // ------------------------------------------------------- bottom sheets

  void _openEditProfileSheet() {
    _profileMessage = null;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) {
          Future<void> save() async {
            final ok = await _saveProfile();
            if (!mounted) return;
            setSheet(() {});
            if (ok) {
              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated')),
                );
              }
            } else {
              setState(() => _profileMessage = 'Failed to update profile.');
              setSheet(() {});
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 20,
              bottom: MediaQuery.viewInsetsOf(sheetCtx).bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edit profile', style: AppText.headlineMd()),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  style: AppText.body(),
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _locationController,
                  style: AppText.body(),
                  decoration: const InputDecoration(labelText: 'Location (e.g. salem)'),
                ),
                if (_profileMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(_profileMessage!, style: AppText.caption(color: AppColors.error)),
                ],
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Save profile',
                  loading: _savingProfile,
                  onPressed: save,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openChangePasswordSheet() {
    _passwordMessage = null;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) {
          Future<void> save() async {
            final ok = await _savePassword();
            if (!mounted) return;
            setSheet(() {});
            if (ok) {
              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password updated successfully!')),
                );
              }
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 20,
              bottom: MediaQuery.viewInsetsOf(sheetCtx).bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Change password', style: AppText.headlineMd()),
                const SizedBox(height: 16),
                TextField(
                  controller: _oldPasswordController,
                  obscureText: true,
                  style: AppText.body(),
                  decoration: const InputDecoration(labelText: 'Old password'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _newPasswordController,
                  obscureText: true,
                  style: AppText.body(),
                  decoration: const InputDecoration(labelText: 'New password'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  style: AppText.body(),
                  decoration: const InputDecoration(labelText: 'Confirm new password'),
                ),
                if (_passwordMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _passwordMessage!,
                    style: AppText.caption(
                      color: _passwordMessage == 'Password updated successfully!'
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Update password',
                  loading: _savingPassword,
                  onPressed: save,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------- widgets

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final buffer = StringBuffer();
    for (final p in parts) {
      if (p.isEmpty) continue;
      buffer.write(p[0].toUpperCase());
      if (buffer.length >= 2) break;
    }
    return buffer.isEmpty ? '?' : buffer.toString();
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Widget _statValue(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppText.titleLg(color: Colors.white)),
          const SizedBox(height: 2),
          Text(label, style: AppText.caption(color: Colors.white.withValues(alpha: 0.8))),
        ],
      ),
    );
  }

  Widget _settingsRow({
    required IconData icon,
    required Color bg,
    required Color fg,
    required String label,
    String? subtitle,
    Color? subtitleColor,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppText.body()),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppText.caption(color: subtitleColor ?? AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _group(List<Widget> rows) {
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) {
        children.add(const Divider(height: 1, color: AppColors.border));
      }
      children.add(rows[i]);
    }
    return AppCard(padding: EdgeInsets.zero, child: Column(children: children));
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: PetalBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _profileCard(user.name, user.email, user.location),
            const SizedBox(height: 16),
            _group([
              _settingsRow(
                icon: Icons.person,
                bg: AppColors.primaryContainer,
                fg: AppColors.onPrimaryContainer,
                label: 'Profile details',
                onTap: _openEditProfileSheet,
              ),
              _settingsRow(
                icon: Icons.lock_outline,
                bg: AppColors.primaryContainer,
                fg: AppColors.onPrimaryContainer,
                label: 'Change password',
                onTap: _openChangePasswordSheet,
              ),
              _settingsRow(
                icon: Icons.home_filled,
                bg: AppColors.secondaryContainer,
                fg: AppColors.onSecondaryContainer,
                label: 'Saved addresses',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text('2', style: AppText.label(fontSize: 12)),
                ),
              ),
              _settingsRow(
                icon: Icons.notifications,
                bg: AppColors.accentOrangeContainer,
                fg: AppColors.onAccentOrangeContainer,
                label: 'Notifications',
                trailing: Switch(
                  value: _notifications,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setState(() => _notifications = v),
                ),
              ),
              _settingsRow(
                icon: Icons.favorite,
                bg: AppColors.secondaryContainer,
                fg: AppColors.onSecondaryContainer,
                label: 'Favourites',
              ),
            ]),
            const SizedBox(height: 16),
            _group([
              _settingsRow(
                icon: Icons.chat,
                bg: AppColors.successContainer,
                fg: AppColors.onSuccessContainer,
                label: 'Contact support',
                subtitle: 'WhatsApp',
                subtitleColor: AppColors.success,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('WhatsApp support: +91 98765 43210')),
                ),
              ),
              _settingsRow(
                icon: Icons.help,
                bg: AppColors.surfaceSubtle,
                fg: AppColors.textPrimary,
                label: 'FAQ',
              ),
              _settingsRow(
                icon: Icons.local_florist,
                bg: AppColors.primaryContainer,
                fg: AppColors.onPrimaryContainer,
                label: 'About Chandra Flower Shop',
              ),
              _settingsRow(
                icon: Icons.star,
                bg: AppColors.accentOrangeContainer,
                fg: AppColors.onAccentOrangeContainer,
                label: 'Rate the app',
              ),
            ]),
            if (user.role == 'admin') ...[
              const SizedBox(height: 16),
              AppCard(
                padding: EdgeInsets.zero,
                child: _settingsRow(
                  icon: Icons.admin_panel_settings,
                  bg: AppColors.primaryContainer,
                  fg: AppColors.onPrimaryContainer,
                  label: 'Admin Dashboard',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminScreen()),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            AppCard(
              onTap: _confirmLogout,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.errorContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.logout, size: 18, color: AppColors.onErrorContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Log out',
                      style: AppText.label(fontSize: 15, color: AppColors.onErrorContainer),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: AppColors.onErrorContainer,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(child: Text('v2.0.0', style: AppText.mono(color: AppColors.textSecondary))),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _profileCard(String name, String email, String location) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.signatureGradient,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadow.elevatedCta,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(
                  _initials(name),
                  style: AppText.headlineMd(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppText.headlineMd(color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: AppText.caption(color: Colors.white.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _openEditProfileSheet,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on, size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              location.isEmpty ? 'Salem' : _cap(location),
                              style: AppText.caption(color: Colors.white.withValues(alpha: 0.9)),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.edit, size: 14, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
              ),
            ),
            child: Row(
              children: [
                _statValue('$_orderCount', 'Orders'),
                Container(
                  width: 1,
                  height: 36,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                _statValue('3', 'Favourites'),
                Container(
                  width: 1,
                  height: 36,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                _statValue('\u20b98.4k', 'Saved'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
