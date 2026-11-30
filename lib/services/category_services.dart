
import 'package:rojgar/config/api_config.dart';
import 'package:rojgar/services/api_services.dart';

class CategoryService {
  static Future<dynamic> getCategories() {
    return ApiService.get('${ApiConfig.categories}/');
  }

  static Future<dynamic> getCategory(int id) {
    return ApiService.get('${ApiConfig.categories}/$id');
  }
}