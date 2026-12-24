import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/asset_photo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String developerName = 'Ubaid Ahmad';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(
            height: 120,
            child: AssetPhoto(
              path: 'assets/images/logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Harf Kadah • حرف کدہ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 20),
          _section(
            'App Purpose',
            'To help readers discover and buy classic and popular Urdu '
                'novels from one place.',
          ),
          _section(
            'Description',
            'Harf Kadah is an online Urdu novel book store serving readers '
                'in Islamabad and Peshawar. Browse the collection and tap a '
                'book to add it to your cart.',
          ),
          _section('Developer', developerName),
          _section(
            'Our Branches',
            'Islamabad: Shop 12, F-7 Markaz\n'
                'Peshawar: Shop 5, Saddar Road, Peshawar Cantt\n'
                'Email: info@harfkadah.example.com',
          ),
        ],
      ),
    );
  }

  Widget _section(String heading, String body) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              heading,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(fontSize: 15, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
