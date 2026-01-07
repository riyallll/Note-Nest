import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'navigation_key.dart';

class ConnectivityService extends ChangeNotifier {
  bool _isOnline = true;
  bool _dialogShown = false;

  bool get isOnline => _isOnline;

  ConnectivityService() {
    Connectivity().onConnectivityChanged.listen(_updateStatus);
  }

  /// ✅ UPDATED METHOD (List<ConnectivityResult>)
  void _updateStatus(List<ConnectivityResult> results) {
    final online = !results.contains(ConnectivityResult.none);

    if (!online && !_dialogShown) {
      _showNoInternetDialog();
    }

    if (online && _dialogShown) {
      navigatorKey.currentState?.pop();
      _dialogShown = false;
    }

    _isOnline = online;
    notifyListeners();
  }

  void _showNoInternetDialog() {
    _dialogShown = true;

    Future.microtask(() {
      final context = navigatorKey.currentContext;
      if (context == null) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.red),
              SizedBox(width: 8),
              Text("No Internet"),
            ],
          ),
          content: const Text(
            "Please check your internet connection.\nCached data will be shown.",
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                "Waiting for connection...",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    });
  }
}
