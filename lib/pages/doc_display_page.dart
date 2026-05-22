import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DocDisplayPage extends StatefulWidget {
  const DocDisplayPage({super.key});

  @override
  State<DocDisplayPage> createState() => _DocDisplayPageState();
}

class _DocDisplayPageState extends State<DocDisplayPage> {
  late Map<String, dynamic> data;
  late bool isPurchase;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      data = args['data'];
      isPurchase = args['type'];
      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat(
      'dd MMM yyyy',
    ).format(data['timestamp'].toDate());

    return Scaffold(
      appBar: AppBar(
        elevation: 4,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.white,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onSurface,
        ),
        title: Text(
          isPurchase ? 'Purchase Details' : 'Sales Details',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoCard(
              title: 'Date',
              value: formattedDate,
              icon: Icons.calendar_today,
            ),
            _buildInfoCard(
              title: 'Material',
              value: data['material'],
              icon: Icons.inventory_2,
            ),
            _buildInfoCard(
              title: 'Variant',
              value: data['variant'],
              icon: Icons.category,
            ),
            if (!isPurchase)
              _buildInfoCard(
                title: 'Variant Price',
                value: '₹${data['variantPrice']}',
                icon: Icons.attach_money,
              ),
            _buildInfoCard(
              title: isPurchase ? 'Purchase Price' : 'Sales Price',
              value:
                  '₹${isPurchase ? data['purchasePrice'] : data['salePrice']}',
              icon: Icons.currency_rupee,
            ),
            _buildInfoCard(
              title: 'Quantity',
              value: data['quantity'].toString(),
              icon: Icons.numbers,
            ),
            _buildInfoCard(
              title: isPurchase ? 'Supplier' : 'Customer',
              value: isPurchase ? data['supplierName'] : data['customerName'],
              icon: isPurchase ? Icons.local_shipping : Icons.person,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: ListTile(
        leading: Icon(icon, color: Colors.green.shade700),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
