import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/admin_provider.dart';
import 'providers/agreement_provider.dart';
import 'providers/avatar_provider.dart';
import 'providers/auth_form_provider.dart';
import 'providers/bid_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/listing_provider.dart';
import 'providers/moderation_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/service_offer_provider.dart';
import 'providers/review_provider.dart';
import 'providers/session_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/user_skill_provider.dart';
import 'providers/wallet_provider.dart';
import 'services/admin_service.dart';
import 'services/agreement_service.dart';
import 'services/avatar_service.dart';
import 'services/auth_service.dart';
import 'services/bid_service.dart';
import 'services/catalog_service.dart';
import 'services/chat_service.dart';
import 'services/listing_service.dart';
import 'services/moderation_service.dart';
import 'services/notification_service.dart';
import 'services/review_service.dart';
import 'services/service_offer_service.dart';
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
        Provider<CatalogService>(create: (_) => CatalogService()),
        Provider<ServiceOfferService>(create: (_) => ServiceOfferService()),
        Provider<ListingService>(create: (_) => ListingService()),
        Provider<BidService>(create: (_) => BidService()),
        Provider<AgreementService>(create: (_) => AgreementService()),
        Provider<ChatService>(create: (_) => ChatService()),
        Provider<ReviewService>(create: (_) => ReviewService()),
        Provider<ModerationService>(create: (_) => ModerationService()),
        Provider<AdminService>(create: (_) => AdminService()),
        Provider<AvatarService>(create: (_) => AvatarService()),
        Provider<NotificationService>(create: (_) => NotificationService()),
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
        ChangeNotifierProvider<UserSkillProvider>(
          create: (context) => UserSkillProvider(context.read<CatalogService>()),
        ),
        ChangeNotifierProvider<ServiceOfferProvider>(
          create: (context) =>
              ServiceOfferProvider(context.read<ServiceOfferService>()),
        ),
        ChangeNotifierProvider<ListingProvider>(
          create: (context) => ListingProvider(context.read<ListingService>()),
        ),
        ChangeNotifierProvider<BidProvider>(
          create: (context) => BidProvider(
            context.read<BidService>(),
            context.read<NotificationService>(),
          ),
        ),
        ChangeNotifierProvider<AgreementProvider>(
          create: (context) => AgreementProvider(
            context.read<AgreementService>(),
            context.read<NotificationService>(),
          ),
        ),
        ChangeNotifierProvider<ReviewProvider>(
          create: (context) => ReviewProvider(
            context.read<ReviewService>(),
            context.read<NotificationService>(),
          ),
        ),
        ChangeNotifierProvider<ModerationProvider>(
          create: (context) => ModerationProvider(
            context.read<ModerationService>(),
            context.read<NotificationService>(),
          ),
        ),
        ChangeNotifierProvider<AvatarProvider>(
          create: (context) => AvatarProvider(context.read<AvatarService>()),
        ),
        ChangeNotifierProvider<AdminProvider>(
          create: (context) => AdminProvider(context.read<AdminService>()),
        ),
        // 3. Oturuma bağlı: uid değişince cüzdanı yeniden dinler
        ChangeNotifierProxyProvider<SessionProvider, WalletProvider>(
          create: (context) => WalletProvider(context.read<WalletService>()),
          update: (context, session, wallet) => wallet!..bindUser(session.uid),
        ),
        // Katalog sadece profil hazırken dinlenir (rules giriş ister)
        ChangeNotifierProxyProvider<SessionProvider, CatalogProvider>(
          create: (context) => CatalogProvider(context.read<CatalogService>()),
          update: (context, session, catalog) =>
              catalog!..bind(session.isProfileReady),
        ),
        // Favoriler: kullanıcının favori ilan id'leri canlı tutulur
        ChangeNotifierProxyProvider<SessionProvider, FavoriteProvider>(
          create: (context) => FavoriteProvider(context.read<ListingService>()),
          update: (context, session, favorites) =>
              favorites!..bindUser(session.isProfileReady ? session.uid : null),
        ),
        // Sohbetler ve bildirimler: profil hazırken canlı dinlenir
        ChangeNotifierProxyProvider<SessionProvider, ChatProvider>(
          create: (context) => ChatProvider(context.read<ChatService>()),
          update: (context, session, chats) =>
              chats!..bindUser(session.isProfileReady ? session.uid : null),
        ),
        ChangeNotifierProxyProvider<SessionProvider, NotificationProvider>(
          create: (context) => NotificationProvider(context.read<NotificationService>()),
          update: (context, session, notifications) =>
              notifications!..bindUser(session.isProfileReady ? session.uid : null),
        ),
      ],
      child: const SessizMuzayedeApp(),
    ),
  );
}
