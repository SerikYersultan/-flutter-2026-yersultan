import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import 'collection_model.dart';
import 'shopping_entry.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.entry});

  final ShoppingEntry entry;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _quantity = TextEditingController(
    text: '${widget.entry.quantity}',
  );
  late final _note = TextEditingController(text: widget.entry.note ?? '');
  final _dateText = TextEditingController();
  late DateTime _date = widget.entry.date;
  late EntryStatus _status = widget.entry.status;
  bool _dirty = false;
  bool _saving = false;
  bool _canLeave = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dateText.text = MaterialLocalizations.of(context).formatCompactDate(_date);
  }

  @override
  void dispose() {
    _quantity.dispose();
    _note.dispose();
    _dateText.dispose();
    super.dispose();
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _leave() async {
    if (_saving) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) _pop();
  }

  void _pop([ShoppingEntry? result]) {
    setState(() => _canLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.pop(context, result);
      }
    });
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (date == null || !mounted) return;
    setState(() {
      _date = date;
      _dateText.text = MaterialLocalizations.of(context)
          .formatCompactDate(date);
      _dirty = true;
    });
  }

  Future<void> _save() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    final quantity = int.tryParse(_quantity.text.trim());
    if (quantity == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final note = _note.text.trim();
    try {
      final saved = await context.read<CollectionModel>().save(
        widget.entry.copyWith(
          quantity: quantity,
          date: _date,
          status: _status,
          note: note,
          clearNote: note.isEmpty,
        ),
      );
      if (saved != null && mounted) _pop(saved);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = apiMessage(error));
    } finally {
      if (mounted && !_canLeave) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<ShoppingEntry>(
      canPop: _canLeave || (!_dirty && !_saving),
      onPopInvokedWithResult: (popped, _) {
        if (!popped && _dirty && !_saving) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry.id == 0 ? 'Add item' : 'Edit item'),
        ),
        body: Form(
          key: _form,
          onChanged: _changed,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(widget.entry.productName),
              ..._fields(),
              if (_error case final error?) Text(error),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() => [
    TextFormField(
      controller: _quantity,
      enabled: !_saving,
      decoration: const InputDecoration(labelText: 'Quantity'),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      validator: (value) => (int.tryParse(value?.trim() ?? '') ?? 0) < 1
          ? 'Use a positive whole number.'
          : null,
    ),
    TextFormField(
      controller: _dateText,
      readOnly: true,
      enabled: !_saving,
      decoration: const InputDecoration(
        labelText: 'Date',
        suffixIcon: Icon(Icons.calendar_month),
      ),
      onTap: _pickDate,
    ),
    DropdownButtonFormField<EntryStatus>(
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: const [
        DropdownMenuItem(value: EntryStatus.planned, child: Text('Planned')),
        DropdownMenuItem(value: EntryStatus.bought, child: Text('Bought')),
      ],
      onChanged: _saving
          ? null
          : (value) => setState(() => _status = value ?? _status),
    ),
    TextFormField(
      controller: _note,
      enabled: !_saving,
      decoration: const InputDecoration(labelText: 'Note (optional)'),
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _save(),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    ),
  ];
}
