import '../../../core/api/paginated_response.dart';
import 'store_models.dart';

abstract interface class StoreRepository {
  Future<PaginatedResponse<StoreResponse>> listStores({
    String search = '',
    int page = 0,
    int size = 20,
  });

  Future<StoreResponse> getStore(String storeId);
}
