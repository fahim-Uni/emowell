import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';
import 'theme/app_theme.dart';
import 'models/mood_entry.dart';
import 'services/api_constants.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/mood_storage.dart';
import 'routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(MoodEntryAdapter());
  await MoodStorage.instance.init();
  await AuthService.instance.init();
  runApp(const EmoWellApp());
  unawaited(_wakeUpBackend());
}

Future<void> _wakeUpBackend() async {
  final stopwatch = Stopwatch()..start();
  developer.log(
    'Wake-up ping: GET ${ApiConstants.home}',
    name: 'EmoWell',
  );
  try {
    final message = await ApiService.instance.home();
    developer.log(
      'Wake-up ping: OK in ${stopwatch.elapsedMilliseconds}ms'
      '${message == null ? '' : ' ($message)'}',
      name: 'EmoWell',
    );
  } catch (e) {
    developer.log(
      'Wake-up ping: failed in ${stopwatch.elapsedMilliseconds}ms: $e',
      name: 'EmoWell',
      error: e,
    );
  }
}

class EmoWellApp extends StatelessWidget {
  const EmoWellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Emo Well',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
      builder: (context, child) {
        return Center(
          child: SizedBox(
            width: 400,
            child: child,
          ),
        );
      },
    );
  }
}
