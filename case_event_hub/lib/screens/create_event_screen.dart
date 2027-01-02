import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/event_service.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _venue = TextEditingController();
  final _capacity = TextEditingController();
  DateTime? _date;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_title, _description, _venue, _capacity]) {
      c.dispose();
    }
    super.dispose();
  }

  void _message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> _pickDate() async {
    final day = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.now());
    if (time == null) return;
    setState(() => _date =
        DateTime(day.year, day.month, day.day, time.hour, time.minute));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      _message('Choose a date and time');
      return;
    }
    setState(() => _saving = true);
    try {
      await EventService().create({
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'venue': _venue.text.trim(),
        'capacity': int.tryParse(_capacity.text.trim()),
        'date': Timestamp.fromDate(_date!),
        'hostId': FirebaseAuth.instance.currentUser!.uid,
      });
      if (mounted) Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (mounted) {
        _message(e.message ?? e.code);
        setState(() => _saving = false);
      }
    }
  }

  Widget _field(TextEditingController c, String label,
      {bool required = true, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        maxLines: lines,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        validator: (v) => required && (v == null || v.trim().isEmpty)
            ? '$label is required'
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Event')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_title, 'Title'),
            _field(_description, 'Description', lines: 3),
            _field(_venue, 'Venue'),
            _field(_capacity, 'Capacity (optional)', required: false),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(_date == null
                  ? 'Choose date and time'
                  : _date.toString().substring(0, 16)),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Create Event'),
            ),
          ],
        ),
      ),
    );
  }
}
