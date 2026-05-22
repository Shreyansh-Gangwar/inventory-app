import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:inventory_app/pages/profile_page.dart';
import 'package:inventory_app/services/firestore_firebase.dart';
import 'package:inventory_app/utilities/routes.dart';
import 'package:provider/provider.dart';

class DataListPage extends StatefulWidget {
  const DataListPage({super.key});

  @override
  State<DataListPage> createState() => _DataListPageState();
}

class _DataListPageState extends State<DataListPage> {
  String listViewPage = ProfilePage.listViewPage;
  List<dynamic> purchaseData = [];
  List<dynamic> salesData = [];
  bool isPurchase = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    log('DataListPage didChangeDependencies called');
    if (listViewPage == 'purchases') {
      isPurchase = true;
    } else if (listViewPage == 'sales') {
      isPurchase = false;
    } else {
      log('Invalid listViewPage: $listViewPage');
      return;
    }
    purchaseData =
        Provider.of<FirestoreFirebase>(context).purchaseDocs!.reversed.toList();
    salesData =
        Provider.of<FirestoreFirebase>(context).salesDocs!.reversed.toList();
  }

  @override
  Widget build(BuildContext context) {
    return listViewPage == 'sales'
        ? _listView(title: 'Sales Data')
        : listViewPage == 'purchases'
        ? _listView(title: 'Purchases Data')
        : _emptyDataPage();
  }

  Widget _listView({required String title}) {
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: _buildListView(),
      ),
    );
  }

  Widget _emptyDataPage() {
    return Scaffold(
      appBar: AppBar(title: const Text('No Data'), centerTitle: true),
      body: _buildEmptyState(),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      itemCount:
          isPurchase
              ? purchaseData.length
              : salesData.length, // Replace with your data length
      itemBuilder: (context, index) {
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPurchase
                            ? purchaseData[index]['variant']
                            : salesData[index]['variant'], // Replace with your data title
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Price: ₹${isPurchase ? purchaseData[index]['purchasePrice'] : salesData[index]['salePrice']} Quantity: ${isPurchase ? purchaseData[index]['quantity'] : salesData[index]['quantity']}',
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                  InkWell(
                    child: const Icon(Icons.arrow_forward_ios, size: 20),
                    onTap: () {
                      log('Tapped on item at index: $index');
                      Navigator.pushNamed(
                        context,
                        AppRoutes.docDisplay,
                        arguments: {
                          'data':
                              isPurchase
                                  ? purchaseData[index]
                                  : salesData[index],
                          'type': isPurchase,
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
          child: Text(
            'No data available.\nPlease reopen the page.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
