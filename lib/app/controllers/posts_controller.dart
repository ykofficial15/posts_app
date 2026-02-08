import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:posts_app/app/services/cached_service.dart';
import '../models/post_model.dart';
import '../services/dio_service.dart';

enum PostsStatus { loading, loaded, empty, error }

class PostsController extends GetxController {
  final DioService dioService;
  final CacheService cacheService;

  PostsController({required this.dioService, required this.cacheService});

  final posts = <PostModel>[].obs;
  final status = PostsStatus.loading.obs;
  final errorMessage = ''.obs;

  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  final scrollController = ScrollController();

  static const int _limit = 20;
  int _page = 1;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);

    _loadFromCacheThenRefresh();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _loadFromCacheThenRefresh() {
    final cachedJson = cacheService.getCachedPostsJsonIfFresh();
    if (cachedJson != null && cachedJson.isNotEmpty) {
      posts.assignAll(PostModel.listFromJson(cachedJson));
      status.value = PostsStatus.loaded;
    }
    refreshList();
  }

  Future<void> refreshList() async {
    try {
      status.value = PostsStatus.loading;
      errorMessage.value = '';
      _page = 1;
      hasMore.value = true;

      final res = await dioService.dio.get(
        '/posts',
        queryParameters: {'_page': _page, '_limit': _limit},
      );

      final data = res.data;
      final list = data is List ? PostModel.listFromJson(data) : <PostModel>[];

      posts.assignAll(list);

      if (posts.isEmpty) {
        status.value = PostsStatus.empty;
      } else {
        status.value = PostsStatus.loaded;
      }

      hasMore.value = list.length == _limit;

      // cache first page only
      await cacheService.cachePostsJson(list.map((e) => e.toJson()).toList());
    } on DioException catch (e) {
      final msg = _dioErrorToMessage(e);
      errorMessage.value = msg;

      // if we already have content, keep it and show snack in UI
      status.value = posts.isEmpty ? PostsStatus.error : PostsStatus.loaded;
    } catch (_) {
      errorMessage.value = 'Something went wrong';
      status.value = posts.isEmpty ? PostsStatus.error : PostsStatus.loaded;
    }
  }

  Future<void> loadMore() async {
    if (!hasMore.value || isLoadingMore.value) return;

    try {
      isLoadingMore.value = true;

      final nextPage = _page + 1;
      final res = await dioService.dio.get(
        '/posts',
        queryParameters: {'_page': nextPage, '_limit': _limit},
      );

      final data = res.data;
      final list = data is List ? PostModel.listFromJson(data) : <PostModel>[];

      if (list.isEmpty) {
        hasMore.value = false;
      } else {
        _page = nextPage;
        posts.addAll(list);
        hasMore.value = list.length == _limit;
      }
    } on DioException catch (e) {
      errorMessage.value = _dioErrorToMessage(e);
    } catch (_) {
      errorMessage.value = 'Failed to load more';
    } finally {
      isLoadingMore.value = false;
    }
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final pos = scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      loadMore();
    }
  }

  String _dioErrorToMessage(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Connection timeout';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'No internet connection';
    }
    final code = e.response?.statusCode;
    if (code != null && code >= 500) return 'Server error ($code)';
    return 'Request failed';
  }
}
