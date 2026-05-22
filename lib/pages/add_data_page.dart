import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:inventory_app/pages/home_page.dart';
import 'package:inventory_app/services/firestore_firebase.dart';
import 'package:provider/provider.dart';

class AddDataPage extends StatefulWidget {
  const AddDataPage({super.key});

  @override
  State<AddDataPage> createState() => _AddDataPageState();
}

class _AddDataPageState extends State<AddDataPage> {
  bool _showSuccessOverlay = false;
  bool includeInDailyData = true;
  String addDataType = HomePage.addDataType;
  Map<String, dynamic>? materialData;
  Map<String, dynamic>? inventoryData;
  String? selectedVariantPrice;

  bool isSale = false;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController quantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController extraCostsController = TextEditingController();

  final Map<String, List<dynamic>> variants = {
    'cement': [],
    'steel': [],
    'bricks': [],
    'sand': [],
    'stone': [],
    'wire': [],
  };

  final List<String> saleMaterial = [
    'cement',
    'steel',
    'bricks',
    'sand',
    'stone',
    'wire',
  ];
  final List<String> purchaseMaterial = [
    'cement',
    'steel',
    'bricks',
    'sand',
    'stone',
    'wire',
  ];

  final Map<String, String?> selectedVariants = {
    'cement': null,
    'steel': null,
    'bricks': null,
    'sand': null,
    'stone': null,
    'wire': null,
  };

  String selectedSaleType = '';
  String selectedPurchaseType = '';
  String? quantity;
  String? price;
  String? customerName;
  String? extraCosts;

  @override
  void didChangeDependencies() async {
    super.didChangeDependencies();
    materialData = Provider.of<FirestoreFirebase>(context).materialData;
    inventoryData = Provider.of<FirestoreFirebase>(context).inventoryData;

    if (materialData != null) {
      final data = materialData!['data'];
      variants['cement'] = List<String>.from(data['cementTypes']);
      variants['steel'] = List<String>.from(data['steelTypes']);
      variants['bricks'] = List<String>.from(data['bricksTypes']);
      variants['sand'] = List<String>.from(data['sandTypes']);
      variants['stone'] = List<String>.from(data['stoneTypes']);
      // If you have wireTypes, uncomment below
      variants['wire'] = List<String>.from(data['wireTypes']);
    }
    isSale = addDataType == 'sale';
    log(materialData.toString());
  }

