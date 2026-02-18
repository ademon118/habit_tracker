import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:home_widget/home_widget.dart';
import 'pages/home_page.dart';
import 'services/audio_handler.dart';
import 'services/audio_service_ref.dart';
import 'services/widget_data_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
  await initWidgetData();
  audioHandler = await AudioService.init(
    builder: () => HabitTrackerAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.habittracker.channel.audio',
      androidNotificationChannelName: 'Audio playback',
      androidNotificationOngoing: true,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF43A047)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
