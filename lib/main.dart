import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opscare/app/app.dart';
import 'package:opscare/core/services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    FirebaseBootstrap.recordFlutterError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseBootstrap.recordError(error, stack, fatal: true);
    return true;
  };
  await FirebaseBootstrap.initialize();
  runApp(const ProviderScope(child: OpsCareApp()));
}
