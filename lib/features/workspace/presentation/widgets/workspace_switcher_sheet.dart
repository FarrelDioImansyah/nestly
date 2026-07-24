import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/snackbar_utils.dart';
import '../../../../shared/models/workspace_model.dart';
import '../providers/workspace_providers.dart';

class WorkspaceSwitcherSheet extends ConsumerWidget {
  const WorkspaceSwitcherSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspacesAsync = ref.watch(userWorkspacesProvider);
    final activeId = ref.watch(activeWorkspaceIdProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const Text(
              'Select Workspace',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            workspacesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error loading workspaces: $err')),
              data: (workspaces) {
                return Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: workspaces.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final workspace = workspaces[index];
                      final isActive = workspace.id == activeId;
                      final isFamily = workspace.type == WorkspaceType.family;

                      return InkWell(
                        onTap: () async {
                          await ref.read(activeWorkspaceIdProvider.notifier).switchWorkspace(workspace.id);
                          if (context.mounted) context.pop();
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isActive
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outlineVariant,
                              width: isActive ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            color: isActive
                                ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.1)
                                : null,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isFamily ? Icons.group_outlined : Icons.person_outline,
                                color: isActive
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      workspace.name,
                                      style: TextStyle(
                                        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                        color: isActive
                                            ? Theme.of(context).colorScheme.primary
                                            : Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isFamily ? 'Family Workspace' : 'Personal Workspace',
                                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                              if (isActive)
                                Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const Divider(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.pop();
                      _showCreateFamilyDialog(context);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create Family'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.pop();
                      _showJoinFamilyDialog(context);
                    },
                    icon: const Icon(Icons.group_add_outlined),
                    label: const Text('Join Family'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateFamilyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _CreateFamilyDialog(),
    );
  }

  void _showJoinFamilyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _JoinFamilyDialog(),
    );
  }
}

class _CreateFamilyDialog extends ConsumerStatefulWidget {
  const _CreateFamilyDialog();

  @override
  ConsumerState<_CreateFamilyDialog> createState() => _CreateFamilyDialogState();
}

class _CreateFamilyDialogState extends ConsumerState<_CreateFamilyDialog> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(familyWorkspaceControllerProvider);

    ref.listen<AsyncValue<void>>(familyWorkspaceControllerProvider, (previous, next) {
      if (next.hasValue && !next.isLoading && previous?.isLoading == true) {
        context.pop();
        SnackbarUtils.showSuccess(context, 'Family workspace created!');
      } else if (next.hasError && !next.isLoading) {
        SnackbarUtils.showError(context, next.error.toString());
      }
    });

    return AlertDialog(
      title: const Text('Create Family Workspace'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Family/Workspace Name',
            border: OutlineInputBorder(),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'Please enter a workspace name';
            }
            return null;
          },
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
                    ref.read(familyWorkspaceControllerProvider.notifier).createWorkspace(_nameController.text.trim());
                  }
                },
          child: controllerState.isLoading
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Create'),
        ),
      ],
    );
  }
}

class _JoinFamilyDialog extends ConsumerStatefulWidget {
  const _JoinFamilyDialog();

  @override
  ConsumerState<_JoinFamilyDialog> createState() => _JoinFamilyDialogState();
}

class _JoinFamilyDialogState extends ConsumerState<_JoinFamilyDialog> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(familyWorkspaceControllerProvider);

    ref.listen<AsyncValue<void>>(familyWorkspaceControllerProvider, (previous, next) {
      if (next.hasValue && !next.isLoading && previous?.isLoading == true) {
        context.pop();
        SnackbarUtils.showSuccess(context, 'Successfully joined family workspace!');
      } else if (next.hasError && !next.isLoading) {
        SnackbarUtils.showError(context, next.error.toString());
      }
    });

    return AlertDialog(
      title: const Text('Join Family Workspace'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _codeController,
          decoration: const InputDecoration(
            labelText: 'Workspace Code/ID',
            border: OutlineInputBorder(),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return 'Please enter the code';
            }
            return null;
          },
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
                    ref.read(familyWorkspaceControllerProvider.notifier).joinWorkspace(_codeController.text.trim());
                  }
                },
          child: controllerState.isLoading
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Join'),
        ),
      ],
    );
  }
}
