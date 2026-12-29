import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// iOS, or the user in the Live Activity, ends the background work that
/// Mekuru's [channel] began.
Future<void> endBackgroundWork([
  MethodChannel channel = const MethodChannel('mekuru/background_work'),
]) => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
    .handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(const MethodCall('expired')),
      (_) {},
    );
