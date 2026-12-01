import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../data/models/summary_models.dart';
import '../../l10n/app_localizations.dart';

/// Fast, ad-free entry screen optimized for adding 200+ entries rapidly.
class EntryFormScreen extends ConsumerStatefulWidget {
  const EntryFormScreen({
    super.key,
    required this.eventId,
    this.initialDirection = AppConstants.dirReceived,
    this.existingEntry,
  });

  final int eventId;
  final String initialDirection;
  final EntryRow? existingEntry;

  @override
  ConsumerState<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends ConsumerState<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  final _nameCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _itemCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late String _direction;
  late String _relation;
  late String _giftType;
  late DateTime _entryDate;

  List<PersonSuggestion> _nameSuggestions = [];
  List<String> _villageSuggestions = [];
  PersonSummary? _previousSummary;
  Timer? _lookupDebounce;
  bool _saving = false;
  bool _addedAny = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEntry;
    _direction = e?.direction ?? widget.initialDirection;
    _relation = e?.relation ?? 'rishtedar';
    _giftType = e?.giftType ?? AppConstants.giftCash;
    _entryDate = e != null
        ? DateTime.fromMillisecondsSinceEpoch(e.entryDate)
        : DateTime.now();

    if (e != null) {
      _nameCtrl.text = e.personName;
      _villageCtrl.text = e.village ?? '';
      _amountCtrl.text = e.amount > 0 ? e.amount.toStringAsFixed(0) : '';
      _itemCtrl.text = e.itemDescription ?? '';
      _notesCtrl.text = e.notes ?? '';
      _fetchPreviousHistory(e.personName);
    }

