import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../l10n/app_localizations.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, this.existingEvent});

  final EventRow? existingEvent;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _eventType;
  late TextEditingController _titleCtrl;
  late TextEditingController _placeCtrl;
  late TextEditingController _notesCtrl;
  late DateTime _selectedDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEvent;
    _eventType = e?.eventType ?? 'shaadi';
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _placeCtrl = TextEditingController(text: e?.place ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _selectedDate = e != null
        ? DateTime.fromMillisecondsSinceEpoch(e.eventDate)
        : DateTime.now();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _placeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final repo = ref.read(repositoryProvider);
    final existing = widget.existingEvent;
    if (existing == null) {
      await repo.createEvent(
        eventType: _eventType,
        title: _titleCtrl.text,
        eventDate: _selectedDate.millisecondsSinceEpoch,
        place: _placeCtrl.text,
        notes: _notesCtrl.text,
      );
    } else {
      await repo.updateEvent(
        id: existing.id,
        eventType: _eventType,
        title: _titleCtrl.text,
        eventDate: _selectedDate.millisecondsSinceEpoch,
        place: _placeCtrl.text,
        notes: _notesCtrl.text,
      );
    }

    ref.invalidate(eventsWithTotalsProvider);
    ref.invalidate(eventCountProvider);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = ref.watch(localeProvider).languageCode;
    final isEdit = widget.existingEvent != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? l10n.editEvent : l10n.newEvent),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.eventType,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.eventTypes.map((type) {
                  final selected = _eventType == type;
                  return ChoiceChip(
                    avatar: Icon(
                      Formatters.eventTypeIcon(type),
                      size: 18,
                    ),
                    label: Text(
                      Formatters.eventTypeLabel(l10n, type),
                      style: const TextStyle(fontSize: 15),
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() => _eventType = type),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.eventTitle,
                  hintText: l10n.eventTitleHint,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.eventDate,
                    suffixIcon: const Icon(Icons.calendar_today_rounded),
                  ),
                  child: Text(
                    Formatters.date(
                      _selectedDate.millisecondsSinceEpoch,
                      localeCode,
                    ),
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _placeCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.eventPlace,
                  hintText: l10n.eventPlaceHint,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.notesLabel,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
