import 'package:flutter/services.dart';
import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/events/services/event_service.dart';
import 'package:group_project_repo/features/events/ui/controller/create_event_controller.dart';
import 'package:group_project_repo/features/events/ui/screens/event_details_screen.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({
    super.key,
    required this.eventService,
    required this.authService,
    required this.organizerId,
    this.facility,
  });

  final EventService eventService;
  final AuthService authService;
  final String organizerId;
  final FacilityModel? facility;

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _duration = TextEditingController();
  final _capacity = TextEditingController();
  late final _controller = CreateEventController(
    widget.eventService,
    organizerId: widget.organizerId,
  );
  late Future<List<FacilityModel>> _facilities = _controller.loadFacilities();
  FacilityModel? _facility;
  EventType? _eventType;
  DateTime? _startAt;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _duration.dispose();
    _capacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = await showDatePicker(
      context: context,
      initialDate: _startAt == null || _startAt!.isBefore(today)
          ? today
          : _startAt,
      firstDate: today,
      lastDate: DateTime(today.year + 5, 12, 31),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startAt ?? now),
    );
    if (!mounted || time == null) return;
    setState(() {
      _startAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final facility = widget.facility ?? _facility!;
    final event = await _controller.submit(
      title: _title.text,
      description: _description.text,
      facilityId: facility.facilityId,
      eventType: _eventType!,
      startAt: _startAt!,
      duration: int.parse(_duration.text),
      capacity: int.parse(_capacity.text),
    );
    if (!mounted || event == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => EventDetailsScreen(
          event: event,
          eventService: widget.eventService,
          authService: widget.authService,
          facility: facility,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final facility = widget.facility;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final saving = _controller.isSubmitting;
        return PopScope(
          canPop: !saving,
          child: Scaffold(
            appBar: AppBar(title: const Text('Create event')),
            body: FutureBuilder<List<FacilityModel>>(
              future: facility == null ? _facilities : null,
              initialData: facility == null ? null : [facility],
              builder: (context, snapshot) {
                if (snapshot.hasError || snapshot.data?.isEmpty == true) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          snapshot.hasError
                              ? 'Could not load facilities.'
                              : 'No active facilities are available.',
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _facilities = _controller.loadFacilities();
                          }),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }
                final facilities = snapshot.data;
                if (facilities == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SafeArea(
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _textField('Event title', _title, saving),
                          _textField(
                            'Description',
                            _description,
                            saving,
                            lines: 3,
                          ),
                          DropdownButtonFormField<EventType>(
                            decoration: const InputDecoration(
                              labelText: 'Event type',
                            ),
                            items: [
                              for (final type in EventType.values)
                                DropdownMenuItem(
                                  value: type,
                                  child: Text(type.value),
                                ),
                            ],
                            onChanged: saving
                                ? null
                                : (type) => _eventType = type,
                            validator: (type) =>
                                type == null ? 'Choose an event type.' : null,
                          ),
                          const SizedBox(height: 16),
                          if (facility != null)
                            InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Facility',
                              ),
                              child: Text(facility.name),
                            )
                          else
                            DropdownButtonFormField<FacilityModel>(
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Facility',
                              ),
                              items: [
                                for (final facility in facilities)
                                  DropdownMenuItem(
                                    value: facility,
                                    child: Text(
                                      facility.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: saving
                                  ? null
                                  : (facility) => _facility = facility,
                              validator: (facility) => facility == null
                                  ? 'Choose a facility.'
                                  : null,
                            ),
                          const SizedBox(height: 16),
                          FormField<DateTime>(
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (_) {
                              final start = _startAt;
                              return start == null ||
                                      !start.isAfter(DateTime.now())
                                  ? 'Choose a date and time in the future.'
                                  : null;
                            },
                            builder: (field) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: saving
                                      ? null
                                      : () async {
                                          await _pickStart();
                                          if (field.mounted) {
                                            field.didChange(_startAt);
                                          }
                                        },
                                  icon: const Icon(
                                    Icons.calendar_today_outlined,
                                  ),
                                  label: Text(_startLabel(context)),
                                ),
                                if (field.errorText case final error?)
                                  Text(
                                    error,
                                    style: TextStyle(color: colors.destructive),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _textField(
                            'Duration in minutes',
                            _duration,
                            saving,
                            number: true,
                          ),
                          _textField(
                            'Maximum participants',
                            _capacity,
                            saving,
                            number: true,
                          ),
                          if (_controller.error case final error?)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                error,
                                style: TextStyle(color: colors.destructive),
                              ),
                            ),
                          ShadButton(
                            onPressed: saving ? null : _submit,
                            child: Text(
                              saving ? 'Creating event…' : 'Create event',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  String _startLabel(BuildContext context) {
    final start = _startAt;
    if (start == null) return 'Choose start date and time';
    final date = MaterialLocalizations.of(context).formatShortDate(start);
    final time = TimeOfDay.fromDateTime(start).format(context);
    return '$date · $time';
  }

  Widget _textField(
    String label,
    TextEditingController controller,
    bool saving, {
    int lines = 1,
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: !saving,
        maxLines: lines,
        keyboardType: number ? TextInputType.number : null,
        inputFormatters: number
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (number) {
            final parsed = int.tryParse(text);
            return parsed == null || parsed <= 0
                ? 'Enter a positive whole number.'
                : null;
          }
          return text.isEmpty ? 'This field is required.' : null;
        },
      ),
    );
  }
}
