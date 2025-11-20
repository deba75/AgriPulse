import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/payment_provider.dart';
import '../../utils/formatters.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.totalItemCount == 0) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Your cart is empty', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Add some products to get started', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          final farmerIds = cartProvider.farmerIds;
          
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: farmerIds.length,
                  itemBuilder: (context, index) {
                    final farmerId = farmerIds[index];
                    final farmerItems = cartProvider.getCartItems(farmerId);
                    final farmerTotal = cartProvider.getFarmerTotal(farmerId);
                    
                    if (farmerItems.isEmpty) return const SizedBox.shrink();
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Farmer header
                            Row(
                              children: [
                                Icon(Icons.person, color: Colors.blue[600]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Farmer: ${farmerItems.first.product.farmerName}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                ),
                                Text(
                                  '৳${AppFormatters.formatCurrency(farmerTotal)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            
                            // Items for this farmer
                            ...farmerItems.map((item) => _buildCartItem(context, farmerId, item, cartProvider)),
                            
                            const SizedBox(height: 12),
                            
                            // Checkout button for this farmer
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _checkoutFarmer(context, farmerId, farmerItems),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                icon: const Icon(Icons.shopping_cart_checkout),
                                label: Text('Checkout - ৳${AppFormatters.formatCurrency(farmerTotal)}'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              // Total summary at bottom
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border(top: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total (${farmerIds.length} farmer${farmerIds.length > 1 ? 's' : ''}):',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '৳${AppFormatters.formatCurrency(cartProvider.totalAmount)}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _checkoutAll(context, cartProvider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.payment),
                        label: const Text('Checkout All', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, String farmerId, CartItem item, CartProvider cartProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Product image placeholder
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: item.product.imageUrls.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item.product.imageUrls.first,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => 
                          Icon(Icons.image, color: Colors.grey[400]),
                    ),
                  )
                : Icon(Icons.eco, color: Colors.green[400], size: 30),
          ),
          const SizedBox(width: 12),
          
          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '৳${item.product.pricePerKg}/${item.product.unit}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                if (item.notes != null && item.notes!.isNotEmpty)
                  Text(
                    'Note: ${item.notes}',
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          
          // Quantity controls
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  if (item.quantity > 1) {
                    cartProvider.updateQuantity(farmerId, item.product.id, item.quantity - 1);
                  } else {
                    cartProvider.removeFromCart(farmerId, item.product.id);
                  }
                },
                icon: const Icon(Icons.remove_circle_outline),
                color: Colors.red,
                iconSize: 20,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1)} ${item.product.unit}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              IconButton(
                onPressed: () {
                  if (item.quantity < item.product.quantity) {
                    cartProvider.updateQuantity(farmerId, item.product.id, item.quantity + 1);
                  }
                },
                icon: const Icon(Icons.add_circle_outline),
                color: Colors.green,
                iconSize: 20,
              ),
            ],
          ),
          
          // Price and remove
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '৳${AppFormatters.formatCurrency(item.totalPrice)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
              ),
              IconButton(
                onPressed: () => cartProvider.removeFromCart(farmerId, item.product.id),
                icon: const Icon(Icons.delete_outline),
                color: Colors.red[400],
                iconSize: 18,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _checkoutFarmer(BuildContext context, String farmerId, List<CartItem> items) {
    _showCheckoutDialog(context, farmerId, items);
  }

  void _checkoutAll(BuildContext context, CartProvider cartProvider) {
    final farmerIds = cartProvider.farmerIds;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Checkout All'),
        content: Text(
          'This will create ${farmerIds.length} separate order${farmerIds.length > 1 ? 's' : ''} for different farmers. Each farmer will receive their own order.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              for (final farmerId in farmerIds) {
                final items = cartProvider.getCartItems(farmerId);
                _checkoutFarmer(context, farmerId, items);
              }
            },
            child: const Text('Proceed'),
          ),
        ],
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context, String farmerId, List<CartItem> items) {
    final addressController = TextEditingController();
    final notesController = TextEditingController();
    String selectedPaymentMethod = 'bKash';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Checkout - ${items.first.product.farmerName}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order summary
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Order Summary:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...items.map((item) => Text(
                        '${item.product.name} - ${item.quantity} ${item.product.unit} (৳${AppFormatters.formatCurrency(item.totalPrice)})',
                        style: const TextStyle(fontSize: 12),
                      )),
                      const Divider(height: 16),
                      Text(
                        'Total: ৳${AppFormatters.formatCurrency(items.fold(0.0, (sum, item) => sum + item.totalPrice))}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: 'Delivery Address',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Payment Method Selection
                DropdownButtonFormField<String>(
                  value: selectedPaymentMethod,
                  decoration: const InputDecoration(
                    labelText: 'Payment Method',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.payment),
                  ),
                  items: ['bKash', 'Nagad', 'Bank Transfer', 'Cash'].map((method) {
                    return DropdownMenuItem(
                      value: method,
                      child: Row(
                        children: [
                          Icon(_getPaymentMethodIcon(method), size: 20),
                          const SizedBox(width: 8),
                          Text(method),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedPaymentMethod = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            Consumer<ProductProvider>(
              builder: (context, productProvider, child) {
                return ElevatedButton.icon(
                  onPressed: productProvider.isLoading
                      ? null
                      : () => _processCheckout(
                            context,
                            farmerId,
                            items,
                            addressController.text.trim(),
                            notesController.text.trim(),
                            selectedPaymentMethod,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  icon: productProvider.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.payment),
                  label: const Text('Place Order'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'bKash':
        return Icons.phone_android;
      case 'Nagad':
        return Icons.phone_iphone;
      case 'Bank Transfer':
        return Icons.account_balance;
      case 'Cash':
        return Icons.money;
      default:
        return Icons.payment;
    }
  }

  Future<void> _processCheckout(
    BuildContext context,
    String farmerId,
    List<CartItem> items,
    String deliveryAddress,
    String notes,
    String paymentMethod,
  ) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    if (authProvider.user == null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to place orders'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Convert cart items to the format expected by createOrderFromCart
    final cartItems = items.map((item) => {
      'productId': item.product.id,
      'quantity': item.quantity,
      'notes': item.notes,
    }).toList();

    final orderId = await productProvider.createOrderFromCart(
      farmerId,
      items.first.product.farmerName,
      authProvider.user!.id,
      authProvider.user!.name,
      cartItems,
      deliveryAddress.isEmpty ? null : deliveryAddress,
      notes.isEmpty ? null : notes,
    );

    if (context.mounted) {
      Navigator.pop(context); // Close checkout dialog

      if (orderId != null) {
        // Create payment record
        final totalAmount = items.fold(0.0, (sum, item) => sum + item.totalPrice);
        final paymentId = await paymentProvider.createPayment(
          orderId: orderId,
          farmerId: farmerId,
          farmerName: items.first.product.farmerName,
          sellerId: authProvider.user!.id,
          sellerName: authProvider.user!.name,
          amount: totalAmount,
          method: paymentMethod,
          notes: 'Payment for multiple products from ${items.first.product.farmerName}',
        );

        // Clear cart for this farmer
        cartProvider.clearFarmerCart(farmerId);

        if (paymentId != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order placed successfully! Payment pending via $paymentMethod'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order placed but payment setup failed: ${paymentProvider.error}'),
              backgroundColor: Colors.orange,
            ),
          );
        }

        // Close cart screen if all items are processed
        if (cartProvider.totalItemCount == 0) {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to place order: ${productProvider.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}