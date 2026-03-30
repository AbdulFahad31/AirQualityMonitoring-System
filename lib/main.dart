import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'utils/theme.dart';
import 'viewmodels/aqi_viewmodel.dart';
import 'viewmodels/route_viewmodel.dart';
import 'views/home_view.dart';
import 'views/search_view.dart';
import 'views/history_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Could not load .env file");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AqiViewModel()),
        ChangeNotifierProvider(create: (_) => RouteViewModel()),
      ],
      child: const AirQualityApp(),
    ),
  );
}

class AirQualityApp extends StatelessWidget {
  const AirQualityApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Air Quality App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeView(),
        '/search': (context) => const SearchView(),
        '/history': (context) => const HistoryView(),
      },
    );
  }
}
