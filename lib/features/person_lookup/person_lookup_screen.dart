import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/summary_models.dart';
import '../../l10n/app_localizations.dart';

class PersonLookupScreen extends ConsumerStatefulWidget {
  const PersonLookupScreen({super.key});

  @override
  ConsumerState<PersonLookupScreen> createState() => _PersonLookupScreenState();
}

class _PersonLookupScreenState extends ConsumerState<PersonLookupScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  List<PersonSummary> _results = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    final list = await ref
        .read(repositoryProvider)
        .searchGlobalPersons(query: q, limit: 150);
    if (!mounted) return;
    setState(() {
      _results = list;
      _loading = false;
    });
  }

  void _onChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      _search(val);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.lookupTab)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: l10n.searchPersonHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _search('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noPersonResults,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _search(_searchCtrl.text),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                          itemCount: _results.length,
                          itemBuilder: (ctx, idx) {
                            final p = _results[idx];
                            final net = p.netBalance;
                            final statusText = net > 0
                                ? l10n.weShouldReturn
                                : (net < 0 ? l10n.theyOweUs : l10n.settled);
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => _PersonHistoryScreen(
                                      normalizedName: p.normalizedName,
                                      displayName: p.personName,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  p.personName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if ((p.village ?? '').isNotEmpty)
                                      Text(p.village!),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${l10n.receivedLabel}: ${Formatters.currency(p.totalReceived)}  •  '
                                      '${l10n.givenLabel}: ${Formatters.currency(p.totalGiven)}',
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      Formatters.currency(net.abs()),
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: net >= 0
                                            ? AppTheme.receivedColor
                                            : AppTheme.givenColor,
                                      ),
                                    ),
                                    Text(
                                      statusText,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _PersonHistoryScreen extends ConsumerWidget {
  const _PersonHistoryScreen({
    required this.normalizedName,
    required this.displayName,
  });

  final String normalizedName;
  final String displayName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = ref.watch(localeProvider).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(displayName)),
      body: FutureBuilder<PersonHistory?>(
        future: ref.read(repositoryProvider).getPersonHistory(normalizedName),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final history = snap.data;
          if (history == null) {
            return Center(child: Text(l10n.noPersonResults));
          }
          final s = history.summary;
          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat(
                        l10n.theyGaveUs,
                        Formatters.currency(s.totalReceived),
                        AppTheme.receivedColor,
                      ),
                      _stat(
                        l10n.weGaveThem,
                        Formatters.currency(s.totalGiven),
                        AppTheme.givenColor,
                      ),
                      _stat(
                        l10n.netBalance,
                        Formatters.currency(s.netBalance),
                        Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...history.items.map((item) {
                final e = item.entry;
                final isRec = e.direction == AppConstants.dirReceived;
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (isRec
                              ? AppTheme.receivedColor
                              : AppTheme.givenColor)
                          .withValues(alpha: 0.14),
                      child: Icon(
                        isRec
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        color:
                            isRec ? AppTheme.receivedColor : AppTheme.givenColor,
                      ),
                    ),
                    title: Text(
                      item.eventTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${isRec ? l10n.receivedLabel : l10n.givenLabel} • '
                      '${Formatters.date(e.entryDate, localeCode)}'
                      '${(e.itemDescription ?? '').isNotEmpty ? ' • ${e.itemDescription}' : ''}',
                    ),
                    trailing: Text(
                      e.amount > 0
                          ? Formatters.currency(e.amount)
                          : l10n.itemLabel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color:
                            isRec ? AppTheme.receivedColor : AppTheme.givenColor,
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String label, String val, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          val,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
