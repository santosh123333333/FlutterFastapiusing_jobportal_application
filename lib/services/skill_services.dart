
import 'package:rojgar/config/api_config.dart';
import 'package:rojgar/services/api_services.dart';

class SkillService {
  static Future<dynamic> getSkills({
    String? search,
    int? categoryId,
    String? city,
    int page = 1,
    int limit = 10,
  }) {
    final params = <String, String>{
      'page': '$page',
      'limit': '$limit',
    };

    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    if (categoryId != null) {
      params['category_id'] = '$categoryId';
    }

    if (city != null && city.trim().isNotEmpty) {
      params['city'] = city.trim();
    }

    final query = Uri(queryParameters: params).query;

    return ApiService.get(
      '${ApiConfig.skills}/?$query',
    );
  }

  static Future<dynamic> getMySkills() {
    return ApiService.get(
      '${ApiConfig.skills}/my-skills',
      authenticated: true,
    );
  }

  static Future<dynamic> getSkill(int id) {
    return ApiService.get('${ApiConfig.skills}/$id');
  }

  static Future<dynamic> createSkill(
    Map<String, dynamic> data,
  ) {
    return ApiService.post(
      '${ApiConfig.skills}/',
      data,
      authenticated: true,
    );
  }

  static Future<dynamic> updateSkill(
    int id,
    Map<String, dynamic> data,
  ) {
    return ApiService.put(
      '${ApiConfig.skills}/$id',
      data,
      authenticated: true,
    );
  }

  static Future<dynamic> deleteSkill(int id) {
    return ApiService.delete(
      '${ApiConfig.skills}/$id',
      authenticated: true,
    );
  }
}