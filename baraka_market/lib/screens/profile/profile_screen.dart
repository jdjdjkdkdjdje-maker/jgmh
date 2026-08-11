import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_bottom_nav.dart';

/// Profil sahifasi: foydalanuvchi ma'lumotlari va sozlamalar menyusi.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil'), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 28, backgroundColor: AppColors.primaryLight, child: Icon(Icons.person, color: AppColors.primary, size: 28)),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(auth.firstName ?? 'Mehmon', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text(auth.phone ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _MenuTile(icon: Icons.receipt_long_outlined, title: 'Mening buyurtmalarim'),
          const _MenuTile(icon: Icons.location_on_outlined, title: 'Manzillarim'),
          const _MenuTile(icon: Icons.credit_card_outlined, title: "To'lov usullarim"),
          const _MenuTile(icon: Icons.card_giftcard_outlined, title: 'Bonus va sovg\'a kartalari'),
          const _MenuTile(icon: Icons.local_offer_outlined, title: 'Promo kodlarim'),
          const _MenuTile(icon: Icons.notifications_outlined, title: 'Bildirishnomalar'),
          const _MenuTile(icon: Icons.language_outlined, title: 'Til / Язык / Language'),
          const _MenuTile(icon: Icons.dark_mode_outlined, title: "Qorong'i mavzu"),
          const _MenuTile(icon: Icons.headset_mic_outlined, title: 'Yordam markazi'),
          _MenuTile(
            icon: Icons.logout,
            title: 'Chiqish',
            color: AppColors.error,
            onTap: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? color;
  final VoidCallback? onTap;
  const _MenuTile({required this.icon, required this.title, this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color ?? AppColors.textSecondary),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: color)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
      onTap: onTap ?? () {},
    );
  }
}
