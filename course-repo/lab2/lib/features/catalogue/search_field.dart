import 'package:material_ui/material_ui.dart';

class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.query,
    required this.enabled,
    required this.onSubmit,
  });

  final String query;
  final bool enabled;
  final ValueChanged<String> onSubmit;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final _controller = TextEditingController(text: widget.query);

  @override
  void didUpdateWidget(SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query && _controller.text != widget.query) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: TextField(
      controller: _controller,
      enabled: widget.enabled,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: 'Search products',
        suffixIcon: IconButton(
          tooltip: 'Search',
          icon: const Icon(Icons.search),
          onPressed: widget.enabled
              ? () => widget.onSubmit(_controller.text)
              : null,
        ),
      ),
      onSubmitted: widget.onSubmit,
    ),
  );
}
