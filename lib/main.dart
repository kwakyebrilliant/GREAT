import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'providers/app_state.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'utils/app_theme.dart';

import 'dart:html' as html;
import 'screens/home_screen.dart';
import 'screens/research_screen.dart';
import 'screens/our_people_screen.dart';
import 'screens/partners_screen.dart';
import 'screens/contact_screen.dart';
import 'screens/events_screen.dart';
import 'screens/announcements_screen.dart';
import 'screens/about_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/search_results_screen.dart';
import 'utils/app_routes.dart';

// RouteObserver to track navigation and save routes
final RouteObserver<PageRoute<dynamic>> routeObserver =
    RouteObserver<PageRoute<dynamic>>();

class RouteTrackingObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _saveRoute(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) {
      _saveRoute(newRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      _saveRoute(previousRoute);
    }
  }

  void _saveRoute(Route<dynamic> route) {
    final settings = route.settings;
    if (settings.name != null && settings.name!.isNotEmpty) {
      // Don't save login route or empty routes
      if (settings.name != '/login' && settings.name != '/') {
        _saveRouteToPreferences(settings.name!);
      }
    }
  }

  Future<void> _saveRouteToPreferences(String route) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastRoute', route);
    } catch (e) {
      // Silently handle errors
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Handle hash-based routing for web
  if (kIsWeb) {
    // Listen for hash changes
    html.window.addEventListener('hashchange', (event) {
      final hash = html.window.location.hash;
      if (hash == '#/dashboard') {
        // Navigate to dashboard
        html.window.history.pushState(null, '', '/dashboard');
      }
    });

    // Check initial hash
    final hash = html.window.location.hash;
    if (hash == '#/dashboard') {
      html.window.history.pushState(null, '', '/dashboard');
    }
  }

  runApp(const GreatResearchHubApp());
}

class GreatResearchHubApp extends StatefulWidget {
  const GreatResearchHubApp({super.key});

  @override
  State<GreatResearchHubApp> createState() => _GreatResearchHubAppState();
}

class _GreatResearchHubAppState extends State<GreatResearchHubApp> {
  String _initialRoute = '/home';
  bool _isRouteDetermined = false;

  @override
  void initState() {
    super.initState();
    _determineInitialRoute();
  }

  Future<void> _determineInitialRoute() async {
    // Wait a bit for Firebase Auth to restore session on web
    if (kIsWeb) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    // Check if we're on web and the URL is /dashboard
    if (kIsWeb) {
      final path = html.window.location.pathname;
      if (path == '/dashboard' || html.window.location.hash == '#/dashboard') {
        setState(() {
          _initialRoute = '/dashboard';
          _isRouteDetermined = true;
        });
        return;
      }
    }

    // Get the last saved route from SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastRoute = prefs.getString('lastRoute');

      // If we have a saved route, use it
      if (lastRoute != null && lastRoute.isNotEmpty) {
        // Check if it's a protected route (dashboard) that requires authentication
        if (lastRoute == '/dashboard') {
          // Check Firebase Auth
          final auth = FirebaseAuth.instance;
          final currentUser = auth.currentUser;

          // Also check SharedPreferences for auth status
          final isAuthenticated = prefs.getBool('isAuthenticated') ?? false;

          if (currentUser != null || isAuthenticated) {
            setState(() {
              _initialRoute = '/dashboard';
              _isRouteDetermined = true;
            });
            return;
          } else {
            // Not authenticated, go to home instead
            setState(() {
              _initialRoute = '/home';
              _isRouteDetermined = true;
            });
            return;
          }
        } else {
          // For non-protected routes, restore them directly
          // Valid routes: /home, /research, /events, /announcements, /about
          final validRoutes = AppRoutes.publicRoutes;
          if (validRoutes.contains(lastRoute)) {
            setState(() {
              _initialRoute = lastRoute;
              _isRouteDetermined = true;
            });
            return;
          }
        }
      }
    } catch (e) {
      // If there's an error, default to home
    }

    // Default to home if no other route determined
    setState(() {
      _initialRoute = '/home';
      _isRouteDetermined = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isRouteDetermined) {
      // Show loading screen while determining route
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          // Initialize theme on first build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            themeProvider.initializeTheme();
          });

