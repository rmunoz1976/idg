// Importaciones organizadas por tipo (paquetes de Flutter primero, luego paquetes internos)
import 'dart:async';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/searchs_products/searchs_products_model.dart';
import 'package:app/presentation/searchs_products/searchs_products_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';

// 2. CONSTANTES
final _textStrings = const SearchProductsStrings();

/// Página de búsqueda de productos con funcionalidad de búsqueda en tiempo real
class SearchProductsPage extends StatefulWidget {
  const SearchProductsPage({super.key});

  @override
  State<SearchProductsPage> createState() => _SearchProductsPageState();
}

class _SearchProductsPageState extends State<SearchProductsPage> {
  // Servicio para obtener los productos
  final SearchProductsService _searchProductsService = SearchProductsService();

  final TextEditingController _searchProductsController = TextEditingController();

  // Lista de productos encontrados
  List<SearchProductsModel> _products = [];

  // Estado para indicar cuando se está realizando una búsqueda
  bool _isSearchingProducts = false;

  // Mensaje de error para el campo de búsqueda
  String? _productsNameError;

  // Timer para el debounce de la búsqueda
  Timer? _debounce;

  @override
  void dispose() {
    // Limpieza de recursos al destruir el widget
    _searchProductsController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_textStrings.productsSearchTitle)),
      body: Padding(padding: const EdgeInsets.all(16.0), child: _buildSearchProducts()),
    );
  }

  /// Construye la interfaz de búsqueda de productos
  Widget _buildSearchProducts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Campo de texto para la búsqueda
        TextField(
          controller: _searchProductsController,
          decoration: InputDecoration(
            labelText: _textStrings.productsSearchLabel,
            hintText: _textStrings.productsSearchHintText,
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
            errorText: _productsNameError,
          ),
          onChanged: (query) {
            // Solo busca si la consulta tiene al menos 3 caracteres
            if (query.length >= 3) {
              _onSearchProductsChanged(query);
            } else {
              setState(() {
                _products = [];
              });
            }
          },
        ),
        const SizedBox(height: 16.0),

        // Muestra el indicador de carga durante la búsqueda
        if (_isSearchingProducts)
          const Center(child: CircularProgressIndicator())
        // Muestra la lista de resultados si hay productos
        else if (_products.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return Card(
                  color: Colors.grey[900],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                  child: ListTile(
                    title: Text(product.productSpecificationDescription, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onTap: () {
                      // Retorna el producto seleccionado al cerrar la página
                      Navigator.pop(context, product);
                    },
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  /// Maneja el cambio en el texto de búsqueda con debounce
  void _onSearchProductsChanged(String query) {
    // Cancela el timer anterior si existe
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    // Limpia los resultados si la consulta está vacía
    if (query.isEmpty) {
      setState(() => _products = []);
      return;
    }

    // Configura un nuevo timer para el debounce
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      // Verifica si el widget todavía está montado
      if (!mounted) return;

      setState(() => _isSearchingProducts = true);

      try {
        // Realiza la búsqueda de productos
        List<SearchProductsModel> products = await _searchProductsService.fetchSearchProductsHome('', query);

        if (!mounted) return;

        // Actualiza el estado con los resultados
        setState(() {
          _products = products;
          _isSearchingProducts = false;
        });
      } catch (e) {
        // Registra el error en el logger
        Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
        if (!mounted) return;
        setState(() => _isSearchingProducts = false);
      }
    });
  }
}
