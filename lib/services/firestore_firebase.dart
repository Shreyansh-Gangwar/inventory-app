import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:inventory_app/services/firebase_auth.dart';
import 'package:flutter/material.dart';

class FirestoreFirebase with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String uid = AuthMethods().uid;

  Map<String, dynamic>? _dailyData;
  Map<String, dynamic>? _materialData;
  Map<String, dynamic>? _inventoryData;
  List? _purchaseDocs;
  List? _salesDocs;

  Map<String, dynamic>? get dailyData => _dailyData;
  Map<String, dynamic>? get materialData => _materialData;
  Map<String, dynamic>? get inventoryData => _inventoryData;
  List? get purchaseDocs => _purchaseDocs;
  List? get salesDocs => _salesDocs;

  Future<ChangeNotifier> fetchUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      log("User is not logged in");
      return this;
    }
    _dailyData = await getTodayDailyData();
    _materialData = await getMaterialData();
    _inventoryData = await getInventoryData();
    notifyListeners();

    return this;
  }

  Future<void> setInitialData() async {
    try {
      await _firestore
          .collection("users")
          .doc(_auth.currentUser!.uid)
          .collection("materialData")
          .doc("data")
          .set({
            'data': {
              'cementTypes': ['UltraTech', 'Shree Jang Rodhak', 'KGS'],
              'steelTypes': [
                'KBS 10mm',
                'KBS 12mm',
                'Rashmi 8mm',
                'Rashmi 10mm',
              ],
              'bricksTypes': ['Singh', 'Him', 'A+1', 'Dom'],
              'sandTypes': ['Sagar', 'Bajpur', 'Mota Retaa'],
              'stoneTypes': ['10mm', '20mm'],
              'wireTypes': ['TATA', 'Other'],
            },
          }, SetOptions(merge: true));
      log("Initial material data set successfully");
      await _firestore
          .collection("users")
          .doc(_auth.currentUser!.uid)
          .collection("materialData")
          .doc("inventory")
          .set({
            'inventory': {
              'cement': 0,
              'steel': 0,
              'bricks': 0,
              'sand': 0,
              'stone': 0,
              'wire': 0,
            },
          }, SetOptions(merge: true));
      for (var cementType in ['UltraTech', 'Shree Jang Rodhak', 'KGS']) {
        await _firestore
            .collection("users")
            .doc(_auth.currentUser!.uid)
            .collection("materialData")
            .doc('inventory')
            .collection('cement')
            .doc(cementType)
            .set({'quantity': 0, 'price': 0.0}, SetOptions(merge: true));
      }
      for (var steelType in [
        'KBS 12mm',
        'KBS 10mm',
        'Rashmi 10mm',
        'Rashmi 8mm',
      ]) {
        await _firestore
            .collection("users")
            .doc(_auth.currentUser!.uid)
            .collection("materialData")
            .doc('inventory')
            .collection('steel')
            .doc(steelType)
            .set({'quantity': 0, 'price': 0.0}, SetOptions(merge: true));
      }
      for (var bricksType in ['Singh', 'Him', 'A+1', 'Dom']) {
        await _firestore
            .collection("users")
            .doc(_auth.currentUser!.uid)
            .collection("materialData")
            .doc('inventory')
            .collection('bricks')
            .doc(bricksType)
            .set({'quantity': 0, 'price': 0.0}, SetOptions(merge: true));
      }
      for (var sandType in ['Sagar', 'Bajpur', 'Mota Retaa']) {
        await _firestore
            .collection("users")
            .doc(_auth.currentUser!.uid)
            .collection("materialData")
            .doc('inventory')
            .collection('sand')
            .doc(sandType)
            .set({'quantity': 0, 'price': 0.0}, SetOptions(merge: true));
      }
      for (var stoneType in ['10mm', '20mm']) {
        await _firestore
            .collection("users")
            .doc(_auth.currentUser!.uid)
            .collection("materialData")
            .doc('inventory')
            .collection('stone')
            .doc(stoneType)
            .set({'quantity': 0, 'price': 0.0}, SetOptions(merge: true));
      }
      for (var wireType in ['TATA', 'Other']) {
        await _firestore
            .collection("users")
            .doc(_auth.currentUser!.uid)
            .collection("materialData")
            .doc('inventory')
            .collection('wire')
            .doc(wireType)
            .set({'quantity': 0, 'price': 0.0}, SetOptions(merge: true));
      }

      log("Initial inventory data set successfully");
    } catch (e) {
      log("Error setting initial data: $e");
    }
  }

  addDailyDoc() async {
    // ✅ accept `data` as parameter

    final today = Timestamp.now().toDate().toString().split(' ')[0];
    CollectionReference dailyDataCollection = _firestore
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection('DailyData');

    DocumentSnapshot doc = await dailyDataCollection.doc(today).get();
    if (doc.exists) {
      log("Document already exists");
      return doc.data() as Map<String, dynamic>?;
    }
    dailyDataCollection
        .doc(today)
        .set({
          'date': Timestamp.now().toDate(),
          'revenue': 0,
          'profit': 0,
          'expenses': 0,
          'sale': 0,
        })
        .then((value) => log("Daily data added"))
        .catchError((error) => log("Failed to add daily Data: $error"));
    return doc.data() as Map<String, dynamic>?;
  }

  void initListeners() {
    listenToDailyData();
    listenToMaterialData();
    listenToInventoryData();
    listenToDailyDocuments(); // ✅ ADDED
    log("Listeners initialized");
  }

  void listenToDailyDocuments() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final String today = Timestamp.now().toDate().toString().split(' ')[0];
    final userDoc = _firestore
        .collection('users')
        .doc(uid)
        .collection('DailyData')
        .doc(today);

    // Listener for purchases
    userDoc.collection('purchases').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        _purchaseDocs = [];
      } else {
        _purchaseDocs = [for (var doc in snapshot.docs) doc.data()];
      }
      notifyListeners();
      log("Live update - Purchases: $_purchaseDocs");
    }, onError: (e) => log("Error listening to purchases: $e"));

    // Listener for sales
    userDoc.collection('sales').snapshots().listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        _salesDocs = [];
      } else {
        _salesDocs = [for (var doc in snapshot.docs) doc.data()];
      }
      notifyListeners();
      log("Live update - Sales: $_salesDocs");
    }, onError: (e) => log("Error listening to sales: $e"));
  }

  void listenToDailyData() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final today = Timestamp.now().toDate().toString().split(' ')[0];

    _firestore
        .collection('users')
        .doc(uid)
        .collection('DailyData')
        .doc(today)
        .snapshots()
        .listen((doc) {
          _dailyData = doc.data();
          notifyListeners();
          log("Daily data updated in real-time: $_dailyData");
        });
  }

  void listenToMaterialData() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _firestore
        .collection('users')
        .doc(uid)
        .collection('materialData')
        .doc('data')
        .snapshots()
        .listen((doc) {
          _materialData = doc.data();
          notifyListeners();
          log("Material data updated in real-time: $_materialData");
        });
  }

  Future<Map<String, dynamic>?> getMaterialData() async {
    // ✅ new method
    try {
      DocumentSnapshot doc =
          await _firestore
              .collection("users")
              .doc(uid)
              .collection("materialData")
              .doc("data")
              .get();
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      log("Error fetching material data: $e");
      return null;
    }
  }

  void listenToInventoryData() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final List<String> collections = [
      'cement',
      'steel',
      'bricks',
      'sand',
      'stone',
      'wire',
    ];

    for (String collection in collections) {
      _firestore
          .collection('users')
          .doc(uid)
          .collection('materialData')
          .doc('inventory')
          .collection(collection)
          .snapshots()
          .listen(
            (snapshot) {
              final data = {for (var doc in snapshot.docs) doc.id: doc.data()};

              _inventoryData ??= {};
              _inventoryData![collection] = data;

              notifyListeners();
              log(
                "Inventory data updated in real-time '$collection': ${_inventoryData![collection]}",
              );
            },
            onError: (e) {
              log("Error listening to $collection inventory: $e");
            },
          );
      _firestore
          .collection('users')
          .doc(uid)
          .collection('materialData')
          .doc('inventory')
          .snapshots()
          .listen(
            (docSnapshot) {
              if (docSnapshot.exists) {
                _inventoryData ??= {};
                _inventoryData!['overallStock'] = docSnapshot.data();

                notifyListeners();
                log(
                  "Overall inventory stock updated: ${_inventoryData!['overallStock']}",
                );
              }
            },
            onError: (e) {
              log("Error listening to overall inventory stock: $e");
            },
          );
    }
  }

  Future<Map<String, dynamic>?> getInventoryData() async {
    // ✅ new method
    Map<String, dynamic>? inventoryData;
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    List<String> collections = [
      'cement',
      'steel',
      'bricks',
      'sand',
      'stone',
      'wire',
    ];
    final overallStockDoc =
        await _firestore
            .collection("users")
            .doc(uid)
            .collection("materialData")
            .doc("inventory")
            .get();
    try {
      for (String collection in collections) {
        QuerySnapshot snapshot =
            await _firestore
                .collection("users")
                .doc(uid)
                .collection("materialData")
                .doc("inventory")
                .collection(collection)
                .get();

        if (snapshot.docs.isNotEmpty) {
          inventoryData ??= {};
          inventoryData[collection] = {
            for (var doc in snapshot.docs) doc.id: doc.data(),
          };
        }
      }
      inventoryData!['overallStock'] = overallStockDoc.data();
      return inventoryData;
    } catch (e) {
      log("Error fetching inventory data: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> getTodayDailyData() async {
    // ✅ new method
    try {
      final today = Timestamp.now().toDate().toString().split(' ')[0];
      DocumentSnapshot doc =
          await _firestore
              .collection("users")
              .doc(uid)
              .collection("DailyData")
              .doc(today)
              .get();
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      log("Error fetching daily data: $e");
      return null;
    }
  }

  Future<void> getDailyDocuments() async {
    final String today = Timestamp.now().toDate().toString().split(' ')[0];
    final userDoc = _firestore
        .collection('users')
        .doc(_auth.currentUser!.uid)
        .collection('DailyData')
        .doc(today);

    try {
      // Fetch purchases
      await userDoc.collection('purchases').get().then((purchasesSnapshot) {
        if (purchasesSnapshot.docs.isEmpty) {
          log("No purchase documents found for today.");
          _purchaseDocs = [];
        } else {
          log("Purchase documents found: ${purchasesSnapshot.docs.length}");
          _purchaseDocs = [for (var doc in purchasesSnapshot.docs) doc.data()];
        }
      });

      // Fetch sales
      await userDoc.collection('sales').get().then((salesSnapshot) {
        if (salesSnapshot.docs.isEmpty) {
          log("No sales documents found for today.");
          _salesDocs = [];
        } else {
          log("Sales documents found: ${salesSnapshot.docs.length}");
          _salesDocs = [for (var doc in salesSnapshot.docs) doc.data()];
        }
      });

      notifyListeners();
      log("Purchase documents fetched successfully: $_purchaseDocs");
      log("Sales documents fetched successfully: $_salesDocs");
    } catch (error) {
      log("Error getting daily documents: $error");
    }
  }
}
