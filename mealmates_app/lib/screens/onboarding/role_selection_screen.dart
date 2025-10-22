import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    Widget roleTile(String role, IconData icon) {
      final selected = auth.selectedRole == role;
      return ListTile(
        leading: Icon(icon, color: selected ? const Color(0xFF4CAF50) : Colors.grey),
        title: Text(role[0].toUpperCase() + role.substring(1)),
        trailing: selected ? const Icon(Icons.check_circle, color: Color(0xFF4CAF50)) : null,
        onTap: () async {
          await auth.setRole(role);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Role')),
      body: Column(
        children: [
          const SizedBox(height: 16),
          roleTile('donor', Icons.volunteer_activism),
          roleTile('recipient', Icons.fastfood),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    child: const Text('Sign In'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/signup'),
                    child: const Text('Sign Up'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

