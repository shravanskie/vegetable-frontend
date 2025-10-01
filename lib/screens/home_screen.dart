import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomeScreen extends StatefulWidget {
  final String token;
  HomeScreen({required this.token});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String backendUrl = "http://10.0.2.2:8080/api";
  List vegetables = [];
  Map<int, int> cartQuantities = {}; // vegetable_id -> quantity

  @override
  void initState() {
    super.initState();
    fetchVegetables();
    fetchCart();
  }

  Future<void> fetchVegetables() async {
    final res = await http.get(
      Uri.parse("$backendUrl/vegetables"),
      headers: {"Authorization": "Bearer ${widget.token}"},
    );
    final data = jsonDecode(res.body);
    if (data['success']) {
      setState(() => vegetables = data['data']);
    }
  }

  Future<void> fetchCart() async {
    final res = await http.get(
      Uri.parse("$backendUrl/cart/list"),
      headers: {"Authorization": "Bearer ${widget.token}"},
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      Map<int, int> quantities = {};
      for (var item in data) {
        quantities[item['vegetable_id']] = item['quantity'];
      }
      setState(() => cartQuantities = quantities);
    }
  }

  Future<void> addToCart(int vegId) async {
    final res = await http.post(
      Uri.parse("$backendUrl/cart/add"),
      headers: {
        "Authorization": "Bearer ${widget.token}",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"vegetable_id": vegId, "quantity": 1}),
    );
    if (res.statusCode == 200) fetchCart();
  }

  Future<void> removeFromCart(int vegId) async {
    final res = await http.post(
      Uri.parse("$backendUrl/cart/remove"),
      headers: {
        "Authorization": "Bearer ${widget.token}",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"vegetable_id": vegId, "quantity": 1}),
    );
    if (res.statusCode == 200) fetchCart();
  }

  String imageUrl(String path) {
    if (path.startsWith("uploads/")) {
      return "http://10.0.2.2:8080/images/${path.split('/').last}";
    }
    return "http://10.0.2.2:8080/$path";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Vegetables")),
      body: vegetables.isEmpty
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // two columns
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.7, // taller cards
              ),
              itemCount: vegetables.length,
              itemBuilder: (context, index) {
                final veg = vegetables[index];
                final qty = cartQuantities[veg['ID']] ?? 0;

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Image section
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Image.network(
                            imageUrl(veg['image_url']),
                            fit: BoxFit.contain, // ✅ no cut
                          ),
                        ),
                      ),

                      // Name + Unit
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              veg['name'],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text("${veg['unit_quantity']} ${veg['unit']}"),
                          ],
                        ),
                      ),

                      // Quantity row pinned at bottom
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove_circle_outline),
                              onPressed: qty > 0
                                  ? () => removeFromCart(veg['ID'])
                                  : null,
                            ),
                            Text(
                              qty.toString(),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.add_circle_outline),
                              onPressed: () => addToCart(veg['ID']),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
