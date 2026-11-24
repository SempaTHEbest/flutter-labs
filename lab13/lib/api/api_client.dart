import 'package:dio/dio.dart';

/// Субдомен https://requestcatcher.com/, на який надсилаються всі запити.
const String requestCatcherUrl = 'https://ivanashko-lab13.requestcatcher.com';

class ApiResult {
  final bool success;
  final int? statusCode;
  final String message;

  const ApiResult({required this.success, this.statusCode, required this.message});
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: requestCatcherUrl,
      contentType: Headers.jsonContentType,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      // requestcatcher відповідає редиректом, тому вважаємо успіхом усе < 400
      followRedirects: false,
      validateStatus: (status) => status != null && status < 400,
    ),
  )..interceptors.add(LogInterceptor(requestBody: true, responseBody: false));

  Future<ApiResult> login({required String email, required String password}) {
    return _post('/login', {'email': email, 'password': password});
  }

  Future<ApiResult> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _post('/signup', {'name': name, 'email': email, 'password': password});
  }

  Future<ApiResult> resetPassword({required String email}) {
    return _post('/reset-password', {'email': email});
  }

  Future<ApiResult> _post(String path, Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(path, data: data);
      return ApiResult(
        success: true,
        statusCode: response.statusCode,
        message: 'Дані надіслано на $requestCatcherUrl$path',
      );
    } on DioException catch (e) {
      return ApiResult(
        success: false,
        statusCode: e.response?.statusCode,
        message: _describeError(e),
      );
    }
  }

  String _describeError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Сервер не відповідає. Спробуйте пізніше.';
      case DioExceptionType.connectionError:
        return 'Немає зʼєднання з інтернетом.';
      case DioExceptionType.badResponse:
        return 'Помилка сервера: ${e.response?.statusCode}';
      default:
        return 'Не вдалося надіслати запит: ${e.message}';
    }
  }
}
