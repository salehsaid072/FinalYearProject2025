import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order.dart' as model;
import '../services/order_service.dart';
import '../services/auth_service.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  _OrdersPageState createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final OrderService _orderService = OrderService();
  final AuthService _authService = AuthService();
  List<model.Order> _orders = [];
  bool _isLoading = true;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    try {
      final user = _authService.currentUser;
      if (user != null) {
        _currentUserId = user.uid;
        _orders = await _orderService.getOrdersBySeller(_currentUserId!);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please sign in to view orders')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load orders: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  DataColumn _buildDataColumn(String label, {bool isNumeric = false}) {
    return DataColumn(
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            fontSize: 13,
          ),
        ),
      ),
      numeric: isNumeric,
    );
  }

  Widget _buildStatusChip(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _orders.isEmpty
              ? const Center(child: Text('No orders found'))
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dataTableTheme: DataTableThemeData(
                          headingRowColor:
                              MaterialStateProperty.resolveWith<Color>(
                            (Set<MaterialState> states) => Colors.grey[50]!,
                          ),
                          dataRowColor:
                              MaterialStateProperty.resolveWith<Color?>(
                            (Set<MaterialState> states) {
                              if (states.contains(MaterialState.hovered)) {
                                return Colors.grey[100];
                              }
                              return null;
                            },
                          ),
                          dividerThickness: 1,
                          dataTextStyle: const TextStyle(fontSize: 13),
                          headingTextStyle: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowHeight: 60,
                          dataRowMinHeight: 80,
                          dataRowMaxHeight: 80,
                          horizontalMargin: 16,
                          columnSpacing: 20,
                          headingRowColor: MaterialStateProperty.resolveWith<Color>(
                            (Set<MaterialState> states) => Colors.grey[50]!,
                          ),
                          dataRowColor: MaterialStateProperty.resolveWith<Color>(
                            (Set<MaterialState> states) => Colors.white,
                          ),
                          dividerThickness: 1,
                          border: TableBorder(
                            horizontalInside: BorderSide(
                              color: Colors.grey[200]!,
                              width: 1,
                            ),
                          ),
                          columns: [
                            _buildDataColumn('Order ID'),
                            _buildDataColumn('Product'),
                            _buildDataColumn('Buyer'),
                            _buildDataColumn('Phone'),
                            _buildDataColumn('Location'),
                            _buildDataColumn('Qty', isNumeric: true),
                            _buildDataColumn('Total', isNumeric: true),
                            _buildDataColumn('Status'),
                            _buildDataColumn('Date'),
                            _buildDataColumn('Actions'),
                          ],
                          rows: _orders.map<DataRow>((order) {
                            final dateFormat = DateFormat('MMM dd, yyyy');
                            final timeFormat = DateFormat('h:mm a');

                            return DataRow(
                              cells: [
                                DataCell(
                                  Center(
                                    child: Text(
                                      '#${order.id.substring(0, 8)}',
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.w500,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Center(
                                    child: Text(
                                      order.productName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Center(
                                    child: Text(
                                      order.buyerName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Center(
                                    child: Text(
                                      order.phoneNumber,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        order.address,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Center(
                                    child: Text(
                                      '${order.quantity} pcs',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Center(
                                    child: Text(
                                      '\$${(order.price * order.quantity).toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  _buildStatusChip(order.status),
                                ),
                                DataCell(
                                  Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          dateFormat.format(order.timestamp),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 13,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          timeFormat.format(order.timestamp),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (order.status == model.Order.statusPending)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: 24,
                                          ),
                                          onPressed: () => _updateOrderStatus(
                                            order.id,
                                            model.Order.statusConfirmed,
                                          ),
                                          tooltip: 'Confirm Order',
                                        ),
                                      if (order.status == model.Order.statusPending)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                            size: 24,
                                          ),
                                          onPressed: () => _updateOrderStatus(
                                            order.id,
                                            model.Order.statusCancelled,
                                          ),
                                          tooltip: 'Cancel Order',
                                        ),
                                      if (order.status == model.Order.statusConfirmed)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.done_all,
                                            color: Colors.blue,
                                            size: 24,
                                          ),
                                          onPressed: () => _updateOrderStatus(
                                            order.id,
                                            model.Order.statusCompleted,
                                          ),
                                          tooltip: 'Mark as Completed',
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }

  Future<void> _updateOrderStatus(
      String orderId, String newStatus) async {
    try {
      setState(() => _isLoading = true);

      final order = _orders.firstWhere((o) => o.id == orderId);
      final user = _authService.currentUser;

      await _orderService.updateOrderStatus(orderId, newStatus);

      String message = '';
      if (newStatus == model.Order.statusConfirmed) {
        message =
            'Your order #${orderId.substring(0, 8)} has been confirmed by ${user?.displayName ?? 'the farmer'}. '
            'Your order will be prepared for delivery.';
      } else if (newStatus == model.Order.statusCancelled) {
        message =
            'Your order #${orderId.substring(0, 8)} has been cancelled by ${user?.displayName ?? 'the farmer'}. '
            'If this is a mistake, please contact support.';
      } else if (newStatus == model.Order.statusCompleted) {
        message =
            'Your order #${orderId.substring(0, 8)} has been marked as completed by ${user?.displayName ?? 'the farmer'}. '
            'Thank you for your purchase!';
      }

      if (message.isNotEmpty) {
        try {
          await _orderService.sendOrderNotification(
            orderId: orderId,
            buyerId: order.buyerId,
            message: message,
          );
          debugPrint('Notification sent to buyer: $message');
        } catch (e) {
          debugPrint('Failed to send notification: $e');
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order marked as ${newStatus.toLowerCase()}')),
        );
        await _loadOrders();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update order status: $e')),
        );
      }
      debugPrint('Error in _updateOrderStatus: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case model.Order.statusConfirmed:
        return Colors.green;
      case model.Order.statusCancelled:
        return Colors.red;
      case model.Order.statusCompleted:
        return Colors.blue;
      case model.Order.statusPending:
      default:
        return Colors.orange;
    }
  }
}
