import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../models/post_model.dart';
import '../services/dio_service.dart';

enum DetailsStatus { loading, loaded, error }

class PostDetailsController extends GetxController {
  final DioService dioService;
  PostDetailsController({required this.dioService});

  final status = DetailsStatus.loading.obs;
  final post = Rxn<PostModel>();
  final errorMessage = ''.obs;

  Future<void> load(int id) async {
    try {
      status.value = DetailsStatus.loading;
      errorMessage.value = '';

      final res = await dioService.dio.get('/posts/$id');
      final data = res.data;

      if (data is Map<String, dynamic>) {
        post.value = PostModel.fromJson(data);
        status.value = DetailsStatus.loaded;
      } else {
        throw Exception('Invalid response');
      }
    } on DioException catch (e) {
      errorMessage.value =
          'Failed to load details (${e.response?.statusCode ?? ''})';
      status.value = DetailsStatus.error;
    } catch (_) {
      errorMessage.value = 'Failed to load details';
      status.value = DetailsStatus.error;
    }
  }
}
