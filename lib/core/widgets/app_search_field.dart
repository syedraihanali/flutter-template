import 'package:material_ui/material_ui.dart';

import '../ui/context_extensions.dart';
import '../utils/timing.dart';
import 'app_text_field.dart';

/// A search box. It calls [onSearch] when the user stops typing for a moment,
/// not for every letter.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.onSearch,
    this.hint,
    this.pause = const Duration(milliseconds: 300),
    this.hasFocusAtStart = false,
    super.key,
  });

  /// Receives the text without spaces around it. Empty after "clear".
  final ValueChanged<String> onSearch;
  final String? hint;
  final Duration pause;
  final bool hasFocusAtStart;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final TextEditingController _controller = TextEditingController();
  late final Debouncer _debouncer = Debouncer(widget.pause);
  String _last = '';

  @override
  void dispose() {
    _debouncer.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final text = _controller.text.trim();
    if (text == _last) return;
    _last = text;
    widget.onSearch(text);
  }

  void _searchNow() {
    _debouncer.cancel();
    _search();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _controller,
    builder: (context, value, _) => AppTextField(
      controller: _controller,
      hint: widget.hint ?? context.l10n.search,
      icon: Icons.search,
      hasFocusAtStart: widget.hasFocusAtStart,
      textInputAction: TextInputAction.search,
      onChanged: (_) => _debouncer.run(_search),
      onSubmitted: (_) => _searchNow(),
      suffix: value.text.isEmpty
          ? null
          : IconButton(
              tooltip: context.l10n.clear,
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _searchNow();
              },
            ),
    ),
  );
}