          return MaterialApp(
            title: 'GREAT Research Hub',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: _initialRoute,
            navigatorObservers: [RouteTrackingObserver(), routeObserver],
            // Define all routes explicitly to ensure they're always available as initial routes
            routes: {
              '/': (context) => const HomeScreen(),
              '/home': (context) => const HomeScreen(),
              AppRoutes.research: (context) => const ResearchScreen(),
              AppRoutes.researchKnowledge: (context) => const ResearchScreen(),
              AppRoutes.publications: (context) => const ResearchScreen(),
              AppRoutes.policyBriefs: (context) => const ResearchScreen(),
              AppRoutes.researchProjects: (context) => const ResearchScreen(),
              AppRoutes.reports: (context) => const ResearchScreen(),
              AppRoutes.ourPeople: (context) => const OurPeopleScreen(),
              AppRoutes.researchAreas: (context) => const ResearchScreen(),
              AppRoutes.partners: (context) => const PartnersScreen(),
              AppRoutes.contact: (context) => const ContactScreen(),
              AppRoutes.events: (context) => const EventsScreen(),
              AppRoutes.announcements: (context) =>
                  const AnnouncementsScreen(),
              AppRoutes.about: (context) => const AboutScreen(),
              '/login': (context) => const LoginScreen(),
              '/dashboard': (context) => Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      // Check both auth provider state and Firebase Auth directly
                      final firebaseUser = FirebaseAuth.instance.currentUser;
                      final isAuthenticated =
                          authProvider.isAuthenticated || firebaseUser != null;

                      if (isAuthenticated) {
                        // Save that user is on dashboard
                        WidgetsBinding.instance.addPostFrameCallback((_) async {
                          authProvider.saveLastRoute('/dashboard');
                          try {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setString('lastRoute', '/dashboard');
                          } catch (e) {
                            // Silently handle errors
                          }
                        });
                        return const AdminDashboardScreen();
                      } else {
                        // Not authenticated - redirect to home screen
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (Navigator.canPop(context)) {
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              '/home',
                              (route) => false,
                            );
                          } else {
                            Navigator.of(context).pushReplacementNamed('/home');
                          }
                        });
                        return const HomeScreen();
                      }
                    },
                  ),
            },
            onGenerateRoute: (settings) {
              // Ensure settings.name is never null
              final routeName = settings.name ?? '/';

              // Handle root route - redirect to /home
              if (routeName == '/') {
                return MaterialPageRoute<void>(
                  builder: (context) => const HomeScreen(),
                  settings: const RouteSettings(name: '/home'),
                );
              }

              // Handle /home route explicitly
              if (routeName == '/home') {
                return MaterialPageRoute<void>(
                  builder: (context) => const HomeScreen(),
                  settings: const RouteSettings(name: '/home'),
                );
              }

              // Handle hash-based routing for dashboard
              if (routeName.contains('#/dashboard') ||
                  routeName == '/dashboard') {
                return MaterialPageRoute<void>(
                  builder: (context) => Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      // Check both auth provider state and Firebase Auth directly
                      final firebaseUser = FirebaseAuth.instance.currentUser;
                      final isAuthenticated =
                          authProvider.isAuthenticated || firebaseUser != null;

                      if (isAuthenticated) {
                        // Save that user is on dashboard
                        WidgetsBinding.instance.addPostFrameCallback((_) async {
                          authProvider.saveLastRoute('/dashboard');
                          // Also save to SharedPreferences directly for consistency
                          try {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setString('lastRoute', '/dashboard');
                          } catch (e) {
                            // Silently handle errors
                          }
                        });
                        return const AdminDashboardScreen();
                      } else {
                        // Not authenticated - redirect to home screen
                        // Wait a bit for auth restoration, especially on web
                        return FutureBuilder<bool>(
                          future: Future<bool>.delayed(
                            const Duration(milliseconds: 1500),
                            () {
                              final user = FirebaseAuth.instance.currentUser;
                              return user != null;
                            },
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Scaffold(
                                body: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            if (snapshot.hasData && snapshot.data == true) {
                              // User authenticated after waiting, show dashboard
                              WidgetsBinding.instance
                                  .addPostFrameCallback((_) async {
                                authProvider.saveLastRoute('/dashboard');
                                // Also save to SharedPreferences directly for consistency
                                try {
                                  final prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setString(
                                      'lastRoute', '/dashboard');
                                } catch (e) {
                                  // Silently handle errors
                                }
                              });
                              return const AdminDashboardScreen();
                            }

                            // Not authenticated, redirect to home immediately
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              // Update browser URL for web before navigation
                              if (kIsWeb) {
                                html.window.history.pushState(null, '', '/');
                              }
                              if (Navigator.canPop(context)) {
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  '/home',
                                  (route) => false,
                                );
                              } else {
                                Navigator.of(context)
                                    .pushReplacementNamed('/home');
                              }
                            });
                            // Show home screen while redirecting
                            return const HomeScreen();
                          },
                        );
                      }
                    },
                  ),
                  settings: const RouteSettings(name: '/dashboard'),
                );
              }

              // Handle regular routes
              MaterialPageRoute<void> route;
              switch (routeName) {
                case '/home':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const HomeScreen(),
                    settings: settings,
                  );
                  break;
                case '/research':
                case '/research-knowledge':
                case '/research-knowledge/publications':
                case '/research-knowledge/policy-briefs':
                case '/research-knowledge/research-projects':
                case '/research-knowledge/reports':
                case '/research-areas':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const ResearchScreen(),
                    settings: settings,
                  );
                  break;
                case '/our-people':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const OurPeopleScreen(),
                    settings: settings,
                  );
                  break;
                case '/partners':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const PartnersScreen(),
                    settings: settings,
                  );
                  break;
                case '/contact':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const ContactScreen(),
                    settings: settings,
                  );
                  break;
                case '/events':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const EventsScreen(),
                    settings: settings,
                  );
                  break;
                case '/announcements':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const AnnouncementsScreen(),
                    settings: settings,
                  );
                  break;
                case '/about':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const AboutScreen(),
                    settings: settings,
                  );
                  break;
                case '/login':
                  route = MaterialPageRoute<void>(
                    builder: (context) => const LoginScreen(),
                    settings: settings,
                  );
                  break;
                case '/search':
                  final query = settings.arguments as String? ?? '';
                  route = MaterialPageRoute<void>(
                    builder: (context) => SearchResultsScreen(query: query),
                    settings: settings,
                  );
                  break;
                default:
                  route = MaterialPageRoute<void>(
                    builder: (context) => const HomeScreen(),
                    settings: settings,
                  );
              }

              // Save route to SharedPreferences (except for login and search)
              if (routeName != '/login' &&
                  routeName != '/search' &&
                  routeName != '/') {
                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  try {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('lastRoute', routeName);
                  } catch (e) {
                    // Silently handle errors
                  }
                });
              }

              return route;
            },
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
