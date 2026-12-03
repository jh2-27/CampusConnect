import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../models/event_model.dart';

class EditEventSheet extends StatefulWidget {
  const EditEventSheet({super.key, required this.event, required this.onSave});
  final EventModel event;
  final Future<void> Function(DateTime start, String description) onSave;

  @override
  State<EditEventSheet> createState() => _EditEventSheetState();
}

class _EditEventSheetState extends State<EditEventSheet> {
  final form = GlobalKey<ShadFormState>();
  bool _saving = false;
  String? _error;

  Future<void> _submit() async {
    final state = form.currentState;
    if (_saving || state == null || !state.saveAndValidate()) return;
    final eventStart = widget.event.startAt.toLocal();
    final date = state.value['date'] as DateTime;
    final time = state.value['time'] as ShadTimeOfDay;
    final hasSameDateAndTime =
        date.year == eventStart.year &&
        date.month == eventStart.month &&
        date.day == eventStart.day &&
        time.hour == eventStart.hour &&
        time.minute == eventStart.minute;
    final start = hasSameDateAndTime
        ? eventStart
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final description = state.value['description'] as String;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(start, description);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error is StateError
              ? error.message
              : 'Could not save event details. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.event.startAt.toLocal();
    return ShadSheet(
      title: const Text('Edit event details'),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ShadForm(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShadDatePickerFormField(
                id: 'date',
                label: const Text('Date'),
                initialValue: start,
                formatDate: MaterialLocalizations.of(context).formatCompactDate,
                allowDeselection: false,
                closeOnSelection: true,
                validator: (value) => value == null ? 'Select a date.' : null,
              ),
              const SizedBox(height: 12),
              ShadTimePickerFormField(
                id: 'time',
                label: const Text('Time'),
                initialValue: ShadTimeOfDay.fromDateTime(start),
                showSeconds: false,
                validator: (value) => value == null ? 'Select a time.' : null,
              ),
              const SizedBox(height: 12),
              ShadTextareaFormField(
                id: 'description',
                label: const Text('Description'),
                initialValue: widget.event.description,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: ShadAlert(description: Text(_error!)),
                ),
              const SizedBox(height: 12),
              ShadButton(
                onPressed: _saving ? null : _submit,
                child: Text(_saving ? 'Saving…' : 'Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
