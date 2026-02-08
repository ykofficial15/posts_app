import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/post_details_controller.dart';

class PostDetailsView extends GetView<PostDetailsController> {
  const PostDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final int id = Get.arguments as int;
    final scheme = Theme.of(context).colorScheme;

    // Load once when page opens
    controller.load(id);

    return Scaffold(
      appBar: AppBar(
        title: Text('Post #$id'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                scheme.secondary,
                scheme.primaryContainer.withOpacity(0.9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Obx(() {
        switch (controller.status.value) {
          case DetailsStatus.loading:
            return const Center(child: CircularProgressIndicator());

          case DetailsStatus.error:
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value.isEmpty
                          ? 'Failed to load details'
                          : controller.errorMessage.value,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => controller.load(id),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );

          case DetailsStatus.loaded:
            final p = controller.post.value!;
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFF7F0), Color(0xFFF3F6FF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: scheme.primary),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            p.body,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(color: scheme.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _MetaChip(
                        label: 'User ID',
                        value: '${p.userId}',
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 10),
                      _MetaChip(
                        label: 'Post ID',
                        value: '${p.id}',
                        color: scheme.secondary,
                      ),
                    ],
                  ),
                ],
              ),
            );
        }
      }),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetaChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
