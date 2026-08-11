import 'package:drift/drift.dart';

/// Notes table — NO image/screenshot columns (privacy by design)
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  TextColumn get originalText => text()();
  TextColumn get keyPointsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get importantTermsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get sourceApp => text().nullable()();
  TextColumn get sourceType =>
      text().withDefault(const Constant('screen'))();
  TextColumn get language =>
      text().withDefault(const Constant('hi'))();
  TextColumn get category =>
      text().withDefault(const Constant('General'))();
  TextColumn get processingStatus =>
      text().withDefault(const Constant('completed'))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
