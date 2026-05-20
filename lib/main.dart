import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noor_al_tarikh/app_theme.dart';
import 'package:noor_al_tarikh/audio_player_provider.dart';
import 'package:noor_al_tarikh/main_scaffold.dart';
import 'package:provider/provider.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.noor.al.tarikh.channel.audio',
    androidNotificationChannelName: 'Audio Playback',
    androidNotificationOngoing: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AudioPlayerProvider()..init(),
      child: MaterialApp(
        title: 'Noor Al-Tarikh',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MainScaffold(),
      ),
    );
  }
}