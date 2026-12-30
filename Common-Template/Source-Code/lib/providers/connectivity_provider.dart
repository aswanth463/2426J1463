import 'package:material_ui/material_ui.dart';

/// Tracks whether Filevia is operating in offline mode (either due to
/// user-enabled Offline-Only Mode in Settings or no network connectivity)
/// and provides user-facing messages for online-only services/links.
class ConnectivityProvider extends ChangeNotifier {
  ConnectivityProvider({
    bool isOnline = false,
    bool offlineOnlyMode = true,
  }) : super() {
    _isOnline = isOnline;
    _offlineOnlyMode = offlineOnlyMode;
  }

  late bool _isOnline;
  late bool _offlineOnlyMode;
  bool _isDisposed = false;

  bool get isOnline => _isOnline;

  bool get offlineOnlyMode => _offlineOnlyMode;

  /// Effective offline state: true when Offline-Only Mode is enabled or
  /// the device has no active internet connection.
  bool get isOffline => _offlineOnlyMode || !_isOnline;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  void setOnline(bool online) {
    if (_isOnline == online) return;
    _isOnline = online;
    _safeNotify();
  }

  void setOfflineOnlyMode(bool enabled) {
    if (_offlineOnlyMode == enabled) return;
    _offlineOnlyMode = enabled;
    _safeNotify();
  }

  /// Message shown when copying or attempting to open an external `.gov.in`
  /// portal link.
  String officialLinkMessage(String domain) {
    if (_offlineOnlyMode) {
      return 'Offline-Only Mode is active. Copied $domain — connect to the internet to open this official portal.';
    }
    if (!_isOnline) {
      return 'No internet connection. Copied $domain — open it in your browser once online.';
    }
    return 'Copied official link: $domain (opens in external browser).';
  }
}
