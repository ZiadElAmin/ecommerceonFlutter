import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';
import '../widgets/product_image.dart';

class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  FirestoreService firestoreService = FirestoreService();
  List<Product> products = [];
  bool isLoading = true;

  // Controllers for the add/edit form
  TextEditingController titleController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController categoryController = TextEditingController();

  // The image path chosen from the predefined list
  String selectedImage = '';

  // Predefined images the admin can pick from
  List<Map<String, String>> predefinedImages = [
    {'path': 'assets/images/electronics.png', 'label': 'Electronics'},
    {'path': 'assets/images/clothing.png', 'label': 'Clothing'},
    {'path': 'assets/images/jewelry.png', 'label': 'Jewelry'},
    {'path': 'assets/images/sports.png', 'label': 'Sports'},
    {'path': 'assets/images/books.png', 'label': 'Books'},
    {'path': 'assets/images/home.png', 'label': 'Home'},
  ];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // Load all admin products from Firestore
  void loadProducts() async {
    List<Product> result = await firestoreService.getAdminProducts();
    setState(() {
      products = result;
      isLoading = false;
    });
  }

  // Clear all form fields
  void clearForm() {
    titleController.clear();
    priceController.clear();
    descriptionController.clear();
    categoryController.clear();
    selectedImage = '';
  }

  // Show the add or edit form as a bottom sheet
  void showProductForm({Product? existingProduct}) {
    // If editing, fill in the existing values
    if (existingProduct != null) {
      titleController.text = existingProduct.title;
      priceController.text = existingProduct.price.toString();
      descriptionController.text = existingProduct.description;
      categoryController.text = existingProduct.category;
      selectedImage = existingProduct.image;
    } else {
      clearForm();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        // StatefulBuilder lets us update selectedImage inside the bottom sheet
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existingProduct != null ? 'Edit Product' : 'Add New Product',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),

                    // Title field
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Product Title',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Price field
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Price',
                        prefixText: '\$ ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Category field
                    TextField(
                      controller: categoryController,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        hintText: 'e.g. electronics, clothing',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Description field
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    // Image picker — choose from predefined asset images
                    Text(
                      'Choose Product Image:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1,
                      ),
                      itemCount: predefinedImages.length,
                      itemBuilder: (context, index) {
                        String imagePath = predefinedImages[index]['path']!;
                        String label = predefinedImages[index]['label']!;
                        bool isSelected = selectedImage == imagePath;

                        return GestureDetector(
                          onTap: () {
                            setSheetState(() {
                              selectedImage = imagePath;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected ? Colors.blue : Colors.grey[300]!,
                                width: isSelected ? 2.5 : 1,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              color: isSelected ? Colors.blue[50] : Colors.grey[100],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  imagePath,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected ? Colors.blue : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 16),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () async {
                          // Validate required fields
                          if (titleController.text.isEmpty ||
                              priceController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Title and price are required')),
                            );
                            return;
                          }

                          if (selectedImage.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Please choose an image')),
                            );
                            return;
                          }

                          Map<String, dynamic> productData = {
                            'title': titleController.text.trim(),
                            'price': double.tryParse(priceController.text) ?? 0,
                            'description': descriptionController.text.trim(),
                            'category': categoryController.text.trim(),
                            'image': selectedImage,
                            'rating': 0.0,
                          };

                          Navigator.pop(context);

                          if (existingProduct != null) {
                            await firestoreService.updateProduct(
                                existingProduct.id, productData);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Product updated!')),
                            );
                          } else {
                            await firestoreService.addProduct(productData);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Product added!')),
                            );
                          }

                          loadProducts();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          existingProduct != null ? 'Update Product' : 'Add Product',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Delete a product with a confirmation dialog
  void deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Product'),
          content: Text('Are you sure you want to delete "${product.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await firestoreService.deleteProduct(product.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Product deleted')),
                );
                loadProducts();
              },
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Panel'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No products added yet',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tap + to add your first product',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    Product product = products[index];

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        // Product image (asset or network)
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: ProductImage(
                            imageUrl: product.image,
                            width: 50,
                            height: 50,
                          ),
                        ),
                        title: Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13),
                        ),
                        subtitle: Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.blue),
                              onPressed: () =>
                                  showProductForm(existingProduct: product),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteProduct(product),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => showProductForm(),
        backgroundColor: Colors.orange,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
