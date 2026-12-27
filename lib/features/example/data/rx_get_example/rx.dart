import 'package:rxdart/rxdart.dart';
import '../../../../networks/rx_base.dart';
import 'api.dart';

final class GetExampleRx extends RxResponseInt {
  final api = GetExampleApi.instance;

  GetExampleRx({required super.empty, required super.dataFetcher});

  ValueStream get fileData => dataFetcher.stream;

  Future<bool> fetchExamples({int page = 1}) =>
      fetch(() => api.getExampleData(page: page));
}
