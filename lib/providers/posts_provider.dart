import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/api_service.dart';
import '../models/post.dart';
import '../models/comment.dart';

// Provider para el servicio API
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// Provider para obtener comentarios de un post específico
final commentsProvider = FutureProvider.family<List<Comment>, int>((ref, postId) async {
  final apiService = ApiService();
  return await apiService.getCommentsByPostId(postId);
});

// Provider para el estado de carga de comentarios
final commentsLoadingProvider = StateProvider<bool>((ref) => false);

// Provider para el postId seleccionado para comentarios
final selectedPostIdProvider = StateProvider<int?>((ref) => null);

// Provider para el post seleccionado
final selectedPostProvider = StateProvider<Post?>((ref) => null);

// Provider para todos los posts
final allPostsProvider = StateNotifierProvider<PostsNotifier, PostsState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return PostsNotifier(apiService);
});

// Provider para posts paginados (los que se muestran actualmente)
final displayedPostsProvider = StateProvider<List<Post>>((ref) => []);

// Provider para el estado de paginación
final paginationProvider = StateNotifierProvider<PaginationNotifier, PaginationState>((ref) {
  return PaginationNotifier();
});

// Estado de los posts
class PostsState {
  final List<Post> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final String errorMessage;

  const PostsState({
    this.posts = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage = '',
  });

  PostsState copyWith({
    List<Post>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return PostsState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Estado de paginación
class PaginationState {
  final int currentPage;
  final int postsPerPage;

  const PaginationState({
    this.currentPage = 0,
    this.postsPerPage = 5,
  });

  PaginationState copyWith({
    int? currentPage,
    int? postsPerPage,
  }) {
    return PaginationState(
      currentPage: currentPage ?? this.currentPage,
      postsPerPage: postsPerPage ?? this.postsPerPage,
    );
  }
}

// Notifier para manejar los posts
class PostsNotifier extends StateNotifier<PostsState> {
  final ApiService _apiService;

  PostsNotifier(this._apiService) : super(const PostsState()) {
    loadInitialPosts();
  }

  // Cargar posts iniciales
  Future<void> loadInitialPosts() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: '');
      
      final posts = await _apiService.getPosts();
      state = state.copyWith(
        posts: posts,
        isLoading: false,
      );
      
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error inesperado: $e',
      );
    }
  }

  // Refrescar posts
  Future<void> refreshPosts() async {
    try {
      final posts = await _apiService.getPosts();
      state = state.copyWith(
        posts: posts,
        errorMessage: '',
      );
    } on ApiException catch (e) {
      state = state.copyWith(errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Error inesperado: $e');
    }
  }

  // Cargar más posts (para infinite scroll)
  Future<void> loadMorePosts() async {
    if (state.isLoadingMore) return;

    try {
      state = state.copyWith(isLoadingMore: true);
      
      // Simular delay para mejor UX
      await Future.delayed(const Duration(milliseconds: 1500));
      
      state = state.copyWith(isLoadingMore: false);
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: 'Error al cargar más posts',
      );
    }
  }
}

// Notifier para manejar la paginación
class PaginationNotifier extends StateNotifier<PaginationState> {
  PaginationNotifier() : super(const PaginationState());

  void nextPage() {
    state = state.copyWith(currentPage: state.currentPage + 1);
  }

  void resetPagination() {
    state = state.copyWith(currentPage: 0);
  }
}

// Provider computed para posts paginados
final paginatedPostsProvider = Provider<List<Post>>((ref) {
  final allPosts = ref.watch(allPostsProvider).posts;
  final pagination = ref.watch(paginationProvider);
  
  final endIndex = (pagination.currentPage + 1) * pagination.postsPerPage;
  final posts = allPosts.take(endIndex).toList();
  
  return posts;
});

// Provider para verificar si hay más posts
final hasMorePostsProvider = Provider<bool>((ref) {
  final allPosts = ref.watch(allPostsProvider).posts;
  final pagination = ref.watch(paginationProvider);
  
  final endIndex = (pagination.currentPage + 1) * pagination.postsPerPage;
  return endIndex < allPosts.length;
});