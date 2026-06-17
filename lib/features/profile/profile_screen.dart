import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/extensions.dart';
import '../../data/repositories/user_repository.dart';
import '../../providers/auth_provider.dart';
import '../../shared/widgets/app_bar_widget.dart';
import '../../shared/widgets/primary_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: kBg,
      appBar: const AppBarWidget(title: 'Profile', showBack: false),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Avatar(
            name: user?.fullName,
            photoUrl: user?.profilePhotoUrl,
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              user?.fullName ?? 'Guest',
              style: AppTextStyles.headline,
            ),
          ),
          if (user?.googleEmail != null || user?.phoneNumber != null) ...[
            const SizedBox(height: 4),
            Center(
              child: Text(
                user?.googleEmail ?? user?.phoneNumber ?? '',
                style: AppTextStyles.body,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton(
              onPressed: () => _showEditSheet(context, ref),
              style: OutlinedButton.styleFrom(
                foregroundColor: kGreen,
                side: const BorderSide(color: kGreen),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Edit Profile'),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kWarning.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kWarning.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_outlined, color: kWarning, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(AppStrings.kycBanner,
                      style: AppTextStyles.body
                          .copyWith(color: kTextPrimary)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (user?.hasHostProfile == true) ...[
            _Tile(
              icon: Icons.house_outlined,
              label: 'My Listings',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text(AppStrings.hostDashboardPlaceholder)),
              ),
            ),
            const SizedBox(height: 8),
          ],
          _Tile(
            icon: Icons.help_outline,
            label: 'Help & Support',
            onTap: () {},
          ),
          const SizedBox(height: 8),
          _Tile(
            icon: Icons.description_outlined,
            label: 'Terms & Privacy',
            onTap: () {},
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Sign Out',
            color: kError,
            onPressed: () async {
              await ref.read(authProvider.notifier).signOut();
              if (context.mounted) context.go('/auth');
            },
          ),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, WidgetRef ref) {
    final user = ref.read(currentUserProvider);
    final nameCtrl = TextEditingController(text: user?.fullName);
    final bioCtrl = TextEditingController(text: user?.bio);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Profile', style: AppTextStyles.title),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bioCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Bio'),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Save',
              onPressed: () async {
                Navigator.of(ctx).pop();
                final userId = user?.id;
                if (userId == null) return;
                final updated = await UserRepository().updateProfile(
                  userId: userId,
                  fullName: nameCtrl.text.trim(),
                  bio: bioCtrl.text.trim(),
                );
                ref.read(authProvider.notifier).updateUser(updated);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? name;
  final String? photoUrl;

  const _Avatar({this.name, this.photoUrl});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircleAvatar(
        radius: 44,
        backgroundColor: kGreen.withOpacity(0.1),
        backgroundImage:
            photoUrl != null ? CachedNetworkImageProvider(photoUrl!) : null,
        child: photoUrl == null
            ? Text(
                name?.initials ?? '?',
                style: const TextStyle(
                    color: kGreen,
                    fontSize: 28,
                    fontWeight: FontWeight.bold),
              )
            : null,
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Tile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: kTextPrimary),
      title: Text(label, style: AppTextStyles.bodyPrimary),
      trailing: const Icon(Icons.chevron_right, color: kTextSecondary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: kBorder),
      ),
      tileColor: kSurface,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}
