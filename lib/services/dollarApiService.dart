import 'package:dio/dio.dart';

class DollarApiService {
  // Создаем отдельный экземпляр Dio для независимых запросов
  final Dio _dio = Dio();

  final String _apiKey = "8dab4ad947648793117e2f92bceccd92";

  Future<double> getDollarCourse() async {
    try {
      print("DEBUG: Starting calling Rate-API");
      
      // Попытка получить курс через Rate-API.com
      // Используем типичный эндпоинт для таких сервисов
      final response = await _dio.get(
        'https://api.rate-api.com/v1/latest',
        queryParameters: {
          'base': 'USD',
          'symbols': 'KGS',
          'api_key': _apiKey,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $_apiKey",
            "apikey": _apiKey,
          },
        ),
      );
      
      print("DEBUG: Rate-API Response received: ${response.data}");
      
      if (response.statusCode == 200 && response.data != null) {
        var rates = response.data['rates'] ?? response.data['data'] ?? response.data;
        if (rates != null && rates['KGS'] != null) {
          return double.tryParse(rates['KGS'].toString()) ?? 0.0;
        }
      }
      
      throw Exception("KGS key not found in response");
      
    } on DioException catch (e) {
      print("Rate-API NetworkError: ${e.message}");
      print("Rate-API Status Code: ${e.response?.statusCode}");
      print("Rate-API Error Data: ${e.response?.data}");

      return await _getFallbackCourse();
    } catch (e) {
      print("Unexpected Error: $e");
      return await _getFallbackCourse();
    }
  }

  // Резервный метод для получения актуального курса USD -> KGS
  Future<double> _getFallbackCourse() async {
    try {
      print("DEBUG: Trying Fallback Exchange Rate API...");
      final response = await _dio.get('https://open.er-api.com/v6/latest/USD');
      
      if (response.statusCode == 200 && response.data != null) {
        final rates = response.data['rates'];
        if (rates != null && rates['KGS'] != null) {
          double rate = double.tryParse(rates['KGS'].toString()) ?? 0.0;
          print("DEBUG: Fallback API returned course: $rate");
          return rate;
        }
      }
    } catch (e) {
      print("Fallback Error: $e");
    }
    return 0.0; // В случае полной недоступности возвращаем 0.0
  }
}