    _nameCtrl.addListener(_onNameChanged);
    _villageCtrl.addListener(_onVillageChanged);
  }

  @override
  void dispose() {
    _lookupDebounce?.cancel();
    _nameFocus.dispose();
    _nameCtrl.dispose();
    _villageCtrl.dispose();
    _amountCtrl.dispose();
    _itemCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    _lookupDebounce?.cancel();
    final text = _nameCtrl.text.trim();
    if (text.isEmpty) {
      if (mounted) {
        setState(() {
          _nameSuggestions = [];
          _previousSummary = null;
        });
      }
      return;
    }
    _lookupDebounce = Timer(const Duration(milliseconds: 180), () async {
      final repo = ref.read(repositoryProvider);
      final suggestions = await repo.getPersonSuggestions(text);
      PersonHistory? history;
      if (_direction == AppConstants.dirGiven) {
        history = await repo.getPersonHistory(text);
      }
      if (!mounted) return;
      setState(() {
        _nameSuggestions = suggestions
            .where((s) => s.normalizedName != normalizeName(text))
            .toList();
        _previousSummary = history?.summary;
      });
    });
  }

  void _onVillageChanged() async {
    final text = _villageCtrl.text.trim();
    if (text.isEmpty) {
      if (mounted && _villageSuggestions.isNotEmpty) {
        setState(() => _villageSuggestions = []);
      }
      return;
    }
    final list = await ref.read(repositoryProvider).getVillageSuggestions(text);
    if (!mounted) return;
    setState(() {
      _villageSuggestions =
          list.where((v) => v.toLowerCase() != text.toLowerCase()).toList();
    });
  }

  Future<void> _fetchPreviousHistory(String name) async {
    if (_direction != AppConstants.dirGiven || name.trim().isEmpty) {
      setState(() => _previousSummary = null);
      return;
    }
    final history =
        await ref.read(repositoryProvider).getPersonHistory(name);
    if (mounted) {
      setState(() => _previousSummary = history?.summary);
    }
  }

  void _selectPersonSuggestion(PersonSuggestion s) {
    _nameCtrl.text = s.personName;
    if ((s.village ?? '').isNotEmpty && _villageCtrl.text.trim().isEmpty) {
      _villageCtrl.text = s.village!;
    }
    if ((s.relation ?? '').isNotEmpty &&
        AppConstants.relations.contains(s.relation)) {
      _relation = s.relation!;
    }
    setState(() => _nameSuggestions = []);
    _fetchPreviousHistory(s.personName);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _entryDate,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _entryDate = picked);
    }
  }

  Future<void> _save({required bool addNext}) async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
    final repo = ref.read(repositoryProvider);

    if (widget.existingEntry == null) {
      await repo.createEntry(
        eventId: widget.eventId,
        direction: _direction,
        personName: _nameCtrl.text,
        village: _villageCtrl.text,
        relation: _relation,
        giftType: _giftType,
        amount: amount,
        itemDescription: _giftType == AppConstants.giftItem ? _itemCtrl.text : null,
        entryDate: _entryDate.millisecondsSinceEpoch,
        notes: _notesCtrl.text,
      );
    } else {
      await repo.updateEntry(
        id: widget.existingEntry!.id,
        direction: _direction,
        personName: _nameCtrl.text,
        village: _villageCtrl.text,
        relation: _relation,
        giftType: _giftType,
        amount: amount,
        itemDescription: _giftType == AppConstants.giftItem ? _itemCtrl.text : null,
        entryDate: _entryDate.millisecondsSinceEpoch,
        notes: _notesCtrl.text,
      );
    }

    _addedAny = true;
    ref.invalidate(eventsWithTotalsProvider);

    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;

    if (addNext && widget.existingEntry == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.entrySaved),
            duration: const Duration(milliseconds: 1100),
          ),
        );
      setState(() {
        _saving = false;
        _nameCtrl.clear();
        _amountCtrl.clear();
        _itemCtrl.clear();
        _notesCtrl.clear();
        _nameSuggestions = [];
        _previousSummary = null;
      });
      // Keep keyboard open and focus Person Name for rapid consecutive entry.
      _nameFocus.requestFocus();
    } else {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = ref.watch(localeProvider).languageCode;
    final isEdit = widget.existingEntry != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _addedAny);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEdit ? l10n.editEntry : l10n.addEntry),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              children: [
                // Direction Toggle: आया (Received) vs गया (Given)
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: AppConstants.dirReceived,
                      label: Text(l10n.receivedLabel),
                      icon: const Icon(Icons.arrow_downward_rounded),
                    ),
                    ButtonSegment(
                      value: AppConstants.dirGiven,
                      label: Text(l10n.givenLabel),
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ],
                  selected: {_direction},
                  onSelectionChanged: (s) {
                    setState(() => _direction = s.first);
                    _fetchPreviousHistory(_nameCtrl.text);
                  },
                ),
                const SizedBox(height: 16),

                // Person Name + Autocomplete
                TextFormField(
                  controller: _nameCtrl,
                  focusNode: _nameFocus,
                  autofocus: !isEdit,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.personName,
                    hintText: l10n.personNameHint,
                    prefixIcon: const Icon(Icons.person_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.requiredField
                      : null,
                ),
                if (_nameSuggestions.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: _nameSuggestions.take(4).map((s) {
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.history_rounded, size: 20),
                          title: Text(
                            s.personName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: s.village != null ? Text(s.village!) : null,
                          onTap: () => _selectPersonSuggestion(s),
                        );
                      }).toList(),
                    ),
                  ),

                // Auto-show previous exchange when adding in "गया"
                if (_direction == AppConstants.dirGiven &&
                    _previousSummary != null) ...[
                  const SizedBox(height: 10),
                  Card(
                    color: Colors.amber.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_rounded,
                            color: Colors.deepOrange,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.previousExchangeTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  '${l10n.theyGaveUs}: ${Formatters.currency(_previousSummary!.totalReceived)}  •  '
                                  '${l10n.weGaveThem}: ${Formatters.currency(_previousSummary!.totalGiven)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 14),
                TextFormField(
                  controller: _villageCtrl,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.villageCity,
                    hintText: l10n.villageCityHint,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                ),
                if (_villageSuggestions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 6,
                      children: _villageSuggestions.take(4).map((v) {
                        return ActionChip(
                          label: Text(v),
                          onPressed: () {
                            _villageCtrl.text = v;
                            setState(() => _villageSuggestions = []);
                          },
                        );
                      }).toList(),
                    ),
                  ),

                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _relation,
                  decoration: InputDecoration(
                    labelText: l10n.relationLabel,
                    prefixIcon: const Icon(Icons.family_restroom_rounded),
                  ),
                  items: AppConstants.relations.map((rel) {
                    return DropdownMenuItem(
                      value: rel,
                      child: Text(Formatters.relationLabel(l10n, rel)),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _relation = v);
                  },
                ),

                const SizedBox(height: 16),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: AppConstants.giftCash,
                      label: Text(l10n.cashLabel),
                      icon: const Icon(Icons.currency_rupee_rounded),
                    ),
                    ButtonSegment(
                      value: AppConstants.giftItem,
                      label: Text(l10n.itemLabel),
                      icon: const Icon(Icons.card_giftcard_rounded),
                    ),
                  ],
                  selected: {_giftType},
                  onSelectionChanged: (s) =>
                      setState(() => _giftType = s.first),
                ),
                const SizedBox(height: 14),

                if (_giftType == AppConstants.giftCash) ...[
                  TextFormField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.amountLabel,
                      prefixIcon: const Icon(Icons.currency_rupee_rounded),
                    ),
                    validator: (v) {
                      if (_giftType != AppConstants.giftCash) return null;
                      final numVal = double.tryParse((v ?? '').trim());
                      if (numVal == null || numVal <= 0) {
                        return l10n.invalidAmount;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.quickAmounts.map((amt) {
                      return ActionChip(
                        label: Text(
                          '₹$amt',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () {
                          _amountCtrl.text = amt.toString();
                        },
                      );
                    }).toList(),
                  ),
                ] else ...[
                  TextFormField(
                    controller: _itemCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.itemDescLabel,
                      hintText: l10n.itemDescHint,
                      prefixIcon: const Icon(Icons.card_giftcard_rounded),
                    ),
                    validator: (v) {
                      if (_giftType != AppConstants.giftItem) return null;
                      return (v == null || v.trim().isEmpty)
                          ? l10n.requiredField
                          : null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.estimatedValueOptional,
                      prefixIcon: const Icon(Icons.currency_rupee_rounded),
                    ),
                  ),
                ],

                const SizedBox(height: 14),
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
                        _entryDate.millisecondsSinceEpoch,
                        localeCode,
                      ),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.notesLabel,
                  ),
                ),
                const SizedBox(height: 22),

                if (!isEdit) ...[
                  FilledButton.icon(
                    onPressed: _saving ? null : () => _save(addNext: true),
                    style: FilledButton.styleFrom(
                      backgroundColor: _direction == AppConstants.dirReceived
                          ? AppTheme.receivedColor
                          : AppTheme.givenColor,
                    ),
                    icon: const Icon(Icons.add_task_rounded),
                    label: Text(l10n.saveAndAddNext),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: _saving ? null : () => _save(addNext: false),
                    child: Text(l10n.save),
                  ),
                ] else
                  FilledButton.icon(
                    onPressed: _saving ? null : () => _save(addNext: false),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.save),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
