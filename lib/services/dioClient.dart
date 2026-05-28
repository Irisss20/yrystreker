import 'package:dio/dio.dart';

class DioClient {
  static const String baseUrl = "https://rate-api.com/ru/dashboard";
  static final Dio _dio = _createDio();

  static Dio getDio() => _dio;

  static Dio _createDio() {
    Dio dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 3),
        sendTimeout: const Duration(seconds: 3),
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print("--> [DIO] REQUEST[${options.method}] => PATH: ${options.path}");
          return handler.next(options);
        },
      ),
    );

    return dio;
  }
}
