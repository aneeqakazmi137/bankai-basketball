import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Foundational Drift database for BANKAI BASKETBALL.
///
/// Follows PRD section 20 and AGENTS.md tech stack specifications.
@DriftDatabase()
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e])
    : super(e ?? driftDatabase(name: 'bankai_basketball'));

  @override
  int get schemaVersion => 1;
}
