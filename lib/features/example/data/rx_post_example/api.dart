import 'package:dio/dio.dart';
import '../../../../networks/dio/dio.dart';
import '../../../../networks/endpoints.dart';

final class PostExampleApi {
  static final PostExampleApi _singleton = PostExampleApi._internal();
  PostExampleApi._internal();
  static PostExampleApi get instance => _singleton;

  Future<Map> postExampleData(Map<String, dynamic> data) async {
    final Response response = await postHttp(Endpoints.examples(), data);
    return response.toMap();
  }
}
