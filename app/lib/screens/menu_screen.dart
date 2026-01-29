import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sin_limites/services/pocketbase_service.dart';
import 'package:sin_limites/services/session_service.dart';
import 'package:sin_limites/models/models.dart';
import 'package:sin_limites/utils/theme.dart';

class MenuScreen extends StatefulWidget {
  final Table destinationTable;
  final TableSession? destinationSession;

  const MenuScreen({
    super.key,
    required this.destinationTable,
    this.destinationSession,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<MenuItem> _menuItems = [];
  List<MenuItem> _filteredItems = [];
  Map<String, int> _cart = {}; // menuItemId -> quantity
  bool _isLoading = true;
  String? _selectedCategory;
  bool _showRecommended = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    try {
      final sessionService = Provider.of<SessionService>(context, listen: false);
      final pbService = Provider.of<PocketBaseService>(context, listen: false);

      if (sessionService.currentVenue == null) return;

      final items = await pbService.getMenuItems(
        sessionService.currentVenue!.id,
      );

      setState(() {
        _menuItems = items;
        _filterItems();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar menú: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterItems() {
    List<MenuItem> filtered = _menuItems.where((item) => item.inStock).toList();

    // Filter by category if selected
    if (_selectedCategory != null) {
      filtered = filtered.where((item) => item.category == _selectedCategory).toList();
      _showRecommended = false;
    } else if (_showRecommended && widget.destinationSession != null) {
      // Show recommended based on preferences
      final prefs = widget.destinationSession!.preferencesTags;
      if (prefs.isNotEmpty) {
        filtered = filtered.where((item) {
          return item.tags.any((tag) => prefs.contains(tag));
        }).toList();
      }
    }

    setState(() {
      _filteredItems = filtered;
    });
  }

  List<String> get _categories {
    return _menuItems.map((item) => item.category).toSet().toList()..sort();
  }

  bool get _hasPreferences {
    return widget.destinationSession?.preferencesTags.isNotEmpty ?? false;
  }

  int get _totalItems {
    return _cart.values.fold(0, (sum, qty) => sum + qty);
  }

  int get _totalPrice {
    int total = 0;
    _cart.forEach((itemId, qty) {
      final item = _menuItems.firstWhere((i) => i.id == itemId);
      total += item.price * qty;
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mesa ${widget.destinationTable.number}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Warning if no preferences
                if (!_hasPreferences)
                  Container(
                    color: Colors.orange.withOpacity(0.2),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Esta mesa no ha elegido preferencias. Puedes enviar cualquier opción.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Category filters
                SizedBox(
                  height: 60,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      if (_hasPreferences)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('Recomendados'),
                            selected: _showRecommended && _selectedCategory == null,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = null;
                                _showRecommended = true;
                                _filterItems();
                              });
                            },
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('Todos'),
                          selected: _selectedCategory == null && !_showRecommended,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = null;
                              _showRecommended = false;
                              _filterItems();
                            });
                          },
                        ),
                      ),
                      ..._categories.map((category) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(category),
                            selected: _selectedCategory == category,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = selected ? category : null;
                                _filterItems();
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                // Menu items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      final qty = _cart[item.id] ?? 0;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: Theme.of(context).textTheme.titleMedium,
                                        ),
                                        if (item.description.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            item.description,
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Text(
                                    item.formattedPrice,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              
                              // Tags
                              if (item.tags.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: item.tags.map((tag) {
                                    final isPreferred = widget.destinationSession?.preferencesTags.contains(tag) ?? false;
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isPreferred 
                                            ? AppTheme.primaryColor.withOpacity(0.3)
                                            : AppTheme.backgroundColor,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        tag,
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                              
                              // Quantity controls
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (qty > 0) ...[
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          if (qty > 1) {
                                            _cart[item.id] = qty - 1;
                                          } else {
                                            _cart.remove(item.id);
                                          }
                                        });
                                      },
                                      icon: const Icon(Icons.remove_circle_outline),
                                      color: AppTheme.primaryColor,
                                    ),
                                    Text(
                                      qty.toString(),
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ],
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _cart[item.id] = qty + 1;
                                      });
                                    },
                                    icon: const Icon(Icons.add_circle),
                                    color: AppTheme.primaryColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Cart summary and send button
                if (_cart.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$_totalItems items',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '\$${_totalPrice.toString().replaceAllMapped(
                                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                                  (Match m) => '${m[1]}.',
                                )}',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _sendOrder,
                            child: const Text('Enviar Pedido'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _sendOrder() async {
    // TODO: Check if this is first or second contact
    // For now, always treat as first contact
    try {
      final sessionService = Provider.of<SessionService>(context, listen: false);
      final pbService = Provider.of<PocketBaseService>(context, listen: false);

      if (sessionService.currentSession == null) return;

      // Create order items
      final items = _cart.entries.map((entry) {
        final item = _menuItems.firstWhere((i) => i.id == entry.key);
        return OrderItem(
          menuItemId: item.id,
          qty: entry.value,
          priceSnapshot: item.price,
        );
      }).toList();

      // Send order
      await pbService.createContactAttempt(
        venueId: sessionService.currentVenue!.id,
        fromTableNumber: sessionService.currentTableNumber!,
        toTableNumber: widget.destinationTable.number,
        items: items,
        isSecond: false,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Pedido enviado!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al enviar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
