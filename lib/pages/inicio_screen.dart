import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_tecnico/routes/routes.dart';
import '../providers/posts_provider.dart';
import '../widgets/widgets.dart';

class InicioScreen extends ConsumerStatefulWidget {
  const InicioScreen({super.key});

  @override
  ConsumerState<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends ConsumerState<InicioScreen> {
  
  @override
  Widget build(BuildContext context) {
    // Usar providers de Riverpod
    final postsState = ref.watch(allPostsProvider);
    final paginatedPosts = ref.watch(paginatedPostsProvider);
    final hasMorePosts = ref.watch(hasMorePostsProvider);

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Inicio',
        showLogout: true,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(allPostsProvider.notifier).refreshPosts();
            ref.read(paginationProvider.notifier).resetPagination();
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                
                // Saludo de bienvenida
                const WelcomeCard(
                  title: '¡Bienvenido!',
                  subtitle: 'Has iniciado sesión correctamente',
                ),
                
                const SizedBox(height: 24),
                const SectionTitle(
                  title: 'Posts recientes',
                  icon: Icons.article_outlined,
                ),
                const SizedBox(height: 16),
                
                // Widget de lista de posts con estados
                PostListWidget(
                  posts: paginatedPosts,
                  isLoading: postsState.isLoading,
                  isLoadingMore: postsState.isLoadingMore,
                  hasMorePosts: hasMorePosts,
                  errorMessage: postsState.errorMessage,
                  onRefresh: () async {
                    await ref.read(allPostsProvider.notifier).refreshPosts();
                    ref.read(paginationProvider.notifier).resetPagination();
                  },
                  onLoadMore: () async {
                    if (hasMorePosts) {
                      ref.read(paginationProvider.notifier).nextPage();
                      await ref.read(allPostsProvider.notifier).loadMorePosts();
                    }
                  },
                  onPostTap: (post) {
                    print('Navegando a post detalle: ${post.id}');
                    print('Ruta: ${Routes.getPostDetalleRoute()}');
                    
                    // Establecer el post seleccionado en el provider
                    ref.read(selectedPostProvider.notifier).state = post;
                    
                    // Navegar a la pantalla de detalles
                    Get.toNamed(Routes.getPostDetalleRoute());
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}