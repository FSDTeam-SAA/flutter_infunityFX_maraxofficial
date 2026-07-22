import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/core/localization/app_translations.dart';
import 'package:ifinityfx_maraxofficiel/core/localization/language_controller.dart';
import 'package:ifinityfx_maraxofficiel/feature/auth/presentation/screen/login_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/home/presentation/screen/main_tab_screen.dart';
import 'src/core/di/controller_dependency_injection.dart';
import 'src/core/di/external_service_di.dart';
import 'src/core/di/interface_dependency_injection.dart';
import 'src/core/themes/themes.dart';

GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr');

  final languageController = LanguageController();
  await languageController.init();
  Get.put<LanguageController>(languageController, permanent: true);

  initControllers();
  externalServiceDI();
  initInterfaces();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: Get.find<LanguageController>().locale,
      fallbackLocale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      title: 'williamharri',
      navigatorKey: navigatorKey,
      //initialRoute: RouteHelper.getInitialRoute(),
      theme: AppTheme().lightTheme,
      darkTheme: AppTheme().darkTheme,
      themeMode: ThemeMode.dark,

      // onGenerateRoute: (settings) {
      //   switch (settings.name) {
      //     case RouteNames.splash:
      //       // return MaterialPageRoute(builder: (_) => SplashView());
      //     case RouteNames.login:
      //       return MaterialPageRoute(builder: (_) => LoginView());
      //     // case RouteNames.signup:
      //       // return MaterialPageRoute(builder: (_) => SignUpView());
      //     case RouteNames.appground:
      //       return MaterialPageRoute(builder: (_) => const AppGround());
      //     default:
      //       return null;
      //   }
      // },
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthStatus>(
      future: Get.find<AppPigeon>().currentAuth(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _StartupLoadingScreen();
        }

        final authStatus = snapshot.data;
        if (authStatus is Authenticated) {
          return const BottomNavBarScreen();
        }

        return const LoginScreen();
      },
    );
  }
}

class _StartupLoadingScreen extends StatelessWidget {
  const _StartupLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0c2c56), Color(0xFF081735)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFF11B7FF)),
        ),
      ),
    );
  }
}
