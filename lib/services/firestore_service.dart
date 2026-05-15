import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
// ignore_for_file: unused_import

// Handles saving and reading orders from Firebase Firestore
class FirestoreService {
  FirebaseFirestore db = FirebaseFirestore.instance;

  // Save a new order to Firestore
  Future<void> placeOrder(List<Product> cartItems, double total) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Turn each product into a simple map to store in Firestore
    List<Map<String, dynamic>> items = [];
    for (var product in cartItems) {
      items.add({
        'id': product.id,
        'title': product.title,
        'price': product.price,
        'image': product.image,
      });
    }

    // Add the order document to the 'orders' collection
    await db.collection('orders').add({
      'userId': user.uid,
      'items': items,
      'total': total,
      'date': DateTime.now().toString(),
      'status': 'Placed',
    });
  }

  // ---- Admin: Product CRUD ----

  // Add a new product to Firestore
  Future<void> addProduct(Map<String, dynamic> productData) async {
    await db.collection('products').add(productData);
  }

  // Update an existing product in Firestore
  Future<void> updateProduct(String id, Map<String, dynamic> productData) async {
    await db.collection('products').doc(id).update(productData);
  }

  // Delete a product from Firestore
  Future<void> deleteProduct(String id) async {
    await db.collection('products').doc(id).delete();
  }

  // Get all admin-added products from Firestore
  Future<List<Product>> getAdminProducts() async {
    QuerySnapshot snapshot = await db.collection('products').get();

    List<Product> products = [];
    for (var doc in snapshot.docs) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      products.add(Product.fromFirestore(data, doc.id));
    }

    return products;
  }

  // ---- Orders ----

  // Get all orders for the current user from Firestore
  Future<List<Map<String, dynamic>>> getOrders() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    QuerySnapshot snapshot = await db
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .get();

    List<Map<String, dynamic>> orders = [];
    for (var doc in snapshot.docs) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;
      orders.add(data);
    }

    return orders;
  }
}
