import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo_app/Screens/Search_Screen.dart';
import 'Screens/Login_Screen.dart';
import 'Screens/Register_Screen.dart';
import 'Screens/Home_Screen.dart';
import 'Screens/Statistics_Screen.dart';
import 'Screens/Profile_Screen.dart';
import 'Providers/Auth_Provider.dart';
import 'Providers/Todo_Providers.dart';
import 'constants/app_styles.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TodoProvider()),
      ],
      child: MaterialApp(
        title: 'To-Do List App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
          fontFamily: AppStyles.fontFamily,
          textTheme: const TextTheme(
            displayLarge: AppStyles.heading1,
            displayMedium: AppStyles.heading2,
            displaySmall: AppStyles.heading3,
            headlineLarge: AppStyles.heading1,
            headlineMedium: AppStyles.heading2,
            headlineSmall: AppStyles.heading3,
            titleLarge: AppStyles.labelLarge,
            titleMedium: AppStyles.labelMedium,
            titleSmall: AppStyles.labelSmall,
            bodyLarge: AppStyles.bodyLarge,
            bodyMedium: AppStyles.bodyMedium,
            bodySmall: AppStyles.bodySmall,
            labelLarge: AppStyles.labelLarge,
            labelMedium: AppStyles.labelMedium,
            labelSmall: AppStyles.labelSmall,
          ),
        ),
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/statistics': (context) => const StatisticsScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/search': (context) => const SearchScreen(),
        },
      ),
    );
  }
}
