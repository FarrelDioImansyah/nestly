import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/snackbar_utils.dart';
import '../../../../shared/models/workspace_member_model.dart';
import '../../../../shared/models/workspace_model.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../providers/workspace_providers.dart';

class FamilyMembersPage extends ConsumerWidget {
  const FamilyMembersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(currentWorkspaceProvider);
    final membersAsync = ref.watch(activeWorkspaceMembersProvider);
    final user = ref.watch(currentUserProvider);

    if (workspace == null || workspace.type != WorkspaceType.family) {
      return Scaffold(
        appBar: AppBar(title: const Text('Family Management')),
        body: const Center(child: Text('Please select a Family Workspace first.')),
      );
    }

    // Determine current user's role in this workspace
    final currentUserId = user?.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(workspace.name),
        actions: [
          if (workspace.ownerId == currentUserId)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Delete Family Workspace',
              onPressed: () => _confirmDeleteWorkspace(context, ref),
            ),
        ],
      ),
      body: membersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading members: $err')),
        data: (members) {
          // Find current user's role
          final myMemberRecord = members.firstWhere(
            (m) => m['user_id'] == currentUserId,
            orElse: () => <String, dynamic>{},
          );
          final myRoleString = myMemberRecord['role'] as String?;
          final myRole = myRoleString != null
              ? WorkspaceRole.values.firstWhere((r) => r.name == myRoleString)
              : WorkspaceRole.member;

          final isOwner = myRole == WorkspaceRole.owner;
          final isAdmin = myRole == WorkspaceRole.admin;

          return ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              // ── Invite Section ──────────────────────────────────────────
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Invite Code',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                workspace.id,
                                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton.filled(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: workspace.id));
                              SnackbarUtils.showSuccess(context, 'Invite code copied!');
                            },
                            icon: const Icon(Icons.copy),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Share this code with your family members so they can join this workspace.',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      if (isOwner || isAdmin) ...[
                        const Divider(height: 32),
                        const Text(
                          'Invite via Email',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _showInviteDialog(context, ref),
                          icon: const Icon(Icons.mail_outline),
                          label: const Text('Add Member by Email'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Members List ────────────────────────────────────────────
              const Text(
                'Family Members',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: members.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final member = members[index];
                  final profile = member['profiles'] as Map<String, dynamic>?;
                  final memberId = member['user_id'] as String;
                  final roleString = member['role'] as String;
                  final role = WorkspaceRole.values.firstWhere((r) => r.name == roleString);

                  final name = profile?['full_name'] as String? ?? 'Pending User';
                  final email = profile?['email'] as String? ?? 'No email';
                  final avatarUrl = profile?['avatar_url'] as String?;

                  final isMe = memberId == currentUserId;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                          child: avatarUrl == null ? Text(name[0].toUpperCase()) : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  if (isMe) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text('You', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(email, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                            ],
                          ),
                        ),
                        _RoleChip(role: role),
                        if ((isOwner && !isMe) || (isAdmin && role == WorkspaceRole.member && !isMe)) ...[
                          PopupMenuButton<String>(
                            onSelected: (val) {
                              if (val == 'change_role') {
                                _showChangeRoleDialog(context, ref, memberId, role);
                              } else if (val == 'remove') {
                                _confirmRemoveMember(context, ref, memberId, name);
                              }
                            },
                            itemBuilder: (context) => [
                              if (isOwner)
                                const PopupMenuItem(
                                  value: 'change_role',
                                  child: Text('Change Role'),
                                ),
                              const PopupMenuItem(
                                value: 'remove',
                                child: Text('Remove Member', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ] else if (isMe && !isOwner) ...[
                          IconButton(
                            onPressed: () => _confirmRemoveMember(context, ref, memberId, 'yourself'),
                            icon: const Icon(Icons.logout_rounded, color: Colors.red),
                            tooltip: 'Leave Workspace',
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showInviteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => const _InviteMemberDialog(),
    );
  }

  void _showChangeRoleDialog(BuildContext context, WidgetRef ref, String userId, WorkspaceRole currentRole) {
    showDialog(
      context: context,
      builder: (context) => _ChangeRoleDialog(userId: userId, currentRole: currentRole),
    );
  }

  void _confirmRemoveMember(BuildContext context, WidgetRef ref, String userId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name == 'yourself' ? 'Leave Family' : 'Remove Member'),
        content: Text('Are you sure you want to ${name == 'yourself' ? 'leave this family' : 'remove $name from this family'}?'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.pop();
              ref.read(familyWorkspaceControllerProvider.notifier).removeMember(userId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(name == 'yourself' ? 'Leave' : 'Remove'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteWorkspace(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Family Workspace'),
        content: const Text('Are you sure you want to delete this family workspace? All transactions and categories associated with it will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.pop();
              ref.read(familyWorkspaceControllerProvider.notifier).deleteWorkspace();
              context.pop(); // Pop back to AccountPage
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});
  final WorkspaceRole role;

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (role) {
      case WorkspaceRole.owner:
        color = Colors.purple;
        label = 'Owner';
        break;
      case WorkspaceRole.admin:
        color = Colors.blue;
        label = 'Admin';
        break;
      case WorkspaceRole.member:
        color = Colors.green;
        label = 'Member';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _InviteMemberDialog extends ConsumerStatefulWidget {
  const _InviteMemberDialog();

  @override
  ConsumerState<_InviteMemberDialog> createState() => _InviteMemberDialogState();
}

class _InviteMemberDialogState extends ConsumerState<_InviteMemberDialog> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  WorkspaceRole _role = WorkspaceRole.member;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(familyWorkspaceControllerProvider);

    ref.listen<AsyncValue<void>>(familyWorkspaceControllerProvider, (previous, next) {
      if (next.hasValue && !next.isLoading && previous?.isLoading == true) {
        context.pop();
        SnackbarUtils.showSuccess(context, 'Member invited successfully!');
      } else if (next.hasError && !next.isLoading) {
        SnackbarUtils.showError(context, next.error.toString());
      }
    });

    return AlertDialog(
      title: const Text('Invite Family Member'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) return 'Please enter an email';
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val.trim())) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<WorkspaceRole>(
              initialValue: _role,
              decoration: const InputDecoration(
                labelText: 'Role',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: WorkspaceRole.admin, child: Text('Admin (Can edit transactions)')),
                DropdownMenuItem(value: WorkspaceRole.member, child: Text('Member (Can add transactions only)')),
              ],
              onChanged: (val) => setState(() => _role = val ?? WorkspaceRole.member),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: controllerState.isLoading ? null : () => context.pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: controllerState.isLoading
              ? null
              : () {
                  if (_formKey.currentState!.validate()) {
                    ref.read(familyWorkspaceControllerProvider.notifier).inviteMember(
                          _emailController.text.trim(),
                          _role,
                        );
                  }
                },
          child: controllerState.isLoading
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Invite'),
        ),
      ],
    );
  }
}

class _ChangeRoleDialog extends ConsumerStatefulWidget {
  const _ChangeRoleDialog({required this.userId, required this.currentRole});
  final String userId;
  final WorkspaceRole currentRole;

  @override
  ConsumerState<_ChangeRoleDialog> createState() => _ChangeRoleDialogState();
}

class _ChangeRoleDialogState extends ConsumerState<_ChangeRoleDialog> {
  late WorkspaceRole _role;

  @override
  void initState() {
    super.initState();
    _role = widget.currentRole;
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(familyWorkspaceControllerProvider);

    ref.listen<AsyncValue<void>>(familyWorkspaceControllerProvider, (previous, next) {
      if (next.hasValue && !next.isLoading && previous?.isLoading == true) {
        context.pop();
        SnackbarUtils.showSuccess(context, 'Role updated successfully!');
      } else if (next.hasError && !next.isLoading) {
        SnackbarUtils.showError(context, next.error.toString());
      }
    });

    return AlertDialog(
      title: const Text('Change Role'),
      content: DropdownButtonFormField<WorkspaceRole>(
        initialValue: _role,
        decoration: const InputDecoration(
          labelText: 'Select Role',
          border: OutlineInputBorder(),
        ),
        items: const [
          DropdownMenuItem(value: WorkspaceRole.admin, child: Text('Admin')),
          DropdownMenuItem(value: WorkspaceRole.member, child: Text('Member')),
        ],
        onChanged: (val) => setState(() => _role = val ?? WorkspaceRole.member),
      ),
      actions: [
        TextButton(
          onPressed: controllerState.isLoading ? null : () => context.pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: controllerState.isLoading
              ? null
              : () {
                  ref.read(familyWorkspaceControllerProvider.notifier).updateMemberRole(
                        widget.userId,
                        _role,
                      );
                },
          child: controllerState.isLoading
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save'),
        ),
      ],
    );
  }
}
