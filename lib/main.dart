import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/config.dart';
import 'cubits/cubits.dart';
import 'services/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar la base de datos local
  await DatabaseService.init();

  runApp(const ApiStoreApp());
}

/// Aplicación principal de API Store
class ApiStoreApp extends StatelessWidget {
  const ApiStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Proveedor del ApiCubit
        BlocProvider<ApiCubit>(create: (context) => ApiCubit()),
        // Proveedor del PreferenceCubit
        BlocProvider<PreferenceCubit>(create: (context) => PreferenceCubit()),
      ],
      child: MaterialApp.router(
        title: 'API Store',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            elevation: 4,
          ),
        ),
        routerConfig: AppRouter.router,
      ),
    );
  }
}
