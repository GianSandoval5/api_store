import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/app_theme.dart';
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
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
