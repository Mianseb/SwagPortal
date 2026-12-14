import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

abstract interface class ConnectivityService {
  bool get isOnline;
  Stream<bool> get status;
}

final class ConnectivityServiceImpl implements ConnectivityService {
  ConnectivityServiceImpl(this._connectivity) {
    _subscription = _connectivity.onConnectivityChanged.listen(_onChanged);
    _refresh();
  }

  final Connectivity _connectivity;
  final _controller = StreamController<bool>.broadcast();
  late final StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _isOnline = true;

  @override
  bool get isOnline => _isOnline;

  @override
  Stream<bool> get status => _controller.stream;

  Future<void> _refresh() async {
    final result = await _connectivity.checkConnectivity();
    _onChanged(result);
  }

  void _onChanged(List<ConnectivityResult> result) {
    final online = result.any((item) => item != ConnectivityResult.none);
    if (online == _isOnline) return;
    _isOnline = online;
    _controller.add(online);
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    await _controller.close();
  }
}
