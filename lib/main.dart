import 'package:flutter/material.dart';

// Product model for in-memory storage
class Product {
  final String name;
  final int quantity;
  final int price;

  Product({required this.name, required this.quantity, required this.price});
}

void main() async {
    // Skip initialization to avoid the `options != null` assertion. Replace
    // this with the generated DefaultFirebaseOptions as noted above.
    // You may also provide FirebaseOptions here manually if you prefer.
    // For now, log a warning so the developer is aware.
    // ignore: avoid_print
    print('Warning: Firebase not initialized on web because FirebaseOptions are missing. Run `flutterfire configure`.');
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: "Product Inventory Tracker",
    home: const ProductScreen(),
  ));
}

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final _formkey = GlobalKey<FormState>();
  final _namecontroller = TextEditingController();
  final _quantitycontroller = TextEditingController();
  final _pricecontroller = TextEditingController();
  String _status = "";

  // Firestore collection reference
  // In-memory list of products
  final List<Product> _products = [];

  // Add product to in-memory list
  void _addProduct() {
    if (_formkey.currentState!.validate()) {
      setState(() {
        _products.add(Product(
          name: _namecontroller.text,
          quantity: int.parse(_quantitycontroller.text),
          price: int.parse(_pricecontroller.text),
        ));
        
        _namecontroller.clear();
        _quantitycontroller.clear();
        _pricecontroller.clear();
        _status = "✅ Product Added Successfully";
      });
    }
  }

  // Calculate total stock value
  double getTotal() {
    double sum = 0;
    for (var product in _products) {
      sum += (product.quantity * product.price);
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Inventory Tracker"),
        backgroundColor: Colors.indigo,
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Form(
              key: _formkey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _namecontroller,
                    decoration: const InputDecoration(
                      labelText: "Enter product name",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Please enter name" : null,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _quantitycontroller,
                    decoration: const InputDecoration(
                      labelText: "Enter product quantity",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Please enter quantity" : null,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _pricecontroller,
                    decoration: const InputDecoration(
                      labelText: "Enter product price",
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? "Please enter price" : null,
                  ),
                  const SizedBox(height: 10),

                  ElevatedButton(
                      onPressed: _addProduct,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                      child: const Text("Save Product")),
                  const SizedBox(height: 10),
                  Text(_status, style: const TextStyle(color: Colors.green)),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Display products live from Firestore
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: _products.isEmpty
                        ? const Center(child: Text("No products found"))
                        : ListView.builder(
                            itemCount: _products.length,
                            itemBuilder: (context, index) {
                              final prod = _products[index];
                              return ListTile(
                                title: Text(prod.name),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Quantity: ${prod.quantity} | Price: ${prod.price}"),
                                    if (prod.quantity < 5)
                                      const Text("Low Stock!",
                                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                                  ],
                                ),
                              );
                            },
                          ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "Total Stock Value: ₹${getTotal()}",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ) 
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
