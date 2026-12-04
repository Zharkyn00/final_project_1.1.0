import 'package:flutter/material.dart';

import 'package:finwise/app/app.dart';
import 'package:finwise/app/dependencies.dart';
import 'package:finwise/core/config/env.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final deps = await AppDependencies.create(Env.fromEnvironment());
  runApp(FinWiseApp(deps: deps));
}
