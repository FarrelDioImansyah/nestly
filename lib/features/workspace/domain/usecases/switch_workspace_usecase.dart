import '../../../../app/constants/app_constants.dart';
import '../../../../services/local_storage/local_storage_service.dart';

/// Use case for switching the active workspace.
///
/// This does not communicate with the backend; it simply updates the local
/// preference for which workspace is currently active. The Riverpod providers
/// will react to this change and update the UI accordingly.
class SwitchWorkspaceUseCase {
  /// Creates a [SwitchWorkspaceUseCase].
  const SwitchWorkspaceUseCase(this._localStorage);

  final LocalStorageService _localStorage;

  /// Switches the active workspace to [workspaceId].
  Future<void> execute(String workspaceId) async {
    await _localStorage.setString(AppConstants.keyActiveWorkspaceId, workspaceId);
  }
}
