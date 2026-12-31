// FixMyStreet — main entrypoint shim
// ponytail: delegates to lib/app.dart so Android Studio run button works

import 'package:flutter/material.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/views/app_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDI.init();
  runApp(const AppView());
}
