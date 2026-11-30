
class ApiConfig {
  // FastAPI backend URL
  static const String baseUrl = "http://localhost:8000";

  static const String auth = '/api/v1/auth';
  static const String providers = '/api/v1/providers';
  static const String categories = '/api/v1/categories';
  static const String skills = '/api/v1/skills';
  static const String contactRequests = '/api/v1/contact-requests';

  static String get categoriesUrl =>
      '$baseUrl$categories';
}
