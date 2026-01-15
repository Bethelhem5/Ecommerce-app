
/*import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ViewOrdersScreen extends StatefulWidget {
  final String token;
  final String orderId;

  const ViewOrdersScreen({
    super.key,
    required this.token,
    required this.orderId,
  });

  @override
  State<ViewOrdersScreen> createState() => _ViewOrdersScreenState();
}

class _ViewOrdersScreenState extends State<ViewOrdersScreen> {
  bool isLoading = true;
  String? error;
  Map<String, dynamic>? order;

  // 🔗 Backend base URL
  static const String baseUrl = 'http://10.172.37.58:7777';

  @override
  void initState() {
    super.initState();
    fetchOrderById();
  }

  Future<void> fetchOrderById() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/orders/customer/${widget.orderId}'),
        headers: {
          'Authorization': 'Bearer ${widget.token}', // 🔑 REQUIRED
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          order = jsonDecode(response.body);
          isLoading = false;
        });
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized – please login again');
      } else {
        throw Exception('Failed to load order');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🆔 Order ID
                      Text(
                        'Order ID: ${order!['_id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // 📦 Status
                      Row(
                        children: [
                          const Text(
                            'Status: ',
                            style: TextStyle(fontSize: 16),
                          ),
                          Chip(
                            label: Text(order!['status']),
                            backgroundColor:
                                statusColor(order!['status']).withOpacity(0.2),
                            labelStyle: TextStyle(
                              color: statusColor(order!['status']),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // 💰 Total
                      Text(
                        'Total: \$${order!['total']}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Divider(height: 32),

                      const Text(
                        'Items',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // 🛒 Order Items
                      Expanded(
                        child: ListView.builder(
                          itemCount: order!['items'].length,
                          itemBuilder: (context, index) {
                            final item = order!['items'][index];
                            return Card(
                              child: ListTile(
                                title: Text(item['product']['name']),
                                subtitle: Text(
                                  'Quantity: ${item['quantity']}',
                                ),
                                trailing: Text(
                                  '\$${item['price']}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}*/
