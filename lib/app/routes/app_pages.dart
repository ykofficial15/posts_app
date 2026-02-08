import 'package:get/get.dart';
import 'package:posts_app/app/services/cached_service.dart';
import '../controllers/post_details_controller.dart';
import '../controllers/posts_controller.dart';
import '../services/dio_service.dart';
import '../views/post_details_view.dart';
import '../views/posts_view.dart';
import 'app_routes.dart';

class AppPages {
  static final dioService = DioService();

  static List<GetPage> pages(CacheService cacheService) => [
    GetPage(
      name: AppRoutes.posts,
      page: () => const PostsView(),
      binding: BindingsBuilder(() {
        Get.put(
          PostsController(dioService: dioService, cacheService: cacheService),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.details,
      page: () => const PostDetailsView(),
      binding: BindingsBuilder(() {
        Get.put(PostDetailsController(dioService: dioService));
      }),
    ),
  ];
}
