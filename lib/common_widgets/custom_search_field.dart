import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';
import 'custom_textform_field.dart';

/// Search box that calls [onSearch] once the user stops typing.
class CustomSearchField extends StatefulWidget {
  const CustomSearchField({
    super.key,
    required this.onSearch,
    this.hintText = 'Search',
    this.delay = const Duration(milliseconds: 300),
  });

  final ValueChanged<String> onSearch;
  final String hintText;
  final Duration delay;

  @override
  State<CustomSearchField> createState() => _CustomSearchFieldState();
}

class _CustomSearchFieldState extends State<CustomSearchField> {
  final TextEditingController _controller = TextEditingController();
  final PublishSubject<String> _query = PublishSubject<String>();
  late final StreamSubscription<String> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = _query
        .map((text) => text.trim())
        .debounceTime(widget.delay)
        .distinct()
        .listen((text) => widget.onSearch(text));
  }

  @override
  void dispose() {
    _subscription.cancel();
    _query.close();
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _query.add('');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, _) => CustomTextFormField(
        controller: _controller,
        hintText: widget.hintText,
        prefixIcon: Icons.search,
        textInputAction: TextInputAction.search,
        onChanged: _query.add,
        suffixIcon: value.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.close),
                onPressed: _clear,
              ),
      ),
    );
  }
}
