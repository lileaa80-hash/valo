import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCard,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: const Text('KELUAR?'),
        content: const Text('Kamu harus login lagi untuk masuk.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: kRed)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await ApiService.logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
      (route) => false,
    );
  }

  Widget _row(String k, String v) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k,
              style: const TextStyle(
                  fontSize: 10, color: Colors.white38, letterSpacing: 2)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(v,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = ApiService.user;
    if (u == null) {
      return const Center(child: Text('Belum login'));
    }

    final initial = u.name.isEmpty ? '?' : u.name[0].toUpperCase();
    final since = (u.createdAt ?? '').length >= 10
        ? u.createdAt!.substring(0, 10)
        : '-';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('// PROFILE',
            style: TextStyle(color: kRed, fontSize: 10, letterSpacing: 2)),
        const Text('OPERATOR',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 3)),
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: kCard,
              shape: BoxShape.circle,
              border: Border.all(color: kRed, width: 2),
            ),
            child: Text(
              initial,
              style: const TextStyle(
                  fontSize: 42, fontWeight: FontWeight.w800, color: kRed),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            u.name.toUpperCase(),
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 3),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(u.email,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
        ),
        const SizedBox(height: 28),
        Container(
          decoration: BoxDecoration(
            color: kCard,
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              _row('NAMA', u.name),
              _row('EMAIL', u.email),
              _row('BERGABUNG', since),
              _row('STATUS', 'ACTIVE'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('LOGOUT',
                style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 3)),
            style: OutlinedButton.styleFrom(
              foregroundColor: kRed,
              side: const BorderSide(color: kRed),
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero),
            ),
          ),
        ),
      ],
    );
  }
}