import 'package:material_ui/material_ui.dart';
import 'custom_appbar.dart';
import 'no_data_widget.dart';

/// Shown instead of a crash when a route has no `case` in all_routes.dart.
class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: CustomAppBar(titleText: "", showBackArrow: true),
      body: NoDataWidget(
        title: "Page not found",
        subtitle: "This page does not exist.",
      ),
    );
  }
}
