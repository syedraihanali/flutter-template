import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import '../../../common_widgets/custom_appbar.dart';
import '../../../common_widgets/custom_button.dart';
import '../../../common_widgets/custom_toast.dart';
import '../../../common_widgets/rx_stream_builder.dart';
import '../../../constants/text_font_style.dart';
import '../../../helpers/loading_helper.dart';
import '../../../helpers/ui_helpers.dart';
import '../../../networks/api_acess.dart';
import '../model/example_model.dart';

/// Reference screen: a list from a GET and a button that sends a POST.
/// Open it with `NavigationService.navigateTo(Routes.exampleScreen)`.
class ExampleScreen extends StatefulWidget {
  const ExampleScreen({super.key});

  @override
  State<ExampleScreen> createState() => _ExampleScreenState();
}

class _ExampleScreenState extends State<ExampleScreen> {
  @override
  void initState() {
    super.initState();
    getExampleRxObj.fetchExamples();
  }

  Future<void> _addExample() async {
    final bool success = await postExampleRxObj
        .postExample(title: "New example")
        .waitingForFutureWithoutBg();
    if (!success) return; // the Rx layer already showed the error
    customToastMessage("Done", "Example added");
    getExampleRxObj.fetchExamples();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(titleText: "Example", showBackArrow: true),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(UIHelper.kDefaulutPadding()),
          child: Column(
            children: [
              Expanded(
                child: RxStreamBuilder<ExampleResponse>(
                  rx: getExampleRxObj,
                  parse: ExampleResponse.fromJson,
                  isEmpty: (response) => response.examples.isEmpty,
                  onRetry: getExampleRxObj.fetchExamples,
                  builder: (context, response) => ListView.separated(
                    itemCount: response.examples.length,
                    separatorBuilder: (_, __) => UIHelper.verticalSpace(12.h),
                    itemBuilder: (context, index) => Text(
                      response.examples[index].title ?? '',
                      style: TextFontStyle.textStyle14c202020DMSans600,
                    ),
                  ),
                ),
              ),
              UIHelper.verticalSpace(16.h),
              CustomButton(title: "Add example", onPressed: _addExample),
            ],
          ),
        ),
      ),
    );
  }
}
