import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:notter/data/audio/datasource/audio_local_datasource.dart';

// ignore: unreachable_from_main
class BackgroundRecordingService {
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

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
Future<void> onStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (service is AndroidServiceInstance) {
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
    if (isRecording) return;

    final filePath = event?['filePath'] as String?;
    if (filePath == null) return;

    try {
      await audioDataSource.startRecordingWithRawPath(filePath);
      isRecording = true;

      if (service is AndroidServiceInstance) {
        await service.setForegroundNotificationInfo(
          title: 'Recording Active',
          content: 'Notter is capturing audio...',
        );
      }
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
        await service.setAsBackgroundService();
      }

      service.invoke('recordingStopped', {'filePath': filePath});
    } on Object catch (e) {
      service.invoke('recordingError', {'error': e.toString()});
    }
  });
}
