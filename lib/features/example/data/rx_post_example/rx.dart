import 'package:rxdart/rxdart.dart';
import '../../../../networks/rx_base.dart';
import 'api.dart';

final class PostExampleRx extends RxResponseInt {
  final api = PostExampleApi.instance;

  PostExampleRx({required super.empty, required super.dataFetcher});

  ValueStream get fileData => dataFetcher.stream;

  Future<bool> postExample({required String title}) =>
      send(() => api.postExampleData({"title": title}));
}
