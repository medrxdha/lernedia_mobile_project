import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/services/fcm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FcmService.init();
  runApp(const LernediaApp());
}