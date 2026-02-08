import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:posts_app/app/services/cached_service.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final box = await Hive.openBox('cacheBox');
  final cacheService = CacheService(box);

  runApp(MyApp(cacheService: cacheService));
}

class MyApp extends StatelessWidget {
  final CacheService cacheService;
  const MyApp({super.key, required this.cacheService});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.posts,
      getPages: AppPages.pages(cacheService),
      theme: ThemeData(useMaterial3: true),
    );
  }
}
