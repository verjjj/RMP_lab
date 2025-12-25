import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://fqscyejkgyconmgtxlbb.supabase.co',
    anonKey: 'sb_publishable_iffCkf8dwp4N9MY7nTKlCA_D8uUh0sT',
  );
  runApp(const ProductApp());
}

class ProductApp extends StatelessWidget {
  const ProductApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Справочник продуктов',
      home: const ProductScreen(),
    );
  }
}

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  _ProductScreenState createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final List<String> _categories = ['Все', 'Фрукты', 'Овощи', 'Мясо', 'Молочные', 'Крупы', 'Рыба', 'Орехи', 'Напитки', 'Сладости'];
  String _selectedCategory = 'Все';
  String _searchQuery = '';
  List<Map<String, dynamic>> _products = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _BD();
  }

  Future<void> _BD() async {
    var query = _supabase.from('products').select();
    if (_selectedCategory != 'Все') query = query.eq('category', _selectedCategory);
    if (_searchQuery.isNotEmpty) query = query.ilike('name', '%$_searchQuery%');
    final response = await query;
    setState(() {
      _products = List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> _toggleFavorite(Map<String, dynamic> product) async {
    final productId = product['id'];
    final newStatus = !(product['is_favorite'] ?? false);
    await _supabase.from('products').update({'is_favorite': newStatus}).eq('id', productId);
    
    setState(() {
      final index = _products.indexWhere((p) => p['id'] == productId);
      if (index != -1) _products[index]['is_favorite'] = newStatus;
      });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Продукты'),
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.search), text: 'Поиск'),
            Tab(icon: Icon(Icons.favorite), text: 'Избранное'),
          ]),
        ),
        body: TabBarView(children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Поиск...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  suffixIcon: _searchQuery.isNotEmpty 
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                        _BD();
                      })
                    : null,
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
                onSubmitted: (_) => _BD(),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    items: _categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() {
                      _selectedCategory = v!;
                      _BD();
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_products.isEmpty) const Center(child: Text('Нет продуктов'))
              else ListView.builder(
                physics: const NeverScrollableScrollPhysics(),//прокрутка
                shrinkWrap: true,
                itemCount: _products.length,
                itemBuilder: (context, index) => _productItem(_products[index]),
              ),
            ]),
          ),
          _buildFavoritesTab(),
        ]),
      ),
    );
  }

  Widget _productItem(Map<String, dynamic> product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(child: Text(product['name'][0])),
        title: Text(product['name']),
        subtitle: Text('${product['calories']} ккал ${product['category']}'),
        trailing: IconButton(
          icon: Icon(product['is_favorite'] == true ? Icons.favorite : Icons.favorite_border, color: Colors.blue),
          onPressed: () => _toggleFavorite(product),
        ),
        onTap: () => _showDetails(product),
      ),
    );
  }

  Widget _buildFavoritesTab() {
    final favs = _products.where((p) => p['is_favorite'] == true).toList();
    if (favs.isEmpty) return const Center(child: Text('Нет избранного'));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: favs.length,
      itemBuilder: (context, index) => Card(
        child: ListTile(
          leading: const Icon(Icons.favorite, color: Colors.blue),
          title: Text(favs[index]['name']),
          subtitle: Text('${favs[index]['calories']} ккал'),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.blue),
            onPressed: () => _toggleFavorite(favs[index]),
          ),
          onTap: () => _showDetails(favs[index]),
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product['name']),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Категория: ${product['category']}'),
              const SizedBox(height: 16),
              const Text('Пищевая ценность (100г):', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _nutritionItem('${product['calories']}', 'Ккал'),
                  _nutritionItem('${product['protein']?.toStringAsFixed(1) ?? 0}', 'Белки'),
                  _nutritionItem('${product['fat']?.toStringAsFixed(1) ?? 0}', 'Жиры'),
                  _nutritionItem('${product['carbs']?.toStringAsFixed(1) ?? 0}', 'Углеводы'),
                ],
              ),
              if (product['benefits'] != null) ...[
                const SizedBox(height: 16),
                const Text('Польза:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(product['benefits']!),
              ],
              if (product['contraindications'] != null) ...[
                const SizedBox(height: 16),
                const Text('Противопоказания:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(product['contraindications']!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Закрыть'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _nutritionItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}