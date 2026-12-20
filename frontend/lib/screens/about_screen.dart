import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sugar_ai/screens/disclaimer_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static final _guide = Uri.parse(
    'https://github.com/RiteshGite/CaneIQ/blob/main/farmer.md',
  );

  Future<void> _openGuide(BuildContext context) async {
    try {
      if (await launchUrl(_guide, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Offer a copyable link on devices without a browser.
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder:
          (dialog) => AlertDialog(
            title: const Text('Open this link in a browser'),
            content: SelectableText(_guide.toString()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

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
                  _buildMenuButton(
                    context,
                    Icons.menu_book_outlined,
                    "Farmer guide (English)",
                    onTap: () => _openGuide(context),
                  ),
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
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (_, snapshot) {
                final info = snapshot.data;
                if (info == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    'CaneIQ ${info.version} (${info.buildNumber})',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                );
              },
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
