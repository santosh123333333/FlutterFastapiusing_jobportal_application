
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:rojgar/config/api_config.dart';
import 'package:rojgar/services/api_services.dart';

class ProviderService {
  // Get logged-in provider profile
  static Future<dynamic> getMyProfile() {
    return ApiService.get(
      '${ApiConfig.providers}/me',
      authenticated: true,
    );
  }

  // Update logged-in provider profile
  static Future<dynamic> updateProfile(
    Map<String, dynamic> data,
  ) {
    return ApiService.put(
      '${ApiConfig.providers}/me',
      data,
      authenticated: true,
    );
  }

  // Get provider by UUID
  static Future<dynamic> getProvider(String providerId) {
    return ApiService.get(
      '${ApiConfig.providers}/${Uri.encodeComponent(providerId)}',
    );
  }

  // Upload provider profile image
  static Future<dynamic> uploadProfileImage(XFile image) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.providers}/me/profile-image',
      ),
    );

    final headers = await ApiService.headers(
      authenticated: true,
    );

    headers.remove('Content-Type');

    request.headers.addAll(headers);

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        image.path,
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    return ApiService.handleResponse(response);
  }

  // Delete provider profile image
  static Future<dynamic> deleteProfileImage() {
    return ApiService.delete(
      '${ApiConfig.providers}/me/profile-image',
      authenticated: true,
    );
  }
}
