import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We can safely get the current user because the AuthGate ensures
    // this screen is only shown when a user is logged in.
    final user = FirebaseAuth.instance.currentUser;

    final name = user?.displayName ?? 'Anonymous';
    final email = user?.email ?? 'No email';
    final avatarUrl = user?.photoURL;

    const bg = Color(0xFF6B6B6B);
    const tileColor = Color(0xFF737373);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
          children: [
            // Header section
            Row(
              children: [
                const Icon(Icons.more_horiz, color: Colors.white70),
                const Spacer(),
                Container(
                  width: 56, height: 56, clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(.25), blurRadius: 10, offset: const Offset(0, 6))]),
                  child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                const Text('Color Mix Lab', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: .2)),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 16),

            // Profile card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: tileColor.withOpacity(.85), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  Container(
                    width: 56, height: 56, clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(.25), blurRadius: 8, offset: const Offset(0, 4))]),
                    child: avatarUrl != null
                        ? Image.network(avatarUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black26, child: Icon(Icons.person, color: Colors.white, size: 40)))
                        : const ColoredBox(color: Colors.black26, child: Icon(Icons.person, color: Colors.white, size: 40)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(email, style: const TextStyle(color: Colors.white70), overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Action buttons
            _SettingButton(label: 'Manage account', onTap: () => _toast(context, 'This feature is not yet implemented.')),
            // The sign out button now has a very simple and direct function.
            _SettingButton(label: 'Sign Out', icon: Icons.logout, onTap: () => _confirmSignOut(context)),
            _SettingButton(label: 'Enable synchronization', icon: Icons.sync, onTap: () => _toast(context, 'This feature is not yet implemented.')),
            _SettingButton(label: 'Subscribe now', icon: Icons.credit_card, onTap: () => _toast(context, 'This feature is not yet implemented.')),
          ],
        ),
      ),
    );
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFF6B6B6B), behavior: SnackBarBehavior.floating),
    );
  }

  // This method is now much simpler.
  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes')),
        ],
      ),
    );

    if (confirmed == true) {
      // Simply signing out will trigger the AuthGate to rebuild the app
      // to the logged-out state. No navigation code is needed here.
      await GoogleSignIn().signOut();
      await FirebaseAuth.instance.signOut();
    }
  }
}

// A reusable button widget for the settings screen.
class _SettingButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _SettingButton({required this.label, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(color: const Color(0xFF737373).withOpacity(.85), borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
              Icon(icon ?? Icons.chevron_right, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}
