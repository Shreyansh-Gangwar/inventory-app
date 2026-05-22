import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:inventory_app/services/firestore_firebase.dart';
import 'package:inventory_app/utilities/routes.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  static String get addDataType => _HomePageState.addDataType;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? dailyData;
  List? purchaseData;
  List? salesData;

  static String addDataType = 'addDataType';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    dailyData = Provider.of<FirestoreFirebase>(context).dailyData;
    purchaseData =
        Provider.of<FirestoreFirebase>(context).purchaseDocs!.reversed.toList();
    salesData =
        Provider.of<FirestoreFirebase>(context).salesDocs!.reversed.toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 85),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'Stats',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 32),
                IconButton(
                  icon: const Icon(Icons.settings),
                  iconSize: 32,
                  onPressed: () {
                    // Handle settings button press
                  },
                ),
              ],
            ),
            SizedBox(height: 32),
            buildStatRow(context),

            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'Recent Sales',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                SizedBox(),
                IconButton(
                  icon: const Icon(Icons.add),
                  iconSize: 32,
                  onPressed: () {
                    addDataType = 'sale';
                    Navigator.of(context).pushNamed(AppRoutes.addData);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            buildListview(context, title: 'Sale'),

            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'Recent Purchases',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  iconSize: 32,
                  onPressed: () {
                    addDataType = 'puchase';
                    Navigator.of(context).pushNamed(AppRoutes.addData);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            buildListview(context, title: 'Purchase'),
          ],
        ),
      ),
      bottomNavigationBar: buildBottomNavBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Added custom dialog popup with two options
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                // <-- added custom popup
                backgroundColor: Theme.of(context).colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                title: const Text("Add New"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.add_shopping_cart),
                      title: const Text("Add a Sale"),
                      onTap: () {
                        Navigator.pop(context);
                        addDataType = 'sale';
                        Navigator.of(context).pushNamed(AppRoutes.addData);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.money_off),
                      title: const Text("Add a Purchase"),
                      onTap: () {
                        Navigator.pop(context);
                        addDataType = 'puchase';
                        Navigator.of(context).pushNamed(AppRoutes.addData);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        }, // <-- added onPressed handler
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget buildStatCard(
    BuildContext context,
    String title,
    String value, {
    bool isMain = false,
    bool isMoney = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        width: 160,
        height: 100,
        decoration: BoxDecoration(
          color:
              isMain
                  ? Theme.of(context).colorScheme.brightness == Brightness.dark
                      ? Colors.green[700]!
                      : Colors.green[400]!
                  : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isMain
                    ? Theme.of(context).colorScheme.brightness ==
                            Brightness.dark
                        ? Colors.green[700]!
                        : Colors.green[400]!
                    : Colors.green[400]!,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color:
                      isMain
                          ? Theme.of(context).colorScheme.brightness ==
                                  Brightness.dark
                              ? Theme.of(context).colorScheme.onSurface
                              : Theme.of(context).colorScheme.surface
                          : Colors.green[400]!,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Text(
                isMoney ? "₹$value" : value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color:
                      isMain
                          ? Theme.of(context).colorScheme.brightness ==
                                  Brightness.dark
                              ? Theme.of(context).colorScheme.onSurface
                              : Theme.of(context).colorScheme.surface
                          : Colors.green[400]!,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStatRow(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            buildStatCard(
              context,
              'Total Revenue',
              dailyData?['revenue'].toString() ?? '0',
              isMain: true,
              isMoney: true,
            ),
            buildStatCard(
              context,
              'Total Profit',
              dailyData?['profit'].toString() ?? '0',
              isMoney: true,
            ),
            buildStatCard(
              context,
              'Total Expenses',
              dailyData?['expenses'].toString() ?? '0',
              isMoney: true,
            ),
            buildStatCard(
              context,
              'Sales',
              dailyData?['sale'].toString() ?? '0',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBottomNavBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.home),
            iconSize: 32,
            onPressed: () {
              // Handle home button press
            },
          ),
          SizedBox(width: 25),
          IconButton(
            icon: const Icon(Icons.person),
            iconSize: 32,
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.profile);
            },
          ),
        ],
      ),
    );
  }

  Widget buildListview(BuildContext context, {required String title}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 0),
      child: Container(
        height: 300,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.primaryContainer,
            width: 2,
          ),
        ),
        child:
            (title == 'Purchase'
                    ? (purchaseData?.isEmpty ?? true)
                    : (salesData?.isEmpty ?? true))
                ? Center(child: Text('No $title data available'))
                : ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  itemCount:
                      title == 'Purchase'
                          ? purchaseData?.length ?? 0
                          : salesData?.length ?? 0,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        title == 'Purchase'
                            ? purchaseData![index]['variant'] ?? 'Unknown'
                            : salesData![index]['variant'] ?? 'Unknown',
                      ),
                      subtitle: Text(
                        title == 'Purchase'
                            ? 'Quantity: ${purchaseData![index]['quantity'] ?? 0}'
                            : 'Quantity: ${salesData![index]['quantity'] ?? 0}',
                      ),
                      trailing: Icon(Icons.arrow_forward),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.docDisplay,
                          arguments: {
                            'data':
                                title == 'Purchase'
                                    ? purchaseData![index]
                                    : salesData![index],
                            'type': title == 'Purchase' ? true : false,
                          },
                        );
                      },
                    );
                  },
                ),
      ),
    );
  }
}
