// ignore_for_file: unreachable_from_main, explanation: Called via bootstrap.
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:notter/data/audio/datasource/audio_local_datasource.dart';

/// Service that handles audio recording in the background.
/// Initialized via bootstrap but flagged as unreachable by analysis.
class BackgroundRecordingService {
  /// Private constructor to prevent instantiation.
  BackgroundRecordingService._();

  static const String _channelId = 'audio_recording_channel';
  static const int _notificationId = 888;

  /// Initializes the background service and notification channels.
  /// Called from the main application bootstrap.
  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    const channel = AndroidNotificationChannel(
      _channelId,
      'Audio Recording Service',
      description: 'Used for audio recording notifications.',
      importance: Importance.max,
    );

    final notifications = FlutterLocalNotificationsPlugin();

    if (Platform.isAndroid) {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await notifications.initialize(settings: settings);

      await notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: _channelId,
        initialNotificationTitle: 'Notter',
        initialNotificationContent: 'Recording Service',
        foregroundServiceNotificationId: _notificationId,
        foregroundServiceTypes: [AndroidForegroundType.microphone],
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }
}

/// Entry point for the iOS background service.
@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

/// Entry point for the background service (Android/iOS).
@pragma('vm:entry-point')
Future<void> onStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (service is AndroidServiceInstance) {
    // Immediately set as foreground to satisfy microphone requirements
    await service.setAsForegroundService();

    service.on('setAsForeground').listen((event) async {
      await service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) async {
      await service.setAsBackgroundService();
    });
  }

  service.on('stopService').listen((event) async {
    await service.stopSelf();
  });

  final audioDataSource = AudioLocalDataSource();
  var isRecording = false;

  service.on('startRecording').listen((event) async {
    if (isRecording) {
      return;
    }

    final filePath = event?['filePath'] as String?;
    if (filePath == null) {
      return;
    }

    try {
      if (service is AndroidServiceInstance) {
        // Ensure we are in foreground mode before accessing mic
        final isForeground = await service.isForegroundService();
        if (!isForeground) {
          await service.setAsForegroundService();
        }

        await service.setForegroundNotificationInfo(
          title: 'Recording Active',
          content: 'Keep talking! Notter is capturing your voice.',
        );
      }

      await audioDataSource.startRecordingWithRawPath(filePath);
      isRecording = true;

      service.invoke('recordingStatus', {'isRecording': true});
    } on Object catch (e) {
      service.invoke('recordingError', {'error': e.toString()});
    }
  });

  service.on('stopRecording').listen((event) async {
    try {
      final filePath = await audioDataSource.stopRecording();
      isRecording = false;

      if (service is AndroidServiceInstance) {
        // Keep the notification but update text or move to background
        await service.setForegroundNotificationInfo(
          title: 'Notter',
          content: 'Session stopped',
        );
      }

      service.invoke('recordingStopped', {'filePath': filePath});
    } on Object catch (e) {
      service.invoke('recordingError', {'error': e.toString()});
    }
  });

  // Keep-alive heartbeat logging (visible in adb logcat)
  Timer.periodic(const Duration(seconds: 30), (timer) {
    if (service is AndroidServiceInstance) {
      debugPrint('Background Service Running - Recording: $isRecording');
    }
  });
}
