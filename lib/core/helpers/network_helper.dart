import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

Future<bool> checkInternet() async {
  final connectivityResult = await Connectivity().checkConnectivity();
  return connectivityResult.any(
    (r) => r == ConnectivityResult.mobile || r == ConnectivityResult.wifi,
  );
}

Dio getDio() {
  final dio = Dio();
  dio.options.followRedirects = false;
  dio.options.connectTimeout = const Duration(seconds: 10);
  dio.options.receiveTimeout = const Duration(seconds: 20);
  dio.options.validateStatus = (status) => status! <= 500;
  dio.options.headers['Content-Type'] = 'application/json';
  dio.options.headers['Accept'] = 'application/json';
  dio.options.responseType = ResponseType.json;
  return dio;
}
