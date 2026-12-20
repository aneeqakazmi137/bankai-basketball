import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/app/app.dart';
import 'package:bankai_basketball/app/app_providers.dart';
import 'package:bankai_basketball/data/db/app_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  runApp(
    ProviderScope(
      overrides: buildAppProviderOverrides(db).cast(),
      child: const BankaiApp(),
    ),
  );
}
