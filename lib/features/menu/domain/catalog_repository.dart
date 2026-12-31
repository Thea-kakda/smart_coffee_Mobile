import '../../../core/api/paginated_response.dart';
import 'catalog_models.dart';

abstract interface class CategoryRepository {
  Future<List<CategoryResponse>> listCategories();
}

abstract interface class CatalogRepository {
  Future<PaginatedResponse<ProductSummaryResponse>> listCatalog({
    required String storeId,
    String search = '',
    String? categoryId,
    bool availableOnly = false,
    int page = 0,
    int size = 20,
  });

  Future<ProductDetailsResponse> getProductDetail({
    required String storeId,
    required String productId,
  });
}
