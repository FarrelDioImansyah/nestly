import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/constants/app_constants.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/models/workspace_model.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../../workspace/presentation/providers/workspace_providers.dart';
import '../../../workspace/presentation/widgets/workspace_switcher_sheet.dart';
import '../providers/account_providers.dart';
import 'package:intl/intl.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';

/// The Account / Profile page.
class AccountPage extends ConsumerWidget {
  /// Creates an [AccountPage].
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final currentWorkspace = ref.watch(currentWorkspaceProvider);
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Hero Header ─────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: _ProfileHeader(
                displayName: profileAsync.valueOrNull?.displayName ?? user?.email?.split('@').first ?? 'User',
                email: user?.email ?? '',
                avatarUrl: profileAsync.valueOrNull?.avatarUrl,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit Profile',
                onPressed: () => _showEditProfileSheet(context, ref, profileAsync.valueOrNull?.displayName),
              ),
            ],
          ),

          // ── Content ─────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                // Active Workspace
                if (currentWorkspace != null) ...[
                  const _SectionTitle('Active Workspace'),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        builder: (context) => const WorkspaceSwitcherSheet(),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: _WorkspaceCard(workspace: currentWorkspace),
                  ),
                  const SizedBox(height: 24),
                ],

                // Account Summary
                const _SectionTitle('Account Summary'),
                const SizedBox(height: 8),
                summaryAsync.when(
                  data: (summary) {
                    if (summary == null) return const Text('No summary available.');
                    return _SettingsCard(
                      children: [
                        _SummaryTile(title: 'Current Balance', amount: currencyFormatter.format(summary.currentBalance), color: Theme.of(context).colorScheme.primary),
                        _SummaryTile(title: 'Total Income', amount: currencyFormatter.format(summary.totalIncome), color: Colors.green),
                        _SummaryTile(title: 'Total Expense', amount: currencyFormatter.format(summary.totalExpense), color: Colors.red),
                        _SummaryTile(title: 'Total Savings', amount: currencyFormatter.format(summary.currentBalance), color: Colors.blue),
                      ],
                    );
                  },
                  loading: () => const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
                  error: (err, _) => Padding(padding: const EdgeInsets.all(16), child: Text('Error: $err')),
                ),
                const SizedBox(height: 24),

                // Family Workspace Settings (only if type is family)
                if (currentWorkspace != null && currentWorkspace.type == WorkspaceType.family) ...[
                  const _SectionTitle('Family Management'),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.people_outline,
                        title: 'Family Members',
                        subtitle: 'Invite and manage roles',
                        onTap: () {
                          context.pushNamed(AppRoutes.familyName);
                        },
                      ),
                      _SettingsTile(
                        icon: Icons.copy_rounded,
                        title: 'Copy Invite Code',
                        subtitle: currentWorkspace.id,
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: currentWorkspace.id));
                          SnackbarUtils.showSuccess(context, 'Invite code copied!');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                // Settings
                const _SectionTitle('Settings'),
                const SizedBox(height: 8),
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.palette_outlined,
                      title: 'Theme',
                      subtitle: 'System Default',
                      onTap: () => SnackbarUtils.showInfo(context, 'Coming soon!'),
                    ),
                    _SettingsTile(
                      icon: Icons.language_outlined,
                      title: 'Language',
                      subtitle: 'Bahasa Indonesia',
                      onTap: () => SnackbarUtils.showInfo(context, 'Coming soon!'),
                    ),
                    _SettingsTile(
                      icon: Icons.currency_exchange,
                      title: 'Currency',
                      subtitle: 'IDR (Indonesian Rupiah)',
                      onTap: () => SnackbarUtils.showInfo(context, 'Coming soon!'),
                    ),
                    _SettingsTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      subtitle: 'Manage push notifications',
                      onTap: () => SnackbarUtils.showInfo(context, 'Coming soon!'),
                    ),
                    _SettingsTile(
                      icon: Icons.category_outlined,
                      title: 'Categories',
                      subtitle: 'Manage transaction categories',
                      onTap: () => SnackbarUtils.showInfo(context, 'Coming soon!'),
                    ),
                    _SettingsTile(
                      icon: Icons.download_outlined,
                      title: 'Export Data',
                      subtitle: 'Export to CSV, Excel, PDF',
                      onTap: () => _showExportDialog(context, ref),
                    ),
                    _SettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy',
                      subtitle: 'Privacy policy and data control',
                      onTap: () => SnackbarUtils.showInfo(context, 'Coming soon!'),
                    ),
                    _SettingsTile(
                      icon: Icons.info_outline,
                      title: 'About',
                      subtitle: 'App Version ${AppConstants.appVersion}',
                      onTap: () => SnackbarUtils.showInfo(context, 'Nestly - Personal Expense Tracker'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Security
                const _SectionTitle('Security'),
                const SizedBox(height: 8),
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.logout_rounded,
                      title: 'Logout',
                      iconColor: Colors.red,
                      titleColor: Colors.red,
                      onTap: () {
                        ref.read(profileControllerProvider.notifier).signOut();
                      },
                    ),
                    _SettingsTile(
                      icon: Icons.delete_forever_outlined,
                      title: 'Delete Account',
                      iconColor: Colors.red,
                      titleColor: Colors.red,
                      onTap: () => _showDeleteAccountConfirmation(context),
                    ),
                  ],
                ),
                const SizedBox(height: 48),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context, WidgetRef ref, String? currentName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _EditProfileSheet(currentDisplayName: currentName ?? ''),
    );
  }

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(supabaseClientProvider).auth.signOut();
              } catch (e) {
                if (context.mounted) {
                  SnackbarUtils.showError(context, 'Failed to sign out: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

// ── Sub-Widgets ──────────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.displayName,
    required this.email,
    this.avatarUrl,
  });

  final String displayName;
  final String email;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 48),
          CircleAvatar(
            radius: 44,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
            child: avatarUrl == null
                ? Text(
                    displayName.isEmpty ? 'U' : displayName[0].toUpperCase(),
                    style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceCard extends StatelessWidget {
  const _WorkspaceCard({required this.workspace});
  final WorkspaceModel workspace;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.folder_outlined, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(workspace.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  workspace.type == WorkspaceType.personal ? 'Personal Workspace' : 'Family Workspace',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('Active', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) const Divider(height: 1, indent: 56),
          ],
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
    this.titleColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? iconColor;
  final Color? titleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w500, color: titleColor)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.title,
    required this.amount,
    required this.color,
  });

  final String title;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _showExportDialog(BuildContext context, WidgetRef ref) async {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Export Data'),
      content: const Text('Select a format to export your transaction data.'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            _exportCSV(context, ref);
          },
          child: const Text('CSV'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            SnackbarUtils.showInfo(context, 'Excel Export Coming Soon!');
          },
          child: const Text('Excel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            SnackbarUtils.showInfo(context, 'PDF Export Coming Soon!');
          },
          child: const Text('PDF'),
        ),
      ],
    ),
  );
}

