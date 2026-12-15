import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/app_theme.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/cart_cubit.dart';
import 'cubits/catalog_cubit.dart';
import 'cubits/connectivity_cubit.dart';
import 'cubits/theme_cubit.dart';
import 'pages/home_page.dart';
import 'services/api_service.dart';
import 'services/local_db.dart';
import 'services/prefs_service.dart';
import 'utils/helpers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = PrefsService();
  final db = LocalDb.instance;
  final savedTheme = await prefs.getThemeMode();

  runApp(IkapiJabarApp(
    prefs: prefs,
    db: db,
    api: ApiService(prefs: prefs),
    initialThemeMode: savedTheme,
  ));
}

class IkapiJabarApp extends StatelessWidget {
  final PrefsService prefs;
  final LocalDb db;
  final ApiService api;
  final ThemeMode initialThemeMode;
  final ConnectivityCubit? connectivityCubit;

  IkapiJabarApp({
    super.key,
    PrefsService? prefs,
    LocalDb? db,
    ApiService? api,
    this.initialThemeMode = ThemeMode.light,
    this.connectivityCubit,
  })  : prefs = prefs ?? PrefsService(),
        db = db ?? LocalDb.instance,
        api = api ?? ApiService(prefs: prefs ?? PrefsService());

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ThemeCubit(prefs, initialMode: initialThemeMode),
        ),
        BlocProvider(
          create: (_) => connectivityCubit ?? ConnectivityCubit(),
        ),
        BlocProvider(create: (_) => AuthCubit(api)..checkSession()),
        BlocProvider(
          create: (_) => CatalogCubit(api, db, prefs)..loadCatalog(),
        ),
        BlocProvider(
          create: (_) => CartCubit(db)..loadLocalCartAndOrders(),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (prev, curr) => curr.message != null,
            listener: (context, state) {
              showAppSnack(state.message!, isError: state.isError);
            },
          ),
          BlocListener<ConnectivityCubit, bool>(
            listenWhen: (prev, curr) => prev != curr,
            listener: (context, isOnline) {
              if (isOnline) {
                context.read<CatalogCubit>().syncCatalog();
              }
            },
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'IKAPI Store Jawa Barat',
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: messengerKey,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              home: const HomePage(),
            );
          },
        ),
      ),
    );
  }
}
