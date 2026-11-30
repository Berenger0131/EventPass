import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize date locale data for French formatting
  try {
    await initializeDateFormatting('fr_FR', null);
  } catch (_) {}

  // Initialise the GetIt service locator.
  await setupLocator();

  // Kick off the initial auth check so the router can decide where to land.
  getIt<AuthBloc>().add(const AuthCheckRequested());

  runApp(const EventPassApp());
}
