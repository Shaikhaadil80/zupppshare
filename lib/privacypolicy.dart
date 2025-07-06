import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy Policy for Zuppp Share',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
             Text(
              'Last Updated: ${DateTime.now().toString().split(' ')[0]}',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 30),
            const Text(
              '1. Introduction',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Zuppp Share ("we", "our", or "us") is committed to protecting your privacy. '
              'This Privacy Policy explains how we handle information in connection with your use of our application.',
            ),
            const SizedBox(height: 30),
            const Text(
              '2. Information We Do Not Collect',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Our application does not collect, store, or transmit any personal information or user data. '
              'Specifically:\n\n'
              '- We do not collect any personal identifiers\n'
              '- We do not access your contacts, messages, or photos\n'
              '- We do not track your location\n'
              '- We do not use analytics or crash reporting services\n'
              '- We do not share any data with third parties',
            ),
            const SizedBox(height: 30),
            const Text(
              '3. Local File Handling',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'The application operates entirely on your device:\n\n'
              '- All file transfers occur directly between devices on your local network\n'
              '- Received files are stored only on your device\'s internal storage\n'
              '- We do not have access to any files you send or receive\n'
              '- File management operations (view/delete/download) occur locally on your device',
            ),
            const SizedBox(height: 30),
            const Text(
              '4. Permissions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'The application requests the following permissions:\n\n'
              '- Storage Access: To save received files to your device\n'
              '- Network Access: To establish the local file transfer server\n\n'
              'These permissions are used exclusively for the app\'s core functionality and are not used to access any personal data.',
            ),
            const SizedBox(height: 30),
            const Text(
              '5. Security',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'We implement the following security measures:\n\n'
              '- All file transfers occur over your local network\n'
              '- No data is transmitted over the internet\n'
              '- The application does not require an internet connection\n'
              '- Server runs only while the app is active',
            ),
            const SizedBox(height: 30),
            const Text(
              '6. Children\'s Privacy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Our application does not address anyone under the age of 13. '
              'We do not knowingly collect personal information from children.',
            ),
            const SizedBox(height: 30),
            const Text(
              '7. Changes to This Policy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'We may update our Privacy Policy from time to time. '
              'You are advised to review this page periodically for any changes. '
              'We will notify you of any changes by posting the new Privacy Policy in the app.',
            ),
            const SizedBox(height: 30),
            const Text(
              '8. Contact Us',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'If you have any questions about this Privacy Policy, please contact us at:\n\n'
              'shaikhaadil80@gmail.com',
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                '© ${DateTime.now().year} Zuppp Share. All rights reserved.',
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}