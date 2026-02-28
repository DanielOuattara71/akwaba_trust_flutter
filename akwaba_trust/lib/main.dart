import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'screens/auth_screens.dart';
import 'screens/onboarding_discover_screen.dart';
import 'screens/oral_heritage_player_screen.dart';
import 'screens/artifact_details_screen.dart';
import 'screens/user_type_selection_screen.dart';
import 'screens/artisan_auth_screen.dart';
import 'screens/artisan_home_screen.dart';
import 'screens/gestion_ouvrages_screen.dart';
import 'screens/verification_screen.dart';
import 'screens/scanner_screen.dart';
import 'screens/interactive_map_screen.dart';
import 'models/oral_story_model.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser les services
  ApiService().init();
  AuthService().init();
  
  runApp(const AkwabaTrustApp());
}

class AkwabaTrustApp extends StatelessWidget {
  const AkwabaTrustApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Akwaba Trust',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      navigatorKey: rootNavigatorKey,
      initialRoute: '/',
      routes: {
        '/': (context) => const UserTypeSelectionScreen(),
        '/onboarding': (context) => OnboardingDiscoverScreen(
              onBeginJourney: () {
                Navigator.pushReplacementNamed(context, '/main');
              },
            ),
        '/main': (context) => const MainShell(),
        '/auth_tourist': (context) => AuthNavigator(
              onAuthSuccess: () {
                rootNavigatorKey.currentState
                    ?.pushReplacementNamed('/onboarding');
              },
            ),
        '/auth_artisan': (context) => ArtisanAuthScreen(
              onAuthSuccess: () {
                rootNavigatorKey.currentState
                    ?.pushReplacementNamed('/artisan_home');
              },
              onBackToTypeSelection: () {
                rootNavigatorKey.currentState?.pop();
              },
            ),
        '/artisan_home': (context) => const ArtisanHomeScreen(),
        '/gestion_ouvrages': (context) => const GestionOuvragesScreen(),
        '/ajouter_oeuvre': (context) => const AjouterOeuvreScreen(),
        '/scanner': (context) => const ScannerScreen(),
        '/interactive_map': (context) => const InteractiveMapScreen(),
        '/verification': (context) => const VerificationScreen(),
        '/oral_story': (context) => OralHeritagePlayerScreen(
              story: _createMockStory(),
            ),
        '/artifact_detail': (context) => const ArtifactDetailsScreen(),
      },
    );
  }

  // Méthode pour créer une story mock
  OralStoryModel _createMockStory() {
    return const OralStoryModel(
      id: '1',
      title: 'La Prophétie des Tisserands',
      storytellerName: 'Mamadou Konaté',
      storytellerSubtitle: 'Griot traditionnel',
      storytellerImageUrl: 'assets/images/storyteller.jpg',
      locationImageUrl: 'assets/images/location.jpg',
      totalDuration: Duration(minutes: 15),
      currentPosition: Duration.zero,
      tokenCost: 5.0,
      availableLanguages: ['Français', 'Anglais', 'Bambara'],
      selectedLanguage: 'Français',
    );
  }
}

// Clé globale pour la navigation
final rootNavigatorKey = GlobalKey<NavigatorState>();
