import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final supabase = Supabase.instance.client;

  List<dynamic> cartItems = [];
  bool isLoading = true;
  bool isCheckoutLoading = false;

  @override
  void initState() {
    super.initState();
    fetchCart();
  }

  /// FETCH CART ITEMS
  Future<void> fetchCart() async {
    try {
      final userId = supabase.auth.currentUser!.id;

      final response = await supabase
          .from('cart_items')
          .select('''
            id,
            quantity,
            products (
              id,
              name,
              price,
              description
            )
          ''')
          .eq('user_id', userId);

      setState(() {
        cartItems = response;
        isLoading = false;
      });
    } catch (e) {
      print("Fetch Cart Error: $e");
    }
  }

  /// INCREASE QUANTITY
  Future<void> increaseQuantity(Map item) async {
    try {
      int quantity = item['quantity'];

      await supabase
          .from('cart_items')
          .update({'quantity': quantity + 1})
          .eq('id', item['id']);

      fetchCart();
    } catch (e) {
      print("Increase Error: $e");
    }
  }

  /// DECREASE QUANTITY
  Future<void> decreaseQuantity(Map item) async {
    try {
      int quantity = item['quantity'];

      if (quantity > 1) {
        await supabase
            .from('cart_items')
            .update({'quantity': quantity - 1})
            .eq('id', item['id']);
      } else {
        await supabase
            .from('cart_items')
            .delete()
            .eq('id', item['id']);
      }

      fetchCart();
    } catch (e) {
      print("Decrease Error: $e");
    }
  }

  /// REMOVE ITEM
  Future<void> removeItem(String id) async {
    try {
      await supabase.from('cart_items').delete().eq('id', id);
      fetchCart();
    } catch (e) {
      print("Delete Error: $e");
    }
  }

  /// CALCULATE TOTAL
  double calculateTotal() {
    double total = 0;

    for (var item in cartItems) {
      final price = item['products']['price'];
      final quantity = item['quantity'];

      total += price * quantity;
    }

    return total;
  }

  /// CHECKOUT FUNCTION (ORDER + ORDER ITEMS)
  Future<void> checkout() async {
    try {
      setState(() {
        isCheckoutLoading = true;
      });

      final userId = supabase.auth.currentUser!.id;

      if (cartItems.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cart is empty")),
        );
        return;
      }

      double total = calculateTotal();

      /// CREATE ORDER
      final order = await supabase
          .from('orders')
          .insert({
            'user_id': userId,
            'total_price': total,
            'status': 'pending'
          })
          .select()
          .single();

      final orderId = order['id'];

      /// INSERT ORDER ITEMS
      for (var item in cartItems) {
        await supabase.from('order_items').insert({
          'order_id': orderId,
          'product_id': item['products']['id'],
          'quantity': item['quantity'],
          'price': item['products']['price']
        });
      }

      /// CLEAR CART
      await supabase
          .from('cart_items')
          .delete()
          .eq('user_id', userId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order placed successfully")),
      );

      fetchCart();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Checkout failed: $e")),
      );
    } finally {
      setState(() {
        isCheckoutLoading = false;
      });
    }
  }

  /// UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Cart")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : cartItems.isEmpty
              ? const Center(child: Text("Cart is empty"))
              : Column(
                  children: [

                    /// CART LIST
                    Expanded(
                      child: ListView.builder(
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {

                          final item = cartItems[index];
                          final product = item['products'];

                          return Card(
                            margin: const EdgeInsets.all(10),
                            child: ListTile(
                              title: Text(product['name']),
                              subtitle: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [

                                  Text("₹${product['price']}"),

                                  const SizedBox(height: 5),

                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove),
                                        onPressed: () =>
                                            decreaseQuantity(item),
                                      ),

                                      Text(
                                        "${item['quantity']}",
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight:
                                                FontWeight.bold),
                                      ),

                                      IconButton(
                                        icon: const Icon(Icons.add),
                                        onPressed: () =>
                                            increaseQuantity(item),
                                      ),
                                    ],
                                  )
                                ],
                              ),

                              trailing: IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () =>
                                    removeItem(item['id']),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    /// TOTAL + CHECKOUT
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey),
                        ),
                      ),
                      child: Column(
                        children: [

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [

                              const Text(
                                "Total",
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),

                              Text(
                                "₹${calculateTotal()}",
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize:
                                  const Size(double.infinity, 50),
                            ),
                            onPressed:
                                isCheckoutLoading ? null : checkout,
                            child: isCheckoutLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text("Checkout"),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
    );
  }
}