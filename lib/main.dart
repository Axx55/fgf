import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/services/auth_service/custom_auth_service.dart';
import 'core/themes/app_theme.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/user_type_provider.dart';
import 'presentation/providers/requests_provider.dart';
import 'presentation/providers/bills_provider.dart';
import 'presentation/providers/parent_profile_provider.dart';
import 'presentation/providers/notifications_provider.dart';
import 'presentation/providers/subscriptions_provider.dart';
import 'presentation/providers/add_child_wizard_provider.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/pages/main_navigation_page.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/register_page.dart';
import 'presentation/pages/add_child_wizard_page.dart';
import 'presentation/pages/requests_page.dart';
import 'presentation/pages/bills_main_page.dart';
import 'presentation/pages/subscriptions_simple_page.dart';
import 'presentation/pages/all_trips_page.dart';
import 'presentation/pages/complaints_page.dart';
import 'presentation/pages/new_complaint_page.dart';
import 'presentation/pages/ratings_page.dart';
import 'presentation/pages/customer_support_page.dart';
import 'presentation/pages/terms_and_conditions_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
  );

  final supabase = Supabase.instance.client;
  final authService = CustomAuthService(supabase: supabase);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => UserTypeProvider()),
        ChangeNotifierProvider(create: (_) => RequestsProvider(supabase)),
        ChangeNotifierProvider(create: (_) => BillsProvider(supabase)),
        ChangeNotifierProvider(create: (_) => ParentProfileProvider(supabase)),
        ChangeNotifierProvider(create: (_) => NotificationsProvider(supabase)),
        ChangeNotifierProvider(create: (_) => SubscriptionsProvider(supabase)),
        ChangeNotifierProvider(create: (_) => AddChildWizardProvider(supabase)),
      ],
      child: const MasaratApp(),
    ),
  );
}

class MasaratApp extends StatelessWidget {
  const MasaratApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'SA')],
      locale: const Locale('ar', 'SA'),
      home: const SplashScreen(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginPage());
          case '/register':
            return MaterialPageRoute(builder: (_) => const RegisterPage());
          case '/main':
            return MaterialPageRoute(
              builder: (_) => const MainNavigationPage(),
            );
          case '/add-child':
            final args = settings.arguments as Map<String, dynamic>?;
            final editRequest = args?['editRequest'] as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => AddChildWizardPage(editRequest: editRequest),
            );
          case '/requests':
            return MaterialPageRoute(builder: (_) => const RequestsPage());
          case '/bills':
            return MaterialPageRoute(builder: (_) => const BillsMainPage());
          case '/subscriptions':
            return MaterialPageRoute(
              builder: (_) => const SubscriptionsSimplePage(),
            );
          case '/trips':
            return MaterialPageRoute(builder: (_) => const AllTripsPage());
          case '/complaints':
            return MaterialPageRoute(builder: (_) => const ComplaintsPage());
          case '/new-complaint':
            return MaterialPageRoute(builder: (_) => const NewComplaintPage());
          case '/ratings':
            return MaterialPageRoute(builder: (_) => const RatingsPage());
          case '/support':
            return MaterialPageRoute(
              builder: (_) => const CustomerSupportPage(),
            );
          case '/terms':
            return MaterialPageRoute(
              builder: (_) => const TermsAndConditionsPage(),
            );
          default:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
        }
      },
    );
  }
}