  Widget buildDropdownField({
    required String label,
    required List<String> items,
    required String? selectedValue,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: items.contains(selectedValue) ? selectedValue : null,
      items:
          items
              .map(
                (variant) => DropdownMenuItem<String>(
                  value: variant,
                  child: Text(variant),
                ),
              )
              .toList(),
      onChanged: onChanged,
      hint: Text(label),
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget buildAlignedFormField({required String label, required Widget field}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: field),
        ],
      ),
    );
  }

  Widget buildMaterialDropdown(List<String> materialList) {
    return buildAlignedFormField(
      label: 'Select Material',
      field: DropdownButtonFormField<String>(
        value:
            isSale
                ? selectedSaleType.isNotEmpty
                    ? selectedSaleType
                    : null
                : selectedPurchaseType.isNotEmpty
                ? selectedPurchaseType
                : null,
        hint: const Text('Select Material'),
        items:
            materialList
                .map(
                  (variant) => DropdownMenuItem<String>(
                    value: variant,
                    child: Text(variant),
                  ),
                )
                .toList(),
        onChanged: (value) {
          setState(() {
            isSale
                ? selectedSaleType = value ?? ''
                : selectedPurchaseType = value ?? '';
            isSale
                ? selectedVariants[selectedSaleType] = null
                : selectedVariants[selectedPurchaseType] = null;
          });
        },
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
    );
  }

  Widget? buildVariantDropdown() {
    if (isSale
        ? selectedSaleType.isEmpty || variants[selectedSaleType]!.isEmpty
        : selectedPurchaseType.isEmpty ||
            variants[selectedPurchaseType]!.isEmpty) {
      return null;
    }
    return buildAlignedFormField(
      label:
          '${isSale ? selectedSaleType[0].toUpperCase() : selectedPurchaseType[0].toUpperCase()}${isSale ? selectedSaleType.substring(1) : selectedPurchaseType.substring(1)} Variant',
      field: buildDropdownField(
        label: 'Select Variant',
        items: List<String>.from(
          variants[isSale ? selectedSaleType : selectedPurchaseType]!,
        ),
        selectedValue:
            isSale
                ? selectedVariants[selectedSaleType]
                : selectedVariants[selectedPurchaseType],
        onChanged: (value) {
          setState(() {
            isSale
                ? selectedVariants[selectedSaleType] = value
                : selectedVariants[selectedPurchaseType] = value;
          });
          log(
            'Selected Variant: ${isSale ? selectedVariants[selectedSaleType] : selectedVariants[selectedPurchaseType]}',
          );
        },
      ),
    );
  }

  Widget? buildVariantPriceDropdown() {
    if (selectedSaleType.isEmpty ||
        selectedVariants[selectedSaleType] == null ||
        isSale == false) {
      return null;
    }
    final prices =
        (inventoryData?[selectedSaleType]?[selectedVariants[selectedSaleType]]?['price'] ??
                [])
            as List;
    return buildAlignedFormField(
      label: 'Variant Price:',
      field: buildDropdownField(
        label: 'Select Price',
        items: List<String>.from(prices.map((e) => e.toString())),
        selectedValue: selectedVariantPrice,
        onChanged: (value) {
          setState(() {
            selectedVariantPrice = value;
          });
        },
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required String fieldLabel,
    required TextInputType keyboardType,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return buildAlignedFormField(
      label: label,
      field: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: fieldLabel,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
        keyboardType: keyboardType,
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final materialList = isSale ? saleMaterial : purchaseMaterial;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSale ? 'Add Sale' : 'Add Purchase'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(25, 20, 25, 0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Add Data',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        buildMaterialDropdown(materialList),
                        if (buildVariantDropdown() != null)
                          buildVariantDropdown()!,
                        if (buildVariantPriceDropdown() != null)
                          buildVariantPriceDropdown()!,
                        const SizedBox(height: 10),
                        const Text(
                          'Enter Quantity and Price',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        buildTextField(
                          label: 'Quantity:',
                          fieldLabel: 'Quantity',
                          keyboardType: TextInputType.number,
                          controller: quantityController,
                          validator: (value) {
                            value == null || value.isEmpty ? 'Required' : null;
                            value != null && double.tryParse(value) == null
                                ? 'Invalid quantity'
                                : null;
                            return null;
                          },
                        ),
                        buildTextField(
                          label: 'Price:',
                          fieldLabel: 'Price',
                          keyboardType: TextInputType.number,
                          controller: priceController,
                          validator: (value) {
                            value == null || value.isEmpty ? 'Required' : null;
                            value != null && double.tryParse(value) == null
                                ? 'Invalid price'
                                : null;
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          addDataType == 'sale'
                              ? 'Enter Customer Name and Extra costs'
                              : 'Enter Supplier Name and Extra costs',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        buildTextField(
                          label:
                              addDataType == 'sale'
                                  ? 'Customer Name:'
                                  : 'Supplier Name:',
                          fieldLabel:
                              addDataType == 'sale'
                                  ? 'Customer Name'
                                  : 'Supplier Name',
                          keyboardType: TextInputType.text,
                          controller: customerNameController,
                          validator:
                              (value) =>
                                  value == null || value.isEmpty
                                      ? 'Required'
                                      : null,
                        ),
                        buildTextField(
                          label: 'Extra costs:',
                          fieldLabel: 'Extra costs',
                          keyboardType: TextInputType.number,
                          controller: extraCostsController,
                          validator: (value) {
                            value == null || value.isEmpty ? 'Required' : null;
                            value != null && double.tryParse(value) == null
                                ? 'Invalid extra costs'
                                : null;
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Checkbox(
                              value: true,
                              onChanged: (_) {
                                setState(() {
                                  includeInDailyData = !includeInDailyData;
                                });
                              },
                            ),
                            const Text(
                              'include in daily data',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 0, 25, 50),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;

                      if (isSale) {
                        if (selectedSaleType.isEmpty ||
                            selectedVariants[selectedSaleType] == null ||
                            selectedVariantPrice == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select all fields'),
                            ),
                          );
                        }
                      } else {
                        if (selectedPurchaseType.isEmpty ||
                            selectedVariants[selectedPurchaseType] == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select all fields'),
                            ),
                          );
                        }
                      }

                      quantity = quantityController.text;
                      price = priceController.text;
                      customerName = customerNameController.text;
                      extraCosts = extraCostsController.text;

                      if (isSale) {
                        sale();
                      } else {
                        purchase();
                      }

                      setState(() => _showSuccessOverlay = true);
                      await Future.delayed(const Duration(seconds: 2));
                      setState(() => _showSuccessOverlay = false);
                      Navigator.of(
                        // ignore: use_build_context_synchronously
                        context,
                      ).pop(); // Navigate back after success
                    },
                    child: Text(
                      'Submit',
                      style: TextStyle(
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20),
            ],
          ),

          // ✅ Overlay success feedback
          if (_showSuccessOverlay)
            Positioned.fill(
              child: Container(
                color: Colors.black54, // semi-transparent overlay without blur
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.check_circle, color: Colors.green, size: 80),
                    SizedBox(height: 10),
                    Text(
                      'Data added successfully!',
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ======================================== Function to handle sale and purchase data logging===================================
  sale() {
    final saleData = {
      'material': selectedSaleType,
      'variant': selectedVariants[selectedSaleType],
      'variantPrice': selectedVariantPrice,
      'salePrice': price,
      'quantity': quantity,
      'customerName': customerName,
      'extraCosts': extraCosts,
    };
    try {
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('DailyData')
          .doc(Timestamp.now().toDate().toString().split(' ')[0])
          .collection('sales')
          .doc(
            Timestamp.now().toDate().toString().split(' ')[1].substring(0, 8),
          )
          .set({...saleData, 'timestamp': Timestamp.now()})
          .then((value) {
            FirebaseFirestore.instance
                .collection('users')
                .doc(FirebaseAuth.instance.currentUser!.uid)
                .collection('materialData')
                .doc('inventory')
                .collection(saleData['material']!)
                .doc(saleData['variant']!)
                .update({
                  'quantity': FieldValue.increment(-double.parse(quantity!)),
                  'price': FieldValue.arrayRemove([double.parse(price!)]),
                })
                .then((value) {
                  FirebaseFirestore.instance
                      .collection('users')
                      .doc(FirebaseAuth.instance.currentUser!.uid)
                      .collection('materialData')
                      .doc('inventory')
                      .update({
                        'inventory.${saleData['material']!}':
                            FieldValue.increment(-double.parse(quantity!)),
                      });
                  log('Inventory updated for sale: $saleData');
                })
                .then((value) {
                  FirebaseFirestore.instance
                      .collection('users')
                      .doc(FirebaseAuth.instance.currentUser!.uid)
                      .collection('DailyData')
                      .doc(Timestamp.now().toDate().toString().split(' ')[0])
                      .update({
                        'profit': FieldValue.increment(
                          (double.parse(quantity!) *
                                  (double.parse(price!) -
                                      double.parse(
                                        saleData['variantPrice']!,
                                      ))) -
                              double.parse(extraCosts!),
                        ),
                        'revenue': FieldValue.increment(
                          double.parse(quantity!) * double.parse(price!),
                        ),
                        'sale': FieldValue.increment(1),
                      });
                })
                .catchError((error) {
                  log('Failed to update inventory: $error');
                });
            log('Sale data added: $saleData');
          })
          .catchError((error) {
            log('Failed to add sale data: $error');
          });
    } catch (e) {
      log('Error logging sale data: $e');
    }
  }

  purchase() {
    final purchaseData = {
      'material': selectedPurchaseType,
      'variant': selectedVariants[selectedPurchaseType],
      'purchasePrice': price,
      'quantity': quantity,
      'supplierName': customerName,
      'extraCosts': extraCosts,
    };
    try {
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('DailyData')
          .doc(Timestamp.now().toDate().toString().split(' ')[0])
          .collection('purchases')
          .doc(
            Timestamp.now().toDate().toString().split(' ')[1].substring(0, 8),
          )
          .set({...purchaseData, 'timestamp': Timestamp.now()})
          .then((value) {
            log('Purchase data added: $purchaseData');
          })
          .catchError((error) {
            log('Failed to add purchase data: $error');
          });

      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('materialData')
          .doc('inventory')
          .collection(purchaseData['material']!)
          .doc(purchaseData['variant']!)
          .update({
            'quantity': FieldValue.increment(double.parse(quantity!)),
            'price': FieldValue.arrayUnion([double.parse(price!)]),
          })
          .then((value) {
            includeInDailyData
                ? FirebaseFirestore.instance
                    .collection('users')
                    .doc(FirebaseAuth.instance.currentUser!.uid)
                    .collection('materialData')
                    .doc('inventory')
                    .update({
                      'inventory.${purchaseData['material']!}':
                          FieldValue.increment(double.parse(quantity!)),
                    })
                : null;
            log('Inventory updated for purchase: $purchaseData');
          })
          .then((value) {
            includeInDailyData
                ? FirebaseFirestore.instance
                    .collection('users')
                    .doc(FirebaseAuth.instance.currentUser!.uid)
                    .collection('DailyData')
                    .doc(Timestamp.now().toDate().toString().split(' ')[0])
                    .update({
                      'expenses': FieldValue.increment(
                        (double.parse(quantity!) * double.parse(price!)) +
                            double.parse(extraCosts!),
                      ),
                    })
                : null;
          })
          .catchError((error) {
            log('Failed to update inventory: $error');
          });
    } catch (e) {
      log('Error logging sale data: $e');
    }
  }
}
