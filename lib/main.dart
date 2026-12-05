import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/auth_form_provider.dart';
import 'providers/session_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/wallet_provider.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'services/wallet_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Türkçe tarih biçimleri için
  await initializeDateFormatting('tr_TR');

  runApp(
    MultiProvider(
      providers: [
        // 1. Servisler: durumsuz, tek örnek
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<UserService>(create: (_) => UserService()),
        Provider<WalletService>(create: (_) => WalletService()),
        // 2. Oturum ve uygulama durumu
        ChangeNotifierProvider<SessionProvider>(
          create: (context) => SessionProvider(
            context.read<AuthService>(),
            context.read<UserService>(),
          ),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
        ChangeNotifierProvider<AuthFormProvider>(
          create: (context) => AuthFormProvider(
            context.read<AuthService>(),
            context.read<UserService>(),
          ),
        ),
        // 3. Oturuma bağlı: uid değişince cüzdanı yeniden dinler
        ChangeNotifierProxyProvider<SessionProvider, WalletProvider>(
          create: (context) => WalletProvider(context.read<WalletService>()),
          update: (context, session, wallet) => wallet!..bindUser(session.uid),
        ),
      ],
      child: const SessizMuzayedeApp(),
    ),
  );
}
