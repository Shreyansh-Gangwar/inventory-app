import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:inventory_app/services/firestore_firebase.dart';
import 'package:inventory_app/utilities/routes.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  static String get listViewPage => _ProfilePageState.listViewPage;
  static String get inventoryPage => _ProfilePageState.inventoryPage;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? inventoryStockData;
  List<String> inventorySubtitles = [];
  final List<String> inventoryTitles = [
    'Cement',
    'Bricks',
    'Sand',
    'Steel',
    'Wire',
    'Stone',
  ];
  static String listViewPage = 'listViewPage';
  static String inventoryPage = 'inventoryPage';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    inventoryStockData =
        Provider.of<FirestoreFirebase>(
          context,
        ).inventoryData!['overallStock']['inventory'];
    inventorySubtitles = [
      '${inventoryStockData?['cement'] ?? 0} in stock',
      '${inventoryStockData?['bricks'] ?? 0} in stock',
      '${inventoryStockData?['sand'] ?? 0} in stock',
      '${inventoryStockData?['steel'] ?? 0} in stock',
      '${inventoryStockData?['wire'] ?? 0} in stock',
      '${inventoryStockData?['stone'] ?? 0} in stock',
    ];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Overview'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              title: 'Current Inventory',
              icon: Icons.edit,
              onPressed: () {},
            ),
            const SizedBox(height: 12),
            buildListview(
              context,
              titles: inventoryTitles,
              subtitles: inventorySubtitles,
              height: 360,
            ),
            const SizedBox(height: 32),
            _SectionHeader(title: 'All Purchases'),
            const SizedBox(height: 12),
            _InfoCard(
              label: 'All purchases will be listed here',
              onTap: () {
                setState(() {
                  listViewPage = 'purchases';
                });
                Navigator.of(context).pushNamed(AppRoutes.datalist);
              },
            ),
            const SizedBox(height: 32),
            _SectionHeader(title: 'All Sales'),
            const SizedBox(height: 12),
            _InfoCard(
              label: 'All Sales will be listed here',
              onTap: () {
                setState(() {
                  listViewPage = 'sales';
                });
                Navigator.of(context).pushNamed(AppRoutes.datalist);
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget buildListview(
    BuildContext context, {
    required List<String> titles,
    required List<String> subtitles,
    double? height,
  }) {
    return Container(
      height: height ?? 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.primaryContainer,
          width: 2,
        ),
      ),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: titles.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(
              titles[index],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(subtitles[index]),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
            onTap: () {
              setState(() {
                inventoryPage = titles[index].toLowerCase();
              });
              Navigator.of(context).pushNamed(AppRoutes.inventory);
            },
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final VoidCallback? onPressed;

  const _SectionHeader({required this.title, this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        if (icon != null && onPressed != null)
          IconButton(icon: Icon(icon, size: 24), onPressed: onPressed),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _InfoCard({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 75,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.primaryContainer,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18),
          ],
        ),
      ),
    );
  }
}
