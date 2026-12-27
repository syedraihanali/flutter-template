import 'package:rxdart/rxdart.dart';
import '../features/example/data/rx_get_example/rx.dart';
import '../features/example/data/rx_post_example/rx.dart';

GetExampleRx getExampleRxObj =
    GetExampleRx(empty: {}, dataFetcher: BehaviorSubject<Map>());
PostExampleRx postExampleRxObj =
    PostExampleRx(empty: {}, dataFetcher: BehaviorSubject<Map>());
