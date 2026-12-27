import 'package:material_ui/material_ui.dart';
import '../constants/text_font_style.dart';
import '../gen/colors.gen.dart';

/// "Don't have an account? **Sign Up**"
class CustomRichTextButton extends StatelessWidget {
  const CustomRichTextButton({
    super.key,
    required this.onPressed,
    required this.additionalText,
    required this.buttonText,
    this.textAlign = TextAlign.center,
  });

  final VoidCallback onPressed;
  final String additionalText;
  final String buttonText;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: Size.zero,
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: additionalText,
              style: TextFontStyle.textStyle14c606060DMSans400,
            ),
            TextSpan(
              text: buttonText,
              style: TextFontStyle.textStyle14c202020DMSans600
                  .copyWith(color: AppColors.allPrimaryColor),
            ),
          ],
        ),
        textAlign: textAlign,
      ),
    );
  }
}
