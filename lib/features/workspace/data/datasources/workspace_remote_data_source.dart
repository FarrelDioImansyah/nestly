import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/constants/app_constants.dart';
import '../../../../shared/models/workspace_model.dart';

/// Remote data source for workspace operations.
class WorkspaceRemoteDataSource {
  /// Creates a [WorkspaceRemoteDataSource].
  const WorkspaceRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// Fetches all workspaces that the user belongs to.
  Future<List<WorkspaceModel>> getUserWorkspaces(String userId) async {
    final response = await _client
        .from(AppConstants.tableWorkspaces)
        .select('''
          *,
          ${AppConstants.tableWorkspaceMembers}!inner(user_id)
        ''')
        .eq('${AppConstants.tableWorkspaceMembers}.user_id', userId)
        .order('created_at', ascending: true);

    return (response as List).map((json) {
      final Map<String, dynamic> data = Map<String, dynamic>.from(json as Map);
      data.remove(AppConstants.tableWorkspaceMembers);
      return WorkspaceModel.fromJson(data);
    }).toList();
  }

  /// Creates a personal workspace with default categories for a new user.
  Future<WorkspaceModel> createPersonalWorkspace({
    required String userId,
    String name = 'My Finance',
  }) async {
    // Generate UUID client-side — this way we NEVER need to SELECT
    // from the database during creation, bypassing all RLS timing issues.
    final workspaceId = const Uuid().v4();
    final now = DateTime.now().toUtc();

    // 1. Insert Workspace with explicit ID
    try {
      await _client.from(AppConstants.tableWorkspaces).insert({
        'id': workspaceId,
        'name': name,
        'type': 'personal',
        'owner_id': userId,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });
    } on PostgrestException catch (e) {
      // ignore: avoid_print
      print('DEBUG POSTGREST ERROR ON WORKSPACE INSERT: code=${e.code} message=${e.message} details=${e.details} hint=${e.hint}');
      rethrow;
    }

    // 2. Insert owner into members
    await _client.from(AppConstants.tableWorkspaceMembers).insert({
      'workspace_id': workspaceId,
      'user_id': userId,
      'role': 'owner',
    });

    // 3. Seed default categories
    await _client.from(AppConstants.tableCategories).insert([
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Food & Drinks',    'type': 'expense', 'icon': '🍔', 'color': '#FF6B6B', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Transport',        'type': 'expense', 'icon': '🚗', 'color': '#4ECDC4', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Shopping',         'type': 'expense', 'icon': '🛍️', 'color': '#45B7D1', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Bills',            'type': 'expense', 'icon': '💡', 'color': '#96CEB4', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Health',           'type': 'expense', 'icon': '🏥', 'color': '#FFEAA7', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Entertainment',    'type': 'expense', 'icon': '🎬', 'color': '#DDA0DD', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Other Expense',    'type': 'expense', 'icon': '📦', 'color': '#B0B0B0', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Salary',           'type': 'income',  'icon': '💼', 'color': '#55A3FF', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Freelance',        'type': 'income',  'icon': '💻', 'color': '#FF9F43', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Investment',       'type': 'income',  'icon': '📈', 'color': '#10AC84', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Other Income',     'type': 'income',  'icon': '💰', 'color': '#5F27CD', 'is_default': true},
    ]);

    // 4. Return a WorkspaceModel built from local data — no SELECT needed!
    return WorkspaceModel(
      id: workspaceId,
      name: name,
      type: WorkspaceType.personal,
      ownerId: userId,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Creates a new Family Workspace and adds the owner to members.
  Future<WorkspaceModel> createFamilyWorkspace({
    required String name,
    required String ownerId,
  }) async {
    final workspaceId = const Uuid().v4();
    final now = DateTime.now().toUtc();

    // 1. Insert Workspace with explicit UUID
    await _client.from(AppConstants.tableWorkspaces).insert({
      'id': workspaceId,
      'name': name,
      'type': 'family',
      'owner_id': ownerId,
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });

    // 2. Insert owner into members
    await _client.from(AppConstants.tableWorkspaceMembers).insert({
      'workspace_id': workspaceId,
      'user_id': ownerId,
      'role': 'owner',
    });

    // 3. (Optional) Seed default categories for family, similar to personal
    await _client.from(AppConstants.tableCategories).insert([
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Groceries', 'type': 'expense', 'icon': '🛒', 'color': '#FF6B6B', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Utilities', 'type': 'expense', 'icon': '💡', 'color': '#96CEB4', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Education', 'type': 'expense', 'icon': '📚', 'color': '#4ECDC4', 'is_default': true},
      {'id': const Uuid().v4(), 'workspace_id': workspaceId, 'name': 'Family Income', 'type': 'income', 'icon': '💰', 'color': '#55A3FF', 'is_default': true},
    ]);

    return WorkspaceModel(
      id: workspaceId,
      name: name,
      type: WorkspaceType.family,
      ownerId: ownerId,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Fetches all members of a workspace, including their profile details.
  Future<List<Map<String, dynamic>>> getWorkspaceMembers(String workspaceId) async {
    final response = await _client
        .from(AppConstants.tableWorkspaceMembers)
        .select('''
          *,
          profiles:user_id(full_name, email, avatar_url)
        ''')
        .eq('workspace_id', workspaceId)
        .order('joined_at', ascending: true);

    return (response as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// Adds a user to a workspace by searching their email.
  Future<void> inviteMemberByEmail({
    required String workspaceId,
    required String email,
    required String role,
  }) async {
    // 1. Find user by email
    final userResponse = await _client
        .from(AppConstants.tableProfiles)
        .select('id')
        .eq('email', email.trim().toLowerCase())
        .maybeSingle();

    if (userResponse == null) {
      throw Exception('User with email $email not found.');
    }

    final userId = userResponse['id'] as String;

    // 2. Add as member
    await _client
        .from(AppConstants.tableWorkspaceMembers)
        .insert({
          'workspace_id': workspaceId,
          'user_id': userId,
          'role': role,
        });
  }

  /// Joins a workspace directly using a Workspace ID/Code.
  Future<WorkspaceModel> joinWorkspaceWithCode({
    required String workspaceId,
    required String userId,
  }) async {
    // Check if workspace exists
    final workspaceResponse = await _client
        .from(AppConstants.tableWorkspaces)
        .select()
        .eq('id', workspaceId.trim())
        .maybeSingle();

    if (workspaceResponse == null) {
      throw Exception('Workspace not found. Check the code and try again.');
    }

    final workspace = WorkspaceModel.fromJson(workspaceResponse);

    // Add to members as default 'member' role
    await _client
        .from(AppConstants.tableWorkspaceMembers)
        .insert({
          'workspace_id': workspace.id,
          'user_id': userId,
          'role': 'member',
        });

    return workspace;
  }

  /// Updates a member's role.
  Future<void> updateMemberRole({
    required String workspaceId,
    required String userId,
    required String role,
  }) async {
    await _client
        .from(AppConstants.tableWorkspaceMembers)
        .update({'role': role})
        .eq('workspace_id', workspaceId)
        .eq('user_id', userId);
  }

  /// Removes a member from a workspace.
  Future<void> removeMember({
    required String workspaceId,
    required String userId,
  }) async {
    await _client
        .from(AppConstants.tableWorkspaceMembers)
        .delete()
        .eq('workspace_id', workspaceId)
        .eq('user_id', userId);
  }

  /// Deletes a workspace entirely.
  Future<void> deleteWorkspace(String workspaceId) async {
    await _client
        .from(AppConstants.tableWorkspaces)
        .delete()
        .eq('id', workspaceId);
  }
}
