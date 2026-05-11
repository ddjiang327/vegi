import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/app_store.dart';
import 'theme/app_theme.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  await AppStore.instance.load();
  runApp(const BalconyVeggiesApp());
}

class BalconyVeggiesApp extends StatelessWidget {
  const BalconyVeggiesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Balcony Garden',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainShell(),
    );
  }
}
