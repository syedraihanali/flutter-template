import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import '../networks/rx_base.dart';
import 'no_data_widget.dart';
import 'not_found_widget.dart';
import 'waiting_widget.dart';

/// Shows the right widget for every state of an Rx object: loading, failed,
/// empty and data. Use it instead of a hand-written StreamBuilder.
///
/// ```dart
/// RxStreamBuilder<ExampleResponse>(
///   rx: getExampleRxObj,
///   parse: ExampleResponse.fromJson,
///   isEmpty: (response) => response.examples.isEmpty,
///   onRetry: getExampleRxObj.fetchExamples,
///   builder: (context, response) => Text('${response.examples.length}'),
/// )
/// ```
class RxStreamBuilder<T> extends StatelessWidget {
  const RxStreamBuilder({
    super.key,
    required this.rx,
    required this.parse,
    required this.builder,
    this.isEmpty,
    this.emptyWidget = const NoDataWidget(
      title: 'Nothing here yet',
      subtitle: 'There is no data to show.',
    ),
    this.loadingWidget = const WaitingWidget(),
    this.onRetry,
  });

  final RxResponseInt rx;
  final T Function(Map<String, dynamic> json) parse;
  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? isEmpty;
  final Widget emptyWidget;
  final Widget loadingWidget;

  /// Adds a "Try again" button to the failed state.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: rx.dataFetcher.stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _failed();
        if (!snapshot.hasData || identical(snapshot.data, rx.empty)) {
          return loadingWidget;
        }

        final T data;
        try {
          data = parse(Map<String, dynamic>.from(snapshot.data));
        } catch (error) {
          log('Could not parse $T: $error');
          return _failed();
        }

        if (isEmpty?.call(data) ?? false) return emptyWidget;
        return builder(context, data);
      },
    );
  }

  Widget _failed() => NotFoundWidget(
        onRetry: onRetry == null
            ? null
            : () {
                rx.clean(); // back to loading
                onRetry!();
              },
      );
}
