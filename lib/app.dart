// FixMyStreet — App entry point
// ponytail: DI init, then AppView

import 'package:flutter/material.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/views/app_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDI.init();
  runApp(const AppView());
}
