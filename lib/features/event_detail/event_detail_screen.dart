import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/export_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../data/models/summary_models.dart';
import '../../l10n/app_localizations.dart';
import '../entry_form/entry_form_screen.dart';
import '../event_form/event_form_screen.dart';
import '../shared/pro_upgrade_dialog.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final int eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _searchDebounce;
  String _searchQuery = '';

  EventRow? _event;
  EventTotals _totals = EventTotals.empty;
  List<PersonSummary> _summaries = [];
  bool _loadingHeader = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadHeader();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHeader() async {
    final repo = ref.read(repositoryProvider);
    final ev = await repo.getEventById(widget.eventId);
    final tot = await repo.getEventTotals(widget.eventId);
    final sum = await repo.getEventPersonSummaries(widget.eventId);
    if (!mounted) return;
    setState(() {
      _event = ev;
      _totals = tot;
      _summaries = sum;
      _loadingHeader = false;
    });
  }

  void _onSearchChanged(String val) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      if (mounted) setState(() => _searchQuery = val.trim());
    });
  }

  Future<void> _openEntryForm({
    required String direction,
    EntryRow? existing,
  }) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EntryFormScreen(
          eventId: widget.eventId,
          initialDirection: direction,
          existingEntry: existing,
        ),
      ),
    );
    if (changed == true) {
      await _loadHeader();
    }
  }

  Future<void> _handleExport(String format) async {
    final l10n = AppLocalizations.of(context)!;
    final isPro = ref.read(isProProvider);
    if (!isPro) {
      await showProUpgradeDialog(
        context,
        ref,
        customMessage: l10n.proExportMessage,
      );
      return;
    }

    final event = _event;
    if (event == null) return;
    final entries =
        await ref.read(repositoryProvider).getAllEntriesForEvent(event.id);
    if (!mounted) return;
    final localeCode = ref.read(localeProvider).languageCode;

    try {
      if (format == 'pdf') {
        await ExportService.exportEventPdf(
          event: event,
          totals: _totals,
          entries: entries,
          l10n: l10n,
          localeCode: localeCode,
        );
      } else {
        await ExportService.exportEventCsv(
          event: event,
          entries: entries,
          l10n: l10n,
          localeCode: localeCode,
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.shareError)),
        );
      }
    }
  }

  Future<void> _confirmDeleteEvent() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteEvent),
        content: Text(l10n.deleteEventConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.givenColor),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(repositoryProvider).deleteEvent(widget.eventId);
      ref.invalidate(eventsWithTotalsProvider);
      ref.invalidate(eventCountProvider);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = ref.watch(localeProvider).languageCode;

    if (_loadingHeader) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final event = _event;
    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: Center(child: Text(l10n.noEntriesYet)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${Formatters.eventTypeLabel(l10n, event.eventType)} • ${Formatters.date(event.eventDate, localeCode)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.share_rounded),
            tooltip: l10n.exportPdf,
            onSelected: _handleExport,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'pdf',
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf_rounded),
                  title: Text(l10n.exportPdf),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'csv',
                child: ListTile(
                  leading: const Icon(Icons.table_chart_rounded),
                  title: Text(l10n.exportCsv),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            onSelected: (val) async {
              if (val == 'edit') {
                final updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventFormScreen(existingEvent: event),
                  ),
                );
                if (updated == true) await _loadHeader();
              } else if (val == 'delete') {
                await _confirmDeleteEvent();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: Text(l10n.editEvent),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  l10n.deleteEvent,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Totals Bar
          Container(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _totalTile(
                  '${l10n.receivedLabel} (${_totals.receivedCount})',
                  Formatters.currency(_totals.totalReceivedCash),
                  AppTheme.receivedColor,
                ),
                _totalTile(
                  '${l10n.givenLabel} (${_totals.givenCount})',
                  Formatters.currency(_totals.totalGivenCash),
                  AppTheme.givenColor,
                ),
                _totalTile(
                  l10n.netBalance,
                  Formatters.currency(_totals.netBalance),
                  Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),

          // Tabs
          TabBar(
            controller: _tabController,
            labelStyle:
                const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            tabs: [
              Tab(text: l10n.receivedLabel),
              Tab(text: l10n.givenLabel),
              Tab(text: l10n.summaryLabel),
            ],
          ),

          // Search Box
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _PaginatedEntriesList(
                  key: ValueKey('rec_${_totals.totalEntries}_$_searchQuery'),
                  eventId: widget.eventId,
                  direction: AppConstants.dirReceived,
                  searchQuery: _searchQuery,
                  localeCode: localeCode,
                  onEdit: (e) => _openEntryForm(
                    direction: e.direction,
                    existing: e,
                  ),
                  onDeleted: _loadHeader,
                ),
                _PaginatedEntriesList(
                  key: ValueKey('giv_${_totals.totalEntries}_$_searchQuery'),
                  eventId: widget.eventId,
                  direction: AppConstants.dirGiven,
                  searchQuery: _searchQuery,
                  localeCode: localeCode,
                  onEdit: (e) => _openEntryForm(
                    direction: e.direction,
                    existing: e,
                  ),
                  onDeleted: _loadHeader,
                ),
                _PersonSummaryList(
                  summaries: _summaries,
                  searchQuery: _searchQuery,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final dir = _tabController.index == 1
              ? AppConstants.dirGiven
              : AppConstants.dirReceived;
          _openEntryForm(direction: dir);
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addEntry),
      ),
    );
  }

  Widget _totalTile(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaginatedEntriesList extends ConsumerStatefulWidget {
  const _PaginatedEntriesList({
    super.key,
    required this.eventId,
    required this.direction,
    required this.searchQuery,
    required this.localeCode,
    required this.onEdit,
    required this.onDeleted,
  });

  final int eventId;
  final String direction;
  final String searchQuery;
  final String localeCode;
  final ValueChanged<EntryRow> onEdit;
  final VoidCallback onDeleted;

  @override
  ConsumerState<_PaginatedEntriesList> createState() =>
      _PaginatedEntriesListState();
}

class _PaginatedEntriesListState extends ConsumerState<_PaginatedEntriesList> {
  static const int _pageSize = 50;
  final List<EntryRow> _items = [];
  final ScrollController _scrollCtrl = ScrollController();
  bool _loading = true;
  bool _hasMore = true;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadInitial();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    final rows = await ref.read(repositoryProvider).getEntriesPage(
          eventId: widget.eventId,
          direction: widget.direction,
          searchQuery: widget.searchQuery,
          limit: _pageSize,
          offset: 0,
        );
    if (!mounted) return;
    setState(() {
      _items
        ..clear()
        ..addAll(rows);
      _hasMore = rows.length == _pageSize;
      _loading = false;
    });
  }

  void _onScroll() {
    if (_loadingMore || !_hasMore) return;
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 250) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    final rows = await ref.read(repositoryProvider).getEntriesPage(
          eventId: widget.eventId,
          direction: widget.direction,
          searchQuery: widget.searchQuery,
          limit: _pageSize,
          offset: _items.length,
        );
    if (!mounted) return;
    setState(() {
      _items.addAll(rows);
      _hasMore = rows.length == _pageSize;
      _loadingMore = false;
    });
  }

  Future<void> _deleteEntry(EntryRow entry) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.deleteEntryConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.givenColor),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(repositoryProvider).deleteEntry(entry.id);
      ref.invalidate(eventsWithTotalsProvider);
      widget.onDeleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty) {
      return Center(
        child: Text(
          l10n.noEntriesYet,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    final isReceived = widget.direction == AppConstants.dirReceived;
    final accent = isReceived ? AppTheme.receivedColor : AppTheme.givenColor;

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
      itemCount: _items.length + (_loadingMore ? 1 : 0),
      itemBuilder: (ctx, idx) {
        if (idx >= _items.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final e = _items[idx];
        final subtitleParts = <String>[
          if ((e.village ?? '').isNotEmpty) e.village!,
          Formatters.relationLabel(l10n, e.relation),
          Formatters.date(e.entryDate, widget.localeCode),
        ];

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            onTap: () => widget.onEdit(e),
            title: Text(
              e.personName,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subtitleParts.join(' • ')),
                if (e.giftType == AppConstants.giftItem &&
                    (e.itemDescription ?? '').isNotEmpty)
                  Text(
                    e.itemDescription!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.deepOrange,
                    ),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  e.amount > 0
                      ? Formatters.currency(e.amount)
                      : l10n.itemLabel,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 22),
                  tooltip: l10n.delete,
                  onPressed: () => _deleteEntry(e),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PersonSummaryList extends StatelessWidget {
  const _PersonSummaryList({
    required this.summaries,
    required this.searchQuery,
  });

  final List<PersonSummary> summaries;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = searchQuery.isEmpty
        ? summaries
        : summaries
            .where((s) =>
                s.normalizedName.contains(searchQuery.toLowerCase()) ||
                (s.village ?? '').toLowerCase().contains(searchQuery.toLowerCase()))
            .toList();

    if (filtered.isEmpty) {
      return Center(child: Text(l10n.noPersonResults));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
      itemCount: filtered.length,
      itemBuilder: (ctx, idx) {
        final s = filtered[idx];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            title: Text(
              s.personName,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${s.village != null ? '${s.village} • ' : ''}'
              '${l10n.receivedLabel}: ${Formatters.currency(s.totalReceived)}  |  '
              '${l10n.givenLabel}: ${Formatters.currency(s.totalGiven)}',
            ),
            trailing: Text(
              Formatters.currency(s.netBalance),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: s.netBalance >= 0
                    ? AppTheme.receivedColor
                    : AppTheme.givenColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
