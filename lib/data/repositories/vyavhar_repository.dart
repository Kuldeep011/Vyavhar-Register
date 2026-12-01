import 'package:drift/drift.dart';

import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';
import '../models/summary_models.dart';

/// Repository encapsulating all SQLite queries for events, entries,
/// per-person summaries, autocomplete, and global return-lookup.
class VyavharRepository {
  VyavharRepository(this.db);

  final AppDatabase db;

  // ---------------------------------------------------------------------------
  // Events
  // ---------------------------------------------------------------------------

  Future<int> getEventCount() async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS cnt FROM events;')
        .getSingle();
    return row.read<int>('cnt');
  }

  Future<List<EventWithTotals>> watchOrFetchEventsWithTotals() async {
    final rows = await db.customSelect('''
      SELECT
        e.*,
        COALESCE(SUM(CASE WHEN en.direction = 'received' THEN en.amount ELSE 0 END), 0.0) AS total_received,
        COALESCE(SUM(CASE WHEN en.direction = 'given' THEN en.amount ELSE 0 END), 0.0) AS total_given,
        COALESCE(SUM(CASE WHEN en.direction = 'received' THEN 1 ELSE 0 END), 0) AS received_count,
        COALESCE(SUM(CASE WHEN en.direction = 'given' THEN 1 ELSE 0 END), 0) AS given_count,
        COALESCE(SUM(CASE WHEN en.direction = 'received' AND en.gift_type = 'item' THEN 1 ELSE 0 END), 0) AS received_item_count,
        COALESCE(SUM(CASE WHEN en.direction = 'given' AND en.gift_type = 'item' THEN 1 ELSE 0 END), 0) AS given_item_count
      FROM events e
      LEFT JOIN entries en ON en.event_id = e.id
      GROUP BY e.id
      ORDER BY e.event_date DESC, e.id DESC;
    ''').get();

    return rows.map((r) {
      final event = EventRow(
        id: r.read<int>('id'),
        eventType: r.read<String>('event_type'),
        title: r.read<String>('title'),
        eventDate: r.read<int>('event_date'),
        place: r.readNullable<String>('place'),
        notes: r.readNullable<String>('notes'),
        createdAt: r.read<int>('created_at'),
        updatedAt: r.read<int>('updated_at'),
      );
      final totals = EventTotals(
        totalReceivedCash: r.read<double>('total_received'),
        totalGivenCash: r.read<double>('total_given'),
        receivedCount: r.read<int>('received_count'),
        givenCount: r.read<int>('given_count'),
        receivedItemCount: r.read<int>('received_item_count'),
        givenItemCount: r.read<int>('given_item_count'),
      );
      return EventWithTotals(event: event, totals: totals);
    }).toList();
  }

  Future<EventRow?> getEventById(int id) {
    return (db.select(db.events)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> createEvent({
    required String eventType,
    required String title,
    required int eventDate,
    String? place,
    String? notes,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return db.into(db.events).insert(
          EventsCompanion.insert(
            eventType: eventType,
            title: title.trim(),
            eventDate: eventDate,
            place: Value(_emptyToNull(place)),
            notes: Value(_emptyToNull(notes)),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<void> updateEvent({
    required int id,
    required String eventType,
    required String title,
    required int eventDate,
    String? place,
    String? notes,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (db.update(db.events)..where((t) => t.id.equals(id))).write(
      EventsCompanion(
        eventType: Value(eventType),
        title: Value(title.trim()),
        eventDate: Value(eventDate),
        place: Value(_emptyToNull(place)),
        notes: Value(_emptyToNull(notes)),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteEvent(int id) async {
    await (db.delete(db.events)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Entries (Paginated + Indexed)
  // ---------------------------------------------------------------------------

  Future<EventTotals> getEventTotals(int eventId) async {
    final r = await db.customSelect('''
      SELECT
        COALESCE(SUM(CASE WHEN direction = 'received' THEN amount ELSE 0 END), 0.0) AS total_received,
        COALESCE(SUM(CASE WHEN direction = 'given' THEN amount ELSE 0 END), 0.0) AS total_given,
        COALESCE(SUM(CASE WHEN direction = 'received' THEN 1 ELSE 0 END), 0) AS received_count,
        COALESCE(SUM(CASE WHEN direction = 'given' THEN 1 ELSE 0 END), 0) AS given_count,
        COALESCE(SUM(CASE WHEN direction = 'received' AND gift_type = 'item' THEN 1 ELSE 0 END), 0) AS received_item_count,
        COALESCE(SUM(CASE WHEN direction = 'given' AND gift_type = 'item' THEN 1 ELSE 0 END), 0) AS given_item_count
      FROM entries
      WHERE event_id = ?;
    ''', variables: [Variable.withInt(eventId)]).getSingle();

    return EventTotals(
      totalReceivedCash: r.read<double>('total_received'),
      totalGivenCash: r.read<double>('total_given'),
      receivedCount: r.read<int>('received_count'),
      givenCount: r.read<int>('given_count'),
      receivedItemCount: r.read<int>('received_item_count'),
      givenItemCount: r.read<int>('given_item_count'),
    );
  }

  Future<List<EntryRow>> getEntriesPage({
    required int eventId,
    required String direction,
    String searchQuery = '',
    int limit = 50,
    int offset = 0,
  }) {
    final q = normalizeName(searchQuery);
    final query = db.select(db.entries)
      ..where((t) {
        Expression<bool> cond =
            t.eventId.equals(eventId) & t.direction.equals(direction);
        if (q.isNotEmpty) {
          cond = cond &
              (t.personNameNormalized.like('%$q%') |
                  t.village.lower().like('%$q%') |
                  t.itemDescription.lower().like('%$q%'));
        }
        return cond;
      })
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
      ])
      ..limit(limit, offset: offset);

    return query.get();
  }

  Future<List<EntryRow>> getAllEntriesForEvent(int eventId) {
    return (db.select(db.entries)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.direction),
            (t) => OrderingTerm(expression: t.personName),
          ]))
        .get();
  }

  Future<List<PersonHistoryItem>> getAllEntriesWithEvent() async {
    final rows = await db.customSelect('''
      SELECT en.*, ev.title AS event_title, ev.event_type AS event_type
      FROM entries en
      INNER JOIN events ev ON ev.id = en.event_id
      ORDER BY en.entry_date DESC, en.id DESC;
    ''').get();

    return rows.map((r) {
      return PersonHistoryItem(
        entry: _entryFromRow(r),
        eventTitle: r.read<String>('event_title'),
        eventType: r.read<String>('event_type'),
      );
    }).toList();
  }

  Future<int> createEntry({
    required int eventId,
    required String direction,
    required String personName,
    String? village,
    required String relation,
    required String giftType,
    required double amount,
    String? itemDescription,
    required int entryDate,
    String? notes,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final cleanName = personName.trim();
    return db.into(db.entries).insert(
          EntriesCompanion.insert(
            eventId: eventId,
            direction: direction,
            personName: cleanName,
            personNameNormalized: normalizeName(cleanName),
            village: Value(_emptyToNull(village)),
            relation: Value(relation),
            giftType: Value(giftType),
            amount: Value(amount),
            itemDescription: Value(_emptyToNull(itemDescription)),
            entryDate: entryDate,
            notes: Value(_emptyToNull(notes)),
            createdAt: now,
          ),
        );
  }

  Future<void> updateEntry({
    required int id,
    required String direction,
    required String personName,
    String? village,
    required String relation,
    required String giftType,
    required double amount,
    String? itemDescription,
    required int entryDate,
    String? notes,
  }) async {
    final cleanName = personName.trim();
    await (db.update(db.entries)..where((t) => t.id.equals(id))).write(
      EntriesCompanion(
        direction: Value(direction),
        personName: Value(cleanName),
        personNameNormalized: Value(normalizeName(cleanName)),
        village: Value(_emptyToNull(village)),
        relation: Value(relation),
        giftType: Value(giftType),
        amount: Value(amount),
        itemDescription: Value(_emptyToNull(itemDescription)),
        entryDate: Value(entryDate),
        notes: Value(_emptyToNull(notes)),
      ),
    );
  }

  Future<void> deleteEntry(int id) async {
    await (db.delete(db.entries)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Per-Person Summary & Global Return Lookup
  // ---------------------------------------------------------------------------

  Future<List<PersonSummary>> getEventPersonSummaries(int eventId) async {
    final rows = await db.customSelect('''
      SELECT
        MAX(person_name) AS person_name,
        person_name_normalized,
        MAX(village) AS village,
        MAX(relation) AS relation,
        COALESCE(SUM(CASE WHEN direction = 'received' THEN amount ELSE 0 END), 0.0) AS total_received,
        COALESCE(SUM(CASE WHEN direction = 'given' THEN amount ELSE 0 END), 0.0) AS total_given,
        COALESCE(SUM(CASE WHEN direction = 'received' THEN 1 ELSE 0 END), 0) AS received_count,
        COALESCE(SUM(CASE WHEN direction = 'given' THEN 1 ELSE 0 END), 0) AS given_count
      FROM entries
      WHERE event_id = ?
      GROUP BY person_name_normalized
      ORDER BY total_received DESC, total_given DESC, person_name ASC;
    ''', variables: [Variable.withInt(eventId)]).get();

    return rows.map(_personSummaryFromRow).toList();
  }

  Future<List<PersonSummary>> searchGlobalPersons({
    String query = '',
    int limit = 100,
    int offset = 0,
  }) async {
    final q = normalizeName(query);
    final whereClause = q.isEmpty
        ? ''
        : 'WHERE person_name_normalized LIKE ? OR LOWER(COALESCE(village, \'\')) LIKE ?';
    final vars = q.isEmpty
        ? <Variable>[Variable.withInt(limit), Variable.withInt(offset)]
        : <Variable>[
            Variable.withString('%$q%'),
            Variable.withString('%$q%'),
            Variable.withInt(limit),
            Variable.withInt(offset),
          ];

    final rows = await db.customSelect('''
      SELECT
        MAX(person_name) AS person_name,
        person_name_normalized,
        MAX(village) AS village,
        MAX(relation) AS relation,
        COALESCE(SUM(CASE WHEN direction = 'received' THEN amount ELSE 0 END), 0.0) AS total_received,
        COALESCE(SUM(CASE WHEN direction = 'given' THEN amount ELSE 0 END), 0.0) AS total_given,
        COALESCE(SUM(CASE WHEN direction = 'received' THEN 1 ELSE 0 END), 0) AS received_count,
        COALESCE(SUM(CASE WHEN direction = 'given' THEN 1 ELSE 0 END), 0) AS given_count
      FROM entries
      $whereClause
      GROUP BY person_name_normalized
      ORDER BY MAX(created_at) DESC, person_name ASC
      LIMIT ? OFFSET ?;
    ''', variables: vars).get();

    return rows.map(_personSummaryFromRow).toList();
  }

  Future<PersonHistory?> getPersonHistory(String normalizedName) async {
    final norm = normalizeName(normalizedName);
    if (norm.isEmpty) return null;

    final rows = await db.customSelect('''
      SELECT en.*, ev.title AS event_title, ev.event_type AS event_type
      FROM entries en
      INNER JOIN events ev ON ev.id = en.event_id
      WHERE en.person_name_normalized = ?
      ORDER BY en.entry_date DESC, en.id DESC;
    ''', variables: [Variable.withString(norm)]).get();

    if (rows.isEmpty) return null;

    double totalReceived = 0;
    double totalGiven = 0;
    int receivedCount = 0;
    int givenCount = 0;
    String displayName = '';
    String? village;
    String? relation;

    final items = <PersonHistoryItem>[];
    for (final r in rows) {
      final entry = _entryFromRow(r);
      if (displayName.isEmpty) displayName = entry.personName;
      village ??= entry.village;
      relation ??= entry.relation;
      if (entry.direction == AppConstants.dirReceived) {
        totalReceived += entry.amount;
        receivedCount++;
      } else {
        totalGiven += entry.amount;
        givenCount++;
      }
      items.add(PersonHistoryItem(
        entry: entry,
        eventTitle: r.read<String>('event_title'),
        eventType: r.read<String>('event_type'),
      ));
    }

    return PersonHistory(
      summary: PersonSummary(
        personName: displayName,
        normalizedName: norm,
        village: village,
        relation: relation,
        totalReceived: totalReceived,
        totalGiven: totalGiven,
        receivedCount: receivedCount,
        givenCount: givenCount,
      ),
      items: items,
    );
  }

  /// Autocomplete suggestions for person name (fast indexed prefix/substring match).
  Future<List<PersonSuggestion>> getPersonSuggestions(String query) async {
    final q = normalizeName(query);
    if (q.isEmpty) return [];

    final rows = await db.customSelect('''
      SELECT
        MAX(person_name) AS person_name,
        person_name_normalized,
        MAX(village) AS village,
        MAX(relation) AS relation
      FROM entries
      WHERE person_name_normalized LIKE ?
      GROUP BY person_name_normalized
      ORDER BY MAX(created_at) DESC
      LIMIT 12;
    ''', variables: [Variable.withString('%$q%')]).get();

    return rows
        .map((r) => PersonSuggestion(
              personName: r.read<String>('person_name'),
              normalizedName: r.read<String>('person_name_normalized'),
              village: r.readNullable<String>('village'),
              relation: r.readNullable<String>('relation'),
            ))
        .toList();
  }

  /// Autocomplete suggestions for village/city.
  Future<List<String>> getVillageSuggestions(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    final rows = await db.customSelect('''
      SELECT DISTINCT village
      FROM entries
      WHERE village IS NOT NULL AND LOWER(village) LIKE ?
      ORDER BY village ASC
      LIMIT 10;
    ''', variables: [Variable.withString('%$q%')]).get();

    return rows.map((r) => r.read<String>('village')).toList();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  String? _emptyToNull(String? val) {
    if (val == null) return null;
    final trimmed = val.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  PersonSummary _personSummaryFromRow(QueryRow r) {
    return PersonSummary(
      personName: r.read<String>('person_name'),
      normalizedName: r.read<String>('person_name_normalized'),
      village: r.readNullable<String>('village'),
      relation: r.readNullable<String>('relation'),
      totalReceived: r.read<double>('total_received'),
      totalGiven: r.read<double>('total_given'),
      receivedCount: r.read<int>('received_count'),
      givenCount: r.read<int>('given_count'),
    );
  }

  EntryRow _entryFromRow(QueryRow r) {
    return EntryRow(
      id: r.read<int>('id'),
      eventId: r.read<int>('event_id'),
      direction: r.read<String>('direction'),
      personName: r.read<String>('person_name'),
      personNameNormalized: r.read<String>('person_name_normalized'),
      village: r.readNullable<String>('village'),
      relation: r.read<String>('relation'),
      giftType: r.read<String>('gift_type'),
      amount: r.read<double>('amount'),
      itemDescription: r.readNullable<String>('item_description'),
      entryDate: r.read<int>('entry_date'),
      notes: r.readNullable<String>('notes'),
      createdAt: r.read<int>('created_at'),
    );
  }
}