Future<void> _exportCSV(BuildContext context, WidgetRef ref) async {
  SnackbarUtils.showInfo(context, 'Generating CSV...');
  final csvStr = await ref.read(exportControllerProvider.notifier).exportData();
  if (csvStr != null && context.mounted) {
    try {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/transactions_export.csv');
      await file.writeAsString(csvStr);
      await Share.shareXFiles([XFile(file.path)], text: 'Transaction Export');
    } catch (e) {
      if (context.mounted) SnackbarUtils.showError(context, 'Failed to save/share file');
    }
  } else if (context.mounted) {
    SnackbarUtils.showError(context, 'Failed to generate CSV');
  }
}

void _showDeleteAccountConfirmation(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
      content: const Text('Are you sure you want to delete your account? This action cannot be undone and will permanently delete all your data (Placeholder).'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            SnackbarUtils.showInfo(context, 'Account Deletion Coming Soon!');
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

// ── Edit Profile Bottom Sheet ────────────────────────────────────────────────

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({required this.currentDisplayName});
  final String currentDisplayName;

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  late final TextEditingController _nameController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentDisplayName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(profileControllerProvider);

    ref.listen<AsyncValue<void>>(profileControllerProvider, (previous, next) {
      if (next.hasValue && !next.isLoading && previous?.isLoading == true) {
        Navigator.pop(context);
        SnackbarUtils.showSuccess(context, 'Profile updated!');
      } else if (next.hasError && !next.isLoading) {
        SnackbarUtils.showError(context, next.error.toString());
      }
    });

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Display Name',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) return 'Name cannot be empty';
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controllerState.isLoading
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          ref.read(profileControllerProvider.notifier).updateProfile(
                                displayName: _nameController.text.trim(),
                              );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: controllerState.isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
