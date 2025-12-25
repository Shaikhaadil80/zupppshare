import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Us'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              backgroundImage: AssetImage(
                            "assets/zuppplogo.png",
                          ),
              radius: 60,
              backgroundColor: Colors.blue.shade100,
              // child: const Icon(Icons.storage, size: 60, color: Colors.blue),
            ),
            const SizedBox(height: 20),
            const Text(
              'Zuppp Share',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Version 1.0.0',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            const Text(
              'Effortless File Transfers on Your Local Network',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 20),
            const Text(
              'Our Mission',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            const Text(
              'We believe in making file transfers simple, secure, and accessible to everyone. '
              'Our app eliminates the need for internet connections, cloud services, or cables by '
              'leveraging your local network for fast, private file sharing.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            const Text(
              'Key Features',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildFeatureItem(Icons.speed, 'Lightning Fast Transfers'),
            _buildFeatureItem(Icons.security, 'Complete Privacy - No Internet Required'),
            _buildFeatureItem(Icons.folder, 'Easy File Management'),
            _buildFeatureItem(Icons.devices, 'Cross-Platform Compatibility'),
            const SizedBox(height: 30),
            const Text(
              'Meet the Developer',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 50,
              // backgroundImage: AssetImage('assets/developer.png'), // Add your image
              child: Icon(Icons.person, size: 50), // Fallback if no image
            ),
            const SizedBox(height: 15),
            const Text(
              'Aadil Shaikh',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Flutter Developer & Software Engineer''\nshaikhaadil80@gmail.com',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 15),
            const Text(
              'Passionate about creating practical tools that solve everyday problems '
              'with clean, efficient code and intuitive interfaces.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            // const SizedBox(height: 30),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.center,
            //   children: [
            //     _buildContactButton(Icons.email, 'Email', () {
            //       _launchUrl('mailto:contact@localfilereceiver.example.com');
            //     }),
            //     _buildContactButton(Icons.code, 'GitHub', () {
            //       _launchUrl('https://github.com/yourusername');
            //     }),
            //     _buildContactButton(Icons.language, 'Website', () {
            //       _launchUrl('https://yourwebsite.example.com');
            //     }),
            //   ],
            // ),
            const SizedBox(height: 40),
            Text(
              '© ${DateTime.now().year} Zuppp Share. All rights reserved.',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 15),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  Widget _buildContactButton(IconData icon, String label, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(label),
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white, backgroundColor: Colors.blue,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }
}