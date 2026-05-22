import 'package:flutter/material.dart';
import 'package:inventory_app/pages/profile_page.dart';
import 'package:inventory_app/services/firestore_firebase.dart';
import 'package:provider/provider.dart';

class InventoryDataPage extends StatefulWidget {
  const InventoryDataPage({super.key});

  @override
  State<InventoryDataPage> createState() => _InventoryDataPageState();
}

class _InventoryDataPageState extends State<InventoryDataPage> {
  String inventoryPage = ProfilePage.inventoryPage;
  Map<String, dynamic>? inventoryStockData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    inventoryStockData =
        Provider.of<FirestoreFirebase>(context).inventoryData?[inventoryPage];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Data'), centerTitle: true),
      body:
          inventoryStockData == null || inventoryStockData!.isEmpty
              ? _buildEmptyState()
              : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleBar(context),
                    const SizedBox(height: 16),
                    ...inventoryStockData!.entries.map((entry) {
                      final brand = entry.key;
                      final data = entry.value;
                      final int quantity = data['quantity'] ?? 0;
                      final String price =
                          (data['price'] as List).isNotEmpty
                              ? data['price'].reversed.toList()[0].toString()
                              : '₹0';

                      return SizedBox(
                        width:
                            MediaQuery.of(context).size.width *
                            0.9, // or a fixed width like 300
                        child: Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  brand,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Quantity: $quantity',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                Text(
                                  'Price: $price',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
    );
  }

  Widget _buildTitleBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${inventoryPage[0].toUpperCase()}${inventoryPage.substring(1)} Inventory',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () {
            // Handle edit action
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Text(
          'No inventory data available',
          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
        ),
      ),
    );
  }
}
