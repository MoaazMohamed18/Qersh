import 'package:flutter/material.dart';
import 'core/qersh_controller.dart';
import 'core/database/qersh_database.dart';
import 'features/transactions/data/qersh_repository.dart';
import 'qersh_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = QershRepository(QershDatabase.instance);
  runApp(QershApp(controller: QershController(repository)));
}
