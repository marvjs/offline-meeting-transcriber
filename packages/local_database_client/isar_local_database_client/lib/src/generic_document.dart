import 'package:isar/isar.dart';

part 'generic_document.g.dart';

/// A domain-agnostic document stored as JSON in Isar.
@collection
class GenericDocument {
  /// Internal Isar identifier.
  Id id = Isar.autoIncrement;

  /// Collision-safe key generated from collectionName and documentId.
  ///
  /// `replace: true` allows insert/upsert operations to replace an existing
  /// document having the same composite key.
  @Index(unique: true, replace: true)
  late String compositeKey;

  /// Logical collection containing this document.
  @Index()
  late String collectionName;

  /// Domain-level document identifier.
  late String documentId;

  /// JSON-encoded document.
  late String data;
}