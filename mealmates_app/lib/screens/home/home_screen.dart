import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../config/routes.dart';
import '../../widgets/mealmates_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const MealMatesLogoCompact(size: 32),
            const SizedBox(width: 12),
            Text(l10n.appTitle),
          ],
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // MealMates Logo
            const MealMatesLogo(size: 120, showText: true),
            const SizedBox(height: 40),
            if (auth.user != null && auth.selectedRole != null) ...[
              // Show appropriate dashboard based on user role
              ElevatedButton(
                onPressed: () {
                  final route = auth.selectedRole == 'donor'
                      ? AppRoutes.donorDashboard
                      : AppRoutes.recipientDashboard;
                  Navigator.pushNamed(context, route);
                },
                child: Text(
                  'Go to ${auth.selectedRole == 'donor' ? 'Donor' : 'Recipient'} Dashboard',
                ),
              ),
            ] else ...[
              // Show role selection if no role is set
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.roleSelection),
                child: const Text('Select Role'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
