import 'package:flutter/material.dart';

import 'app.dart';
import 'services/ad_service.dart';
import 'services/purchase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize placeholder services up front so they're ready before first use.
  final purchaseService = PurchaseService();
  final adService = AdService();
  await purchaseService.init();
  await adService.init();

  runApp(
    GhostCamApp(
      purchaseService: purchaseService,
      adService: adService,
    ),
  );
}
