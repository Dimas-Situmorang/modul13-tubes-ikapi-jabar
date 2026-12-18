import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/api_config.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/book_cubit.dart';
import 'cubits/connectivity_cubit.dart';
import 'cubits/loan_cubit.dart';
import 'cubits/publisher_cubit.dart';
import 'cubits/theme_cubit.dart';
import 'data/local_db.dart';
import 'pages/home_page.dart';
import 'services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = ApiConfig.offlineFirst ? LocalDb() : null;
  if (db != null) await db.database;
  runApp(AppRoot(api: ApiService(), db: db));
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.api, required this.db});
  final ApiService api;
  final LocalDb? db;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AuthCubit(api, db)),
      BlocProvider(create: (_) => BookCubit(api, db)),
      BlocProvider(create: (_) => LoanCubit(api, db)),
      BlocProvider(create: (_) => PublisherCubit(api, db)),
      BlocProvider(create: (_) => ThemeCubit(db)),
      BlocProvider(create: (_) => ConnectivityCubit()),
    ],
    child: BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) => MaterialApp(
        title: ApiConfig.appTitle,
        debugShowCheckedModeBanner: false,
        themeMode: mode,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF185A7D)),
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF185A7D),
            brightness: Brightness.dark,
          ),
        ),
        home: HomePage(api: api, db: db),
      ),
    ),
  );
}
