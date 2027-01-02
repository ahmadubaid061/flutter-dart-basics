import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../services/cloudinary_service.dart';
import '../services/event_service.dart';

class CreateEventScreen extends StatefulWidget {
  // Leave both empty to create, or pass both to edit
  final String? eventId;
  final Map<String, dynamic>? event;

  const CreateEventScreen({super.key, this.eventId, this.event});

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
  XFile? _banner; // optional
  Uint8List? _bannerPreview;
  String? _bannerUrl; // the banner already saved, when editing
  bool _saving = false;

  bool get _editing => widget.eventId != null;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    if (event == null) return;
    _title.text = event['title'];
    _description.text = event['description'];
    _venue.text = event['venue'];
    _capacity.text = event['capacity']?.toString() ?? '';
    _date = (event['date'] as Timestamp).toDate();
    _bannerUrl = event['bannerUrl'];
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _venue, _capacity]) {
      c.dispose();
    }
    super.dispose();
  }

  void _message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> _pickBanner() async {
    final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1280, imageQuality: 75);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _banner = picked;
      _bannerPreview = bytes;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _date != null && _date!.isAfter(now) ? _date : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_date ?? now));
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
      final data = <String, dynamic>{
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'venue': _venue.text.trim(),
        'capacity': int.tryParse(_capacity.text.trim()),
        'date': Timestamp.fromDate(_date!),
        'bannerUrl': _banner == null
            ? _bannerUrl
            : await CloudinaryService().upload(_banner!),
      };
      if (_editing) {
        await EventService().update(widget.eventId!, data);
        // Send the new details back to the Explore page
        if (mounted) Navigator.pop(context, {...widget.event!, ...data});
      } else {
        await EventService().create({
          ...data,
          'hostId': FirebaseAuth.instance.currentUser!.uid,
        });
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _message('Could not save the event: $e');
        setState(() => _saving = false);
      }
    }
  }

  Widget _field(TextEditingController c, String label,
      {bool required = true, int lines = 1, bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        maxLines: lines,
        keyboardType: number ? TextInputType.number : null,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        validator: (v) {
          final text = v?.trim() ?? '';
          if (text.isEmpty) return required ? '$label is required' : null;
          if (number && (int.tryParse(text) ?? 0) < 1) {
            return 'Enter a whole number above 0';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit Event' : 'Create Event')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_title, 'Title'),
            _field(_description, 'Description', lines: 3),
            _field(_venue, 'Venue'),
            _field(_capacity, 'Capacity (optional)',
                required: false, number: true),
            if (_bannerPreview != null || _bannerUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _bannerPreview != null
                    ? Image.memory(_bannerPreview!,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover)
                    : Image.network(_bannerUrl!,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox()),
              ),
              TextButton(
                onPressed: _saving
                    ? null
                    : () => setState(() {
                          _banner = null;
                          _bannerPreview = null;
                          _bannerUrl = null;
                        }),
                child: const Text('Remove banner'),
              ),
            ],
            OutlinedButton.icon(
              onPressed: _saving ? null : _pickBanner,
              icon: const Icon(Icons.image),
              label: Text(_banner == null && _bannerUrl == null
                  ? 'Add banner (optional)'
                  : 'Change banner'),
            ),
            const SizedBox(height: 12),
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
              child: Text(_saving
                  ? 'Saving...'
                  : _editing
                      ? 'Save Changes'
                      : 'Create Event'),
            ),
          ],
        ),
      ),
    );
  }
}