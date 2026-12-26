import 'package:isar/isar.dart';

/// A row that is kept on this phone and, when somebody is signed in, in the cloud.
///
/// [id] only means something on this phone. In the cloud a row is found by its
/// owner and its [uid], so two people (or two phones) can never overwrite each
/// other.
abstract interface class SyncedRecord {
  Id get id;
  set id(Id value);

  String? get uid;
  set uid(String? value);

  DateTime? get updatedAt;
  set updatedAt(DateTime? value);

  /// Deleted rows stay as a mark until the cloud and other phones know it.
  bool get isDeleted;
  set isDeleted(bool value);

  bool get needsSync;
  set needsSync(bool value);
}
