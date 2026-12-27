import 'package:dio/dio.dart';
import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';

final class GetExampleApi {
  static final GetExampleApi _singleton = GetExampleApi._internal();
  GetExampleApi._internal();
  static GetExampleApi get instance => _singleton;

  Future<Map> getExampleData({required int page}) async {
    final Response response =
        await getHttp(Endpoints.examples(), {"page": page});
    return response.toMap();
  }
}
