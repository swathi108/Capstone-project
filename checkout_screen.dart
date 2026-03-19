import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {

  final TextEditingController addressController = TextEditingController();

  String paymentMethod = "Cash on Delivery";
  bool isLoading = false;

  final supabase = Supabase.instance.client;

  Future<void> placeOrder() async {

    /// ADDRESS VALIDATION
    if (addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter delivery address")),
      );
      return;
    }

    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      /// CREATE ORDER
      await supabase.from('orders').insert({
        'user_id': user.id,
        'address': addressController.text,
        'payment_method': paymentMethod,
        'status': 'Ordered',
        'created_at': DateTime.now().toIso8601String()
      });

      /// CLEAR CART
      await supabase
          .from('cart_items')
          .delete()
          .eq('user_id', user.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Order Placed Successfully 🎉"),
        ),
      );

      /// GO BACK TO CART
      Navigator.pop(context);

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error placing order: $e"),
        ),
      );

    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Checkout"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            /// ADDRESS TITLE
            const Text(
              "Delivery Address",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            /// ADDRESS FIELD
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Enter your address",
              ),
            ),

            const SizedBox(height: 20),

            /// PAYMENT TITLE
            const Text(
              "Payment Method",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            /// PAYMENT DROPDOWN
            DropdownButtonFormField<String>(
              value: paymentMethod,

              items: const [

                DropdownMenuItem(
                  value: "Cash on Delivery",
                  child: Text("Cash on Delivery"),
                ),

                DropdownMenuItem(
                  value: "UPI",
                  child: Text("UPI"),
                ),

                DropdownMenuItem(
                  value: "Card",
                  child: Text("Card"),
                ),
              ],

              onChanged: (value) {
                setState(() {
                  paymentMethod = value!;
                });
              },
            ),

            const Spacer(),

            /// PLACE ORDER BUTTON
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),

                onPressed: isLoading ? null : placeOrder,

                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        "Place Order",
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            )
          ],
        ),
      ),
    );
  }
}