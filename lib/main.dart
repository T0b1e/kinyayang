import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kinyayang/app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('th_TH', null);
  runApp(const KinyayangApp());
}
