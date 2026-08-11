import 'package:flutter/services.dart';

/// Bridge between Flutter and Android native layer via MethodChannel
class SelectionService {
  static const MethodChannel _channel =
      MethodChannel('com.circlenoteai/selection');

  static const EventChannel _eventChannel =
      EventChannel('com.circlenoteai/selection_events');

  /// Request all required permissions from Android
  static Future<Map<String, bool>> requestPermissions() async {
    try {
      final result = await _channel.invokeMethod<Map>('requestSelectionPermissions');
      return (result ?? {}).map((k, v) => MapEntry(k.toString(), v as bool));
    } on PlatformException catch (e) {
      throw Exception('Permission request failed: ${e.message}');
    }
  }

  /// Check current permission status
  static Future<Map<String, bool>> checkPermissions() async {
    try {
      final result = await _channel.invokeMethod<Map>('checkPermissionStatus');
      return (result ?? {}).map((k, v) => MapEntry(k.toString(), v as bool));
    } on PlatformException catch (e) {
      throw Exception('Permission check failed: ${e.message}');
    }
  }

  /// Start the selection overlay (called from QS Tile on native side)
  static Future<void> startSelection() async {
    try {
      await _channel.invokeMethod('startSelection');
    } on PlatformException catch (e) {
      throw Exception('Failed to start selection: ${e.message}');
    }
  }

  /// Stream of selection events from Android
  /// Each event is a Map with keys: 'type', 'text', 'sourceApp', 'errorCode', 'message'
  static Stream<Map<String, dynamic>> get selectionEvents =>
      _eventChannel.receiveBroadcastStream().map((event) {
        if (event is Map) {
          return event.map((k, v) => MapEntry(k.toString(), v));
        }
        return <String, dynamic>{'type': 'unknown'};
      });
}
