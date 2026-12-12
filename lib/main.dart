// FixMyStreet — main entrypoint shim
// ponytail: delegates to AppView; DI init + Riverpod override here.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/core/firebase_bootstrap.dart';
import 'package:fixmycity/data/providers.dart';
import 'package:fixmycity/views/app_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDI.init();
  await initFirebaseIfConfigured();
  runApp(
    ProviderScope(
      overrides: [
        localStorageProvider.overrideWithValue(AppDI.instance.localStorage),
      ],
      child: const AppView(),
    ),
  );
}
