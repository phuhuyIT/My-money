import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'notification_regex_engine.dart';

class AndroidNotificationBridge {
  AndroidNotificationBridge();

  static const _methodChannel =
      MethodChannel('com.mymoney.app/notifications');
  static const _eventChannel =
      EventChannel('com.mymoney.app/notification_events');

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  Future<bool> isPermissionGranted() async {
    if (!isSupported) return false;
    try {
      final granted =
          await _methodChannel.invokeMethod<bool>('isPermissionGranted');
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openNotificationAccessSettings() async {
    if (!isSupported) return;
    try {
      await _methodChannel.invokeMethod<void>('openNotificationAccessSettings');
    } catch (_) {
      // Ignore if platform doesn't support it
    }
  }

  Future<void> syncAllowedPackages(List<String> packages) async {
    if (!isSupported) return;
    try {
      await _methodChannel.invokeMethod<void>(
        'setAllowedPackages',
        {'packages': packages},
      );
    } catch (_) {
      // Ignore if channel unavailable
    }
  }

  Future<List<RawNotificationEvent>> drainPendingEvents() async {
    if (!isSupported) return const [];
    try {
      final rawList =
          await _methodChannel.invokeMethod<List<dynamic>>('drainPendingEvents');
      if (rawList == null || rawList.isEmpty) return const [];
      return rawList
          .whereType<Map<dynamic, dynamic>>()
          .map(RawNotificationEvent.fromChannelMap)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Stream<RawNotificationEvent> liveEvents() {
    if (!isSupported) return const Stream.empty();
    return _eventChannel
        .receiveBroadcastStream()
        .where((event) => event is Map<dynamic, dynamic>)
        .map(
          (event) =>
              RawNotificationEvent.fromChannelMap(event as Map<dynamic, dynamic>),
        );
  }
}
