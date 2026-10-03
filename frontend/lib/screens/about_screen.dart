import 'package:flutter/material.dart';
import 'package:sugar_ai/screens/disclaimer_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'About',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Icon(Icons.eco, color: Colors.green[700]), // Dummy logo
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildMenuButton(context, Icons.copyright, "Copyright"),
                  _buildMenuButton(
                    context,
                    Icons.info_outline,
                    "Disclaimer",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DisclaimerScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuButton(context, Icons.person_outline, "Credits"),
                  _buildMenuButton(context, Icons.link, "References"),
                  _buildMenuButton(context, Icons.security, "Privacy Policy"),
                  _buildMenuButton(
                    context,
                    Icons.grid_view_rounded,
                    "Abbreviations",
                  ),
                  _buildMenuButton(context, Icons.mail_outline, "Contact"),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                "App Version: 1.1 (2)",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    IconData icon,
    String title, {
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.black54),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        onTap:
            onTap ??
            () {
              // Dummy data / empty action
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$title details coming soon.'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
      ),
    );
  }
}
