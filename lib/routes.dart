import 'package:flutter/material.dart';
import 'package:golf_location/screens/auth/register_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/suggestions_screen.dart';
import 'screens/services_screen.dart';
import 'screens/map_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/auth/welcomeScreen.dart';
import 'screens/reserve/my_reserve_screen.dart';
import 'screens/reserve/flow/reserva_flow_screen.dart';
import 'screens/reserve/flow/reserva_flow_steps.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/login': (context) => LoginScreen(),
  '/welcome': (context) => const WelcomeScreen(),
  '/home': (context) => HomeScreen(),
  '/suggestions': (context) => SuggestionsScreen(),
  '/services': (context) => ServicesScreen(),
  '/map': (context) => MapScreen(),
  '/profile': (context) => ProfileScreen(),
  '/reserve': (context) => MyReserveScreen(),
  '/register': (context) => RegisterScreen(),
  '/reserva/nueva': (context) => ReservaFlowScreen(stepBuilders: reservaStepBuilders),
};