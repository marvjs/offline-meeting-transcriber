import 'package:local_database_client/'
    'local_database_client.dart';
import 'package:test/test.dart';

void main() {
  group('FakeLocalDatabaseClient', () {
    late FakeLocalDatabaseClient database;

    setUp(() async {
      database = FakeLocalDatabaseClient();
      await database.initialize();
    });

    group('initialize', () {
      test('operations fail before initialization', () async {
        final uninitializedDatabase = FakeLocalDatabaseClient();

        expect(
          () => uninitializedDatabase.readAll(collection: 'todos'),
          throwsA(isA<ReadRecordFailure>()),
        );
      });

      test('can be called more than once', () async {
        await database.initialize();
        await database.initialize();

        final records = await database.readAll(collection: 'todos');

        expect(records, isEmpty);
      });
    });

    group('insert', () {
      test('inserts a document', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{
            'id': 'todo-1',
            'title': 'First todo',
            'completed': false,
          },
        );

        final record = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(record, <String, dynamic>{
          'id': 'todo-1',
          'title': 'First todo',
          'completed': false,
        });
      });

      test('normalizes collection name and ID', () async {
        await database.insert(
          collection: '  todos  ',
          data: <String, dynamic>{'id': '  todo-1  ', 'title': 'First todo'},
        );

        final record = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(record?['id'], 'todo-1');
        expect(record?['title'], 'First todo');
      });

      test('replaces an existing document having the same ID', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-1', 'title': 'Old title'},
        );

        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-1', 'title': 'New title'},
        );

        final records = await database.readAll(collection: 'todos');

        expect(records, hasLength(1));
        expect(records.single['title'], 'New title');
      });

      test('throws when the collection name is empty', () {
        expect(
          () => database.insert(
            collection: '   ',
            data: <String, dynamic>{'id': 'todo-1'},
          ),
          throwsA(isA<InsertRecordFailure>()),
        );
      });

      test('throws when the ID is missing', () {
        expect(
          () => database.insert(
            collection: 'todos',
            data: <String, dynamic>{'title': 'Missing ID'},
          ),
          throwsA(isA<InsertRecordFailure>()),
        );
      });

      test('throws when the ID is empty', () {
        expect(
          () => database.insert(
            collection: 'todos',
            data: <String, dynamic>{'id': '   '},
          ),
          throwsA(isA<InsertRecordFailure>()),
        );
      });

      test('throws for non-JSON-compatible values', () {
        expect(
          () => database.insert(
            collection: 'todos',
            data: <String, dynamic>{
              'id': 'todo-1',
              'created_at': DateTime.utc(2026, 9, 8),
            },
          ),
          throwsA(isA<InsertRecordFailure>()),
        );
      });

      test('does not retain the caller map reference', () async {
        final source = <String, dynamic>{
          'id': 'todo-1',
          'title': 'Original title',
          'metadata': <String, dynamic>{'priority': 'high'},
        };

        await database.insert(collection: 'todos', data: source);

        source['title'] = 'Changed title';

        final metadata = source['metadata'] as Map<String, dynamic>;

        metadata['priority'] = 'low';

        final stored = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(stored?['title'], 'Original title');

        expect(
          (stored?['metadata'] as Map<String, dynamic>)['priority'],
          'high',
        );
      });
    });

    group('readById', () {
      test('returns null when the document does not exist', () async {
        final result = await database.readById(
          collection: 'todos',
          id: 'missing',
        );

        expect(result, isNull);
      });

      test('returns an independent copy', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{
            'id': 'todo-1',
            'title': 'Original title',
            'tags': <String>['one', 'two'],
          },
        );

        final firstRead = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        firstRead!['title'] = 'Modified externally';

        final tags = firstRead['tags'] as List<dynamic>;
        tags.add('three');

        final secondRead = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(secondRead?['title'], 'Original title');

        expect(secondRead?['tags'], <dynamic>['one', 'two']);
      });
    });

    group('readAll', () {
      test('returns an empty list for a missing collection', () async {
        final records = await database.readAll(collection: 'todos');

        expect(records, isEmpty);
      });

      test('returns every document in the collection', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-1', 'title': 'First'},
        );

        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-2', 'title': 'Second'},
        );

        await database.insert(
          collection: 'users',
          data: <String, dynamic>{'id': 'user-1', 'name': 'User'},
        );

        final todos = await database.readAll(collection: 'todos');

        expect(todos, hasLength(2));

        expect(todos.map((record) => record['id']).toSet(), <String>{
          'todo-1',
          'todo-2',
        });
      });

      test('returns independent document copies', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-1', 'title': 'Original title'},
        );

        final records = await database.readAll(collection: 'todos');

        records.single['title'] = 'Changed externally';

        final stored = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(stored?['title'], 'Original title');
      });
    });

    group('update', () {
      test('updates an existing document', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-1', 'title': 'Old title'},
        );

        await database.update(
          collection: 'todos',
          id: 'todo-1',
          data: <String, dynamic>{'title': 'New title', 'completed': true},
        );

        final stored = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(stored, <String, dynamic>{
          'id': 'todo-1',
          'title': 'New title',
          'completed': true,
        });
      });

      test('uses the method ID instead of an ID in data', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-1', 'title': 'Old title'},
        );

        await database.update(
          collection: 'todos',
          id: 'todo-1',
          data: <String, dynamic>{'id': 'different-id', 'title': 'New title'},
        );

        final stored = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(stored?['id'], 'todo-1');

        final differentRecord = await database.readById(
          collection: 'todos',
          id: 'different-id',
        );

        expect(differentRecord, isNull);
      });

      test('fails when the document does not exist', () {
        expect(
          () => database.update(
            collection: 'todos',
            id: 'missing',
            data: <String, dynamic>{'title': 'New title'},
          ),
          throwsA(isA<UpdateRecordFailure>()),
        );
      });
    });

    group('delete', () {
      test('deletes an existing document', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-1', 'title': 'First todo'},
        );

        await database.delete(collection: 'todos', id: 'todo-1');

        final result = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(result, isNull);
      });

      test('does not fail when the document is missing', () async {
        await database.delete(collection: 'todos', id: 'missing');

        final records = await database.readAll(collection: 'todos');

        expect(records, isEmpty);
      });
    });

    group('upsertAll', () {
      test('inserts multiple collections atomically', () async {
        await database.upsertAll(
          collections: <String, List<Map<String, dynamic>>>{
            'todos': <Map<String, dynamic>>[
              <String, dynamic>{'id': 'todo-1', 'title': 'First todo'},
              <String, dynamic>{'id': 'todo-2', 'title': 'Second todo'},
            ],
            'users': <Map<String, dynamic>>[
              <String, dynamic>{'id': 'user-1', 'name': 'User One'},
            ],
          },
        );

        final todos = await database.readAll(collection: 'todos');

        final users = await database.readAll(collection: 'users');

        expect(todos, hasLength(2));
        expect(users, hasLength(1));
      });

      test('replaces records with matching IDs', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{
            'id': 'todo-1',
            'title': 'Local title',
            'completed': false,
          },
        );

        await database.upsertAll(
          collections: <String, List<Map<String, dynamic>>>{
            'todos': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'todo-1',
                'title': 'Backup title',
                'completed': true,
              },
            ],
          },
        );

        final restored = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(restored?['title'], 'Backup title');
        expect(restored?['completed'], isTrue);
      });

      test('preserves local records absent from restoration', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{
            'id': 'local-only',
            'title': 'Local-only record',
          },
        );

        await database.upsertAll(
          collections: <String, List<Map<String, dynamic>>>{
            'todos': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'backup-record',
                'title': 'Backup record',
              },
            ],
          },
        );

        final records = await database.readAll(collection: 'todos');

        expect(records, hasLength(2));

        expect(records.map((record) => record['id']).toSet(), <String>{
          'local-only',
          'backup-record',
        });
      });

      test('does nothing for empty collections map', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{'id': 'todo-1', 'title': 'Existing'},
        );

        await database.upsertAll(
          collections: const <String, List<Map<String, dynamic>>>{},
        );

        final records = await database.readAll(collection: 'todos');

        expect(records, hasLength(1));
      });

      test('accepts a collection containing no records', () async {
        await database.upsertAll(
          collections: const <String, List<Map<String, dynamic>>>{
            'todos': <Map<String, dynamic>>[],
          },
        );

        final records = await database.readAll(collection: 'todos');

        expect(records, isEmpty);
      });

      test('rejects duplicate IDs in one collection', () {
        expect(
          () => database.upsertAll(
            collections: <String, List<Map<String, dynamic>>>{
              'todos': <Map<String, dynamic>>[
                <String, dynamic>{'id': 'todo-1', 'title': 'First version'},
                <String, dynamic>{'id': 'todo-1', 'title': 'Second version'},
              ],
            },
          ),
          throwsA(isA<UpsertRecordsFailure>()),
        );
      });

      test('rejects records without an ID', () {
        expect(
          () => database.upsertAll(
            collections: <String, List<Map<String, dynamic>>>{
              'todos': <Map<String, dynamic>>[
                <String, dynamic>{'title': 'Missing ID'},
              ],
            },
          ),
          throwsA(isA<UpsertRecordsFailure>()),
        );
      });

      test('rejects empty collection names', () {
        expect(
          () => database.upsertAll(
            collections: <String, List<Map<String, dynamic>>>{
              '   ': <Map<String, dynamic>>[
                <String, dynamic>{'id': 'todo-1'},
              ],
            },
          ),
          throwsA(isA<UpsertRecordsFailure>()),
        );
      });

      test('rejects non-JSON-compatible values', () {
        expect(
          () => database.upsertAll(
            collections: <String, List<Map<String, dynamic>>>{
              'todos': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'todo-1',
                  'created_at': DateTime.utc(2026, 9, 8),
                },
              ],
            },
          ),
          throwsA(isA<UpsertRecordsFailure>()),
        );
      });

      test('does not partially write when validation fails', () async {
        await database.insert(
          collection: 'todos',
          data: <String, dynamic>{
            'id': 'existing',
            'title': 'Existing document',
          },
        );

        await expectLater(
          database.upsertAll(
            collections: <String, List<Map<String, dynamic>>>{
              'todos': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'valid-new-record',
                  'title': 'Should not be written',
                },
                <String, dynamic>{'title': 'Missing ID'},
              ],
            },
          ),
          throwsA(isA<UpsertRecordsFailure>()),
        );

        final records = await database.readAll(collection: 'todos');

        expect(records, hasLength(1));
        expect(records.single['id'], 'existing');

        final partiallyWritten = await database.readById(
          collection: 'todos',
          id: 'valid-new-record',
        );

        expect(partiallyWritten, isNull);
      });

      test('does not retain restoration map references', () async {
        final restoredDocument = <String, dynamic>{
          'id': 'todo-1',
          'title': 'Original backup title',
          'labels': <String>['important'],
        };

        await database.upsertAll(
          collections: <String, List<Map<String, dynamic>>>{
            'todos': <Map<String, dynamic>>[restoredDocument],
          },
        );

        restoredDocument['title'] = 'Changed after restore';

        final labels = restoredDocument['labels'] as List<String>;

        labels.add('modified');

        final stored = await database.readById(
          collection: 'todos',
          id: 'todo-1',
        );

        expect(stored?['title'], 'Original backup title');

        expect(stored?['labels'], <dynamic>['important']);
      });
    });
  });
}
