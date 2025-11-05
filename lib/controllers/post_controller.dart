import 'package:get/get.dart';
import '../data/api_service.dart';
import '../models/post.dart';
import '../models/comment.dart';

class PostController extends GetxController {
  // Instancia del servicio API
  final ApiService _apiService = ApiService();
  
  // Lista observable de posts
  final RxList<Post> posts = <Post>[].obs;
  final RxList<Post> allPosts = <Post>[].obs; // Todos los posts cargados
  
  // Estados de carga
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;
  
  // Paginación
  final RxInt currentPage = 0.obs;
  final int postsPerPage = 5;
  final RxBool hasMorePosts = true.obs;
  
  // Post seleccionado
  final Rx<Post?> selectedPost = Rx<Post?>(null);
  
  // Comentarios del post seleccionado
  final RxList<Comment> comments = <Comment>[].obs;
  final RxBool isLoadingComments = false.obs;
  final RxString commentsErrorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Cargar posts al inicializar el controlador
    fetchInitialPosts();
  }

  /// Cargar posts iniciales
  Future<void> fetchInitialPosts() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      currentPage.value = 0;
      
      final fetchedPosts = await _apiService.getPosts();
      allPosts.assignAll(fetchedPosts);
      
      // Cargar los primeros posts
      _loadNextPage();
      
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      _showErrorSnackbar('Error al cargar posts', e.message);
    } catch (e) {
      errorMessage.value = 'Error inesperado: $e';
      _showErrorSnackbar('Error', 'Ocurrió un error inesperado');
    } finally {
      isLoading.value = false;
    }
  }

  /// Cargar la siguiente página de posts
  void _loadNextPage() {
    final startIndex = currentPage.value * postsPerPage;
    final endIndex = startIndex + postsPerPage;
    
    if (startIndex < allPosts.length) {
      final newPosts = allPosts.skip(startIndex).take(postsPerPage).toList();
      
      if (currentPage.value == 0) {
        posts.assignAll(newPosts);
      } else {
        posts.addAll(newPosts);
      }
      
      currentPage.value++;
      hasMorePosts.value = endIndex < allPosts.length;
    } else {
      hasMorePosts.value = false;
    }
  }

  /// Obtener todos los posts (método original mantenido para compatibilidad)
  Future<void> fetchPosts() async {
    await fetchInitialPosts();
  }

  /// Refrescar posts (Pull to refresh)
  Future<void> refreshPosts() async {
    try {
      isRefreshing.value = true;
      errorMessage.value = '';
      currentPage.value = 0;
      
      final fetchedPosts = await _apiService.getPosts();
      allPosts.assignAll(fetchedPosts);
      
      // Reiniciar la paginación
      _loadNextPage();
      
      // Sin snackbar de éxito - removido
      
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      _showErrorSnackbar('Error al actualizar', e.message);
    } catch (e) {
      errorMessage.value = 'Error inesperado: $e';
      _showErrorSnackbar('Error', 'Ocurrió un error inesperado');
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Cargar más posts (Infinite scroll)
  Future<void> loadMorePosts() async {
    if (isLoadingMore.value || !hasMorePosts.value) return;
    
    try {
      isLoadingMore.value = true;
      
      // Delay más perceptible para simular carga real
      await Future.delayed(const Duration(milliseconds: 1500));
      
      _loadNextPage();
      
    } catch (e) {
      _showErrorSnackbar('Error', 'Error al cargar más posts');
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Limpiar datos
  void clearData() {
    posts.clear();
    selectedPost.value = null;
    errorMessage.value = '';
    clearComments();
  }

  /// Cargar comentarios de un post
  Future<void> loadComments(int postId) async {
    try {
      isLoadingComments.value = true;
      commentsErrorMessage.value = '';
      
      // Añadir delay para mostrar skeleton loading
      await Future.delayed(const Duration(milliseconds: 800));
      
      final fetchedComments = await _apiService.getCommentsByPostId(postId);
      comments.assignAll(fetchedComments);
      
    } on ApiException catch (e) {
      commentsErrorMessage.value = e.message;
      _showErrorSnackbar('Error al cargar comentarios', e.message);
    } catch (e) {
      commentsErrorMessage.value = 'Error inesperado: $e';
      _showErrorSnackbar('Error', 'Error al cargar comentarios');
    } finally {
      isLoadingComments.value = false;
    }
  }

  /// Limpiar comentarios
  void clearComments() {
    comments.clear();
    commentsErrorMessage.value = '';
  }

  /// Buscar posts por título
  List<Post> searchPosts(String query) {
    if (query.isEmpty) return posts;
    
    return posts.where((post) =>
        post.title.toLowerCase().contains(query.toLowerCase()) ||
        post.body.toLowerCase().contains(query.toLowerCase())).toList();
  }

  /// Mostrar snackbar de error
  void _showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    // Limpiar recursos si es necesario
    super.onClose();
  }
}