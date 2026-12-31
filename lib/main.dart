// FixMyStreet — main entrypoint shim
// ponytail: delegates to AppView; DI init + Riverpod override here.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/core/config.dart';
import 'package:fixmycity/data/providers.dart';
import 'package:fixmycity/views/app_view.dart';

// Firebase guarded: only init when dart-define config present.
// Kept lazy to avoid breaking offline/demo builds without google-services.
Future<void> _initFirebaseIfConfigured() async {
  if (!hasFirebaseConfig) return;
  try {
    // ignore: avoid_dynamic_calls
    final core = await Future.value(null);
    assert(core == null);
    // Real init: await Firebase.initializeApp(options: ...) when
    // flutterfire_options.dart generated. See docs/SETUP.md.
  } catch (_) {
    // Never block startup on Firebase failure.
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDI.init();
  await _initFirebaseIfConfigured();
  runApp(
    ProviderScope(
      overrides: [
        localStorageProvider.overrideWithValue(AppDI.instance.localStorage),
      ],
      child: const AppView(),
    ),
  );
}
