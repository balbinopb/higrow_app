import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:higrow/app/constants/api_endpoints.dart';
import 'package:higrow/app/core/utils/logger.dart';

import 'app/routes/app_pages.dart';

Future<void> main() async {
  // Must run before loading assets (dotenv reads .env from the asset bundle).
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  if (ApiEndpoints.baseUrl.isEmpty) {
    logger.e('API_URL is missing from .env: all network requests will fail.');
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const HiGrowApp());
}

class HiGrowApp extends StatelessWidget {
  const HiGrowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'HiGrow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    );
  }
}
