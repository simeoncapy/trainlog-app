import 'package:flutter/foundation.dart';
import 'package:trainlog_app/core/providers/user_list_provider.dart';
import 'package:trainlog_app/core/services/api/user_list_api.dart';

/// Why a change to a tag, a ticket or a friendship did not go through.
class UserListFailure {
  const UserListFailure(this.error, {this.code});

  final UserListError error;

  /// The server's own reason, when it gave one (`tagInviteExists`…).
  final String? code;
}

/// What the controllers of the tag, ticket and friend screens share: they follow a
/// provider, and run one change at a time.
abstract class UserListController extends ChangeNotifier {
  UserListController(this._source) {
    _source.addListener(sourceChanged);
  }

  final Listenable _source;
  bool _disposed = false;
  bool _busy = false;
  UserListFailure? _failure;

  /// A change is on its way to the server.
  bool get isBusy => _busy;

  /// Why the last change failed; null when it succeeded.
  UserListFailure? get failure => _failure;

  bool get isDisposed => _disposed;

  /// The provider changed.
  @protected
  void sourceChanged() => notify();

  @protected
  void notify() {
    if (!_disposed) notifyListeners();
  }

  /// Runs [change] and says whether it succeeded ([failure] says why not).
  /// Does nothing while another change is running.
  @protected
  Future<bool> run(Future<void> Function() change) async {
    if (_busy) return false;
    _busy = true;
    _failure = null;
    notify();
    try {
      await change();
    } catch (e) {
      debugPrint('⚠️ Change refused: $e');
      _failure = UserListFailure(
        userListErrorOf(e),
        code: e is UserListActionException ? e.code : null,
      );
    }
    _busy = false;
    notify();
    return _failure == null;
  }

  @override
  void dispose() {
    _disposed = true;
    _source.removeListener(sourceChanged);
    super.dispose();
  }
}
