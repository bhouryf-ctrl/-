import 'package:drift/drift.dart';

part 'local_db.g.dart';

/// Copie locale (Drift / SQLite) des données du foyer, lue par l'application
/// même sans réseau, et file d'attente des modifications à envoyer.

class LocalLists extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text()();
  TextColumn get title => text()();
  TextColumn get status => text()();
  TextColumn get shopperId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalItems extends Table {
  TextColumn get id => text()();
  TextColumn get listId => text()();
  TextColumn get status => text()();
  TextColumn get barcode => text().nullable()();

  /// L'article complet (ListItem.toLocalJson), produit compris.
  TextColumn get data => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Modification faite sur le téléphone, pas encore reçue par le serveur.
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get kind => text()();

  /// Article ou liste concerné, pour regrouper et protéger les modifications.
  TextColumn get target => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [LocalLists, LocalItems, KeyValues, Outbox])
class LocalDb extends _$LocalDb {
  LocalDb(super.e);

  @override
  int get schemaVersion => 1;

  /// Tout effacer (déconnexion, suppression du compte).
  Future<void> clearAll() => transaction(() async {
        for (final t in allTables) {
          await delete(t).go();
        }
      });
}
