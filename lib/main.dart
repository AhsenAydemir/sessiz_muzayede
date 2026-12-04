import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/session_provider.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Türkçe tarih biçimleri için
  await initializeDateFormatting('tr_TR');

  runApp(
    MultiProvider(
      providers: [
        // Servisler: durumsuz, tek örnek
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<UserService>(create: (_) => UserService()),
        // Oturum durumu
        ChangeNotifierProvider<SessionProvider>(
          create: (context) => SessionProvider(
            context.read<AuthService>(),
            context.read<UserService>(),
          ),
        ),
      ],
      child: const SessizMuzayedeApp(),
    ),
  );
}
