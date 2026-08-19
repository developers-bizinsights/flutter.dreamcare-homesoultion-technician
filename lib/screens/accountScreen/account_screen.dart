import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/network/secureStorage/token_storage.dart';
import '../../utils/AppTextStyles.dart';
import '../../utils/constants.dart';
import '../../utils/session_manager.dart';
import '../../utils/utils.dart';
import '../../utils/widgets.dart';
import '../authentication/login_screen.dart';
import '../changePassword/change_password_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String _version = '';

  String get _fullName => SessionManager().userName;
  String get _email    => SessionManager().userEmail;
  String get _role     => SessionManager().userRole;

  String get _initials {
    final parts = _fullName.trim().split(' ');
    return parts.take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();
  }

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => _version = info.version);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Account',
              style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 2),
            Text(
              'Manage your profile',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
      body: Padding(

        padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // ── Profile card ─────────────────────────────────
            _shadowCard(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _avatarCircle(_initials),
                  const SizedBox(height: 10),
                  Text(
                    _fullName.isNotEmpty ? _fullName : 'Technician',
                    style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  if (_role.isNotEmpty) _roleBadge(_role),
                  // const SizedBox(height: 12),
                  // Divider(height: 0, thickness: 0.5, color: Colors.grey.shade100),
                  const SizedBox(height: 10),
                  if (_email.isNotEmpty)
                    // _infoRow(Icons.mail_outline_rounded, _email),
                  // const SizedBox(height: 4),
                  _infoRow(Icons.phone_outlined, SessionManager().userMob),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Account ──────────────────────────────────────
            _sectionLabel('ACCOUNT'),
            _shadowCard(
              child: _menuItem(
                iconData: Icons.lock_outline_rounded,
                iconBg: const Color(0xFFE6F1FB),
                iconColor: secondaryBlue,
                label: 'Change password',
                subtitle: 'Update your login password',
                onTap: () => navigateTo(context, ChangePasswordScreen.builder()),
              ),
            ),

            const SizedBox(height: 16),

            /*// ── Support ───────────────────────────────────────
            _sectionLabel('SUPPORT'),
            _shadowCard(
              child: Column(
                children: [
                  _menuItem(
                    iconData: Icons.help_outline_rounded,
                    iconBg: const Color(0xFFFFF5E4),
                    iconColor: const Color(0xFFDE8E07),
                    label: 'Help & support',
                    subtitle: 'FAQs and contact us',
                    onTap: () {},
                  ),
                  _menuDivider(),
                  _menuItem(
                    iconData: Icons.description_outlined,
                    iconBg: const Color(0xFFF1EFE8),
                    iconColor: const Color(0xFF5F5E5A),
                    label: 'Terms & privacy',
                    subtitle: 'Legal and privacy policy',
                    onTap: () {},
                  ),
                ],
              ),
            ),*/

            Spacer(),

            // ── Logout ────────────────────────────────────────
            _shadowCard(
              child: _menuItem(
                iconData: Icons.logout_rounded,
                iconBg: const Color(0xFFFFF0F0),
                iconColor: const Color(0xFFEF2E2E),
                label: 'Log out',
                labelColor: const Color(0xFFEF2E2E),
                showChevron: false,
                onTap: () => showLogoutDialog(context),
              ),
            ),

            const SizedBox(height: 28),

            // ── Version ───────────────────────────────────────
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 22, height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F1FB),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(Icons.home_outlined,
                          size: 13, color: secondaryBlue),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'DreamCare Technician',
                      style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Version $_version',
                  style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.grey.shade400, fontSize: 11),
                ),
                SizedBox(height: 48)
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────

  Widget _shadowCard({required Widget child}) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(blurRadius: 8, color: Colors.black.withAlpha(13)),
      ],
    ),
    child: child,
  );

  Widget _sectionLabel(String label) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 8),
    child: Text(
      label,
      style: AppTextStyles.bodySmall.copyWith(
        fontSize: 11,
        color: Colors.grey,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    ),
  );

  Widget _menuDivider() => Divider(
      height: 0, thickness: 0.5,
      color: Colors.grey.shade100,
      indent: 14, endIndent: 14);

  Widget _avatarCircle(String initials) => Container(
    width: 72, height: 72,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: const Color(0xFFE6F1FB),
      border: Border.all(color: const Color(0xFFB5D4F4), width: 2.5),
    ),
    alignment: Alignment.center,
    child: Text(
      initials.isNotEmpty ? initials : '?',
      style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0C447C)),
    ),
  );

  Widget _roleBadge(String role) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFE6F1FB),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      capitalize(role),
      style: AppTextStyles.bodySmall.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: secondaryBlue),
    ),
  );

  Widget _infoRow(IconData icon, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 6),
        Text(value,
            style: AppTextStyles.bodySmall
                .copyWith(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _menuItem({
    required IconData iconData,
    required Color iconBg,
    required Color iconColor,
    required String label,
    String? subtitle,
    Color? labelColor,
    bool showChevron = true,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(9)),
                child: Icon(iconData, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w500,
                            color: labelColor)),
                    if (subtitle != null)
                      Text(subtitle,
                          style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
              if (showChevron)
                Icon(Icons.chevron_right,
                    size: 18, color: Colors.grey.shade400),
            ],
          ),
        ),
      );

  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.logout_rounded,
                    color: Color(0xFFEF2E2E), size: 28),
              ),
              const SizedBox(height: 16),
              Text('Log out',
                  style: AppTextStyles.h2
                      .copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to log out from your account?',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding:
                        const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel',
                          style: AppTextStyles.bodyLarge
                              .copyWith(fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: primaryButton(() {
                      Navigator.pop(context);
                      SessionManager().clear();
                      TokenStorage.clear();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => LoginScreen.builder()),
                            (route) => false,
                      );
                    }, label: 'Log out'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}