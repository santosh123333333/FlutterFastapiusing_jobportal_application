import 'package:rojgar/config/api_config.dart';
import 'package:rojgar/services/api_services.dart';

class ContactService {
  // Create contact request (Customer)
  static Future<dynamic> createRequest(
    Map<String, dynamic> data,
  ) {
    return ApiService.post(
      '${ApiConfig.contactRequests}/',
      data,
    );
  }

  // Get customer's requests (Customer)
  static Future<dynamic> getMyRequests() {
    return ApiService.get(
      '${ApiConfig.contactRequests}/my-requests',
      authenticated: true,
    );
  }

  // 🔴 Get provider's incoming requests (Provider)
  static Future<dynamic> getProviderRequests() {
    return ApiService.get(
      '${ApiConfig.contactRequests}/provider-requests',
      authenticated: true,
    );
  }

  // Get request details using UUID
  static Future<dynamic> getRequest(String id) {
    return ApiService.get(
      '${ApiConfig.contactRequests}/$id',
      authenticated: true,
    );
  }

  // Update request status using UUID
  static Future<dynamic> updateStatus(
    String id,
    String status,
  ) {
    return ApiService.patch(
      '${ApiConfig.contactRequests}/$id/status',
      {'status': status},
      authenticated: true,
    );
  }
}