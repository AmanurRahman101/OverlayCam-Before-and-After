import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'providers/project_provider.dart';
import 'services/ad_service.dart';
import 'services/purchase_service.dart';

/// Root widget. Wires up the provider tree, theme, and home route.
class GhostCamApp extends StatelessWidget {
  const GhostCamApp({
    super.key,
    required this.purchaseService,
    required this.adService,
  });

  final PurchaseService purchaseService;
  final AdService adService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Monetization (mock) services shared across the app.
        ChangeNotifierProvider<PurchaseService>.value(value: purchaseService),
        Provider<AdService>.value(value: adService),
        // App data. Loads projects immediately on creation.
        ChangeNotifierProvider<ProjectProvider>(
          create: (_) => ProjectProvider()..loadProjects(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const HomeScreen(),
      ),
    );
  }
}
