import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

typedef NotificationTapCallback = void Function(String payload);

/// 统一通知服务：
/// - Android / iOS 真机：通过 flutter_local_notifications 发送高优先级系统通知，点击后回调直达接单页
/// - Web 浏览器预览：自动走应用内顶部仿真系统通知横幅回调
class NotificationService {
  static const String _channelId = 'sgsafety_emergency_400m';
  static const String _channelName = 'sgsafety 400m Emergency Alerts';
  static const String nearbyAlertPayload = 'sos_nearby_400m';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  NotificationTapCallback? _onTap;

  Future<void> init({required NotificationTapCallback onTap}) async {
    _onTap = onTap;
    if (kIsWeb || _initialized) return;

    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );

      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            _onTap?.call(payload);
          }
        },
      );

      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();

      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      final launchPayload = launchDetails?.notificationResponse?.payload;
      if ((launchDetails?.didNotificationLaunchApp ?? false) &&
          launchPayload != null &&
          launchPayload.isNotEmpty) {
        _onTap?.call(launchPayload);
      }

      _initialized = true;
    } catch (_) {
      // 测试环境或不支持原生通知通道的平台静默降级
    }
  }

  /// 触发一条高优先级 400m 求助通知；若当前为 Web 或未初始化原生插件，返回 false 让 UI 展示仿真系统横幅
  Future<bool> showNearbyEmergencyNotification({
    required String title,
    required String body,
    String payload = nearbyAlertPayload,
  }) async {
    if (kIsWeb || !_initialized) {
      return false;
    }

    try {
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'High-priority cardiac arrest volunteer alerts within 400m radius',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'sgsafety emergency alert',
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );

      await _plugin.show(
        4001,
        title,
        body,
        details,
        payload: payload,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
