// 1. IMPORTACIONES
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
import 'package:app/bases/widget/counter_fields.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
import 'package:app/bases/widget/delete_confirmation_dialog.dart';
import 'package:app/bases/widget/message_helper.dart';
import 'package:app/bases/widget/search_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/options/product_subcategories/product_subcategories_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/services/storage_service.dart';
import 'products_model.dart';
import 'products_service.dart';

// 2. CONSTANTES
final _textStrings = const ProductsStrings();

/// Modelo para representar las subcategorías de productos
class ProductSubCategories {
  final int id;
  final String codigo;
  final String descripcion;

  ProductSubCategories({required this.id, required this.codigo, required this.descripcion});

  /// Constructor para crear una instancia desde un mapa JSON
  factory ProductSubCategories.fromJson(Map<String, dynamic> json) {
    return ProductSubCategories(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion']);
  }
}

// 2. WIDGET PRINCIPAL

/// Página principal para la gestión de productos
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

// 3. ESTADO DEL WIDGET

/// Estado de la página de productos que maneja la lógica y la interfaz de usuario
class _ProductsPageState extends State<ProductsPage> {
  // 4. SERVICIOS Y CONTROLADORES
  final ProductsService _service = ProductsService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _nombreCortoController = TextEditingController();
  final TextEditingController _nombreLargoController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // 5. VARIABLES DE ESTADO
  String? _codeError;
  String? _nombreCortoError;
  String? _nombreLargoError;
  String? _descriptionError;
  ProductsModel? _editingProducts;
  List<ProductsModel> _products = [];
  List<ProductsModel> _filteredProducts = [];
  bool _isLoading = true;
  bool _isSaving = false;
  int? _selectedProductSubCategoriesId;
  String? _selectedProductSubCategories;
  List<String> _productSubCategories = [];
  List<ProductSubCategories> _productSubCategoriesList = [];
  bool _isLoadingProductSubCategories = true;

  // 6. MÉTODOS DE CICLO DE VIDA

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadProductSubCategoriesList();
    _searchController.addListener(_filterProducts);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nombreCortoController.dispose();
    _nombreLargoController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // 7. MÉTODOS DE CONSTRUCCIÓN DE UI

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      child: BaseFormPage(
        title: _textStrings.pageName,
        centerForm: false,
        form: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 0),
                  FormContainer(
                    centered: false,
                    children: [
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterProducts),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildNombreCortoField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildNombreLargoField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildIdProductSubCategoriesDropdown(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildProductsList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo de entrada para el código del producto
  Widget _buildCodeField() {
    return CustomTextField(
      controller: _codeController,
      label: _textStrings.code,
      icon: Icons.code,
      errorText: _codeError,
      onChanged: _validateCode,
      maxLength: 16,
    );
  }

  /// Construye el campo de entrada para el nombre corto del producto
  Widget _buildNombreCortoField() {
    return CustomTextField(
      controller: _nombreCortoController,
      label: _textStrings.nombreCorto,
      icon: Icons.description,
      errorText: _nombreCortoError,
      onChanged: _validateNombreCorto,
      maxLength: 64,
    );
  }

  /// Construye el campo de entrada para el nombre largo del producto
  Widget _buildNombreLargoField() {
    return CustomTextField(
      controller: _nombreLargoController,
      label: _textStrings.nombreLargo,
      icon: Icons.notes,
      errorText: _nombreLargoError,
      onChanged: _validateNombreLargo,
      maxLength: 128,
    );
  }

  /// Construye el dropdown para seleccionar subcategorías de productos
  Widget _buildIdProductSubCategoriesDropdown() {
    if (_isLoadingProductSubCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_productSubCategories.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(border: Border.all(color: AppConst.primaryLightGreen), borderRadius: BorderRadius.circular(10.0)),
            child: Row(
              children: [
                Icon(Icons.widgets, size: 24, color: AppConst.primaryLightGreen),
                const SizedBox(width: 12),
                Expanded(child: Text(_textStrings.noProductSubCategoriesAvailable, style: const TextStyle(color: Colors.grey))),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.idProductSubCategories,
      items: _productSubCategories,
      value: _selectedProductSubCategories,
      errorText: _descriptionError,
      onChanged: (value) {
        setState(() {
          _selectedProductSubCategories = value;
          final parts = value?.split(' [');
          final desc = parts?.first.trim();

          final matched = _productSubCategoriesList.firstWhere(
            (type) => type.descripcion == desc,
            orElse: () => ProductSubCategories(id: 0, codigo: '', descripcion: ''),
          );

          _selectedProductSubCategoriesId = matched.id;
        });
        _validateIdProductoSubCategories(_selectedProductSubCategoriesId ?? 0);
      },
      prefixIcon: Icons.widgets,
      iconSize: 24,
    );
  }

  /// Construye los botones de acción (guardar, limpiar)
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingProducts != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveProduct,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados
  Widget _buildCounter() {
    return ResultsCounter(count: _filteredProducts.length, resultsText: _textStrings.results);
  }

  /// Construye la lista de productos
  Widget _buildProductsList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredProducts.isEmpty) {
      return Center(
        child: Text(_searchController.text.isEmpty ? _textStrings.noListAvailable : _textStrings.noResults, style: const TextStyle(fontSize: 16)),
      );
    }

    return Container(
      height: containerHeight,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.grey[100]),
      margin: const EdgeInsets.only(bottom: 20),
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _scrollController,
          itemCount: _filteredProducts.length,
          itemBuilder: (context, index) {
            final product = _filteredProducts[index];

            // Búsqueda de la subcategoría asociada
            String selectedProductSubCategoriesSearch = '';
            final productSubCategories = _productSubCategoriesList.firstWhere(
              (type) => type.id == product.idProductSubCategories,
              orElse: () => ProductSubCategories(id: 0, codigo: '', descripcion: ''),
            );
            selectedProductSubCategoriesSearch = productSubCategories.descripcion;

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(product.nameShort, style: const TextStyle(fontSize: 16)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${_textStrings.code}: ${product.code}', style: const TextStyle(fontSize: 14)),
                    Text('${_textStrings.idProductSubCategories}: $selectedProductSubCategoriesSearch', style: const TextStyle(fontSize: 14)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editProduct(product)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: product.id != null ? () => _deleteProduct(product.id!) : null,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // 8. MÉTODOS DE VALIDACIÓN

  /// Valida el campo de código
  void _validateCode(String value) {
    setState(() {
      _codeError = FormValidators.validateOkRequired(value, _textStrings.codeRequired, minLength: 1, maxLength: 8);
    });
  }

  /// Valida el campo de nombre corto
  void _validateNombreCorto(String value) {
    setState(() {
      _nombreCortoError = FormValidators.validateOkRequired(value, _textStrings.nameShortRequired, minLength: 1, maxLength: 32);
    });
  }

  /// Valida el campo de nombre largo
  void _validateNombreLargo(String value) {
    setState(() {
      _nombreLargoError = FormValidators.validateOkRequired(value, _textStrings.nameLargeRequired, minLength: 1, maxLength: 64);
    });
  }

  /// Valida la selección de subcategoría de producto
  void _validateIdProductoSubCategories(int value) {
    setState(() {
      _descriptionError = value == 0 ? _textStrings.idProductSubCategoriesRequired : null;
    });
  }

  /// Verifica si el formulario es válido
  bool get _isFormValid {
    return _codeError == null &&
        _descriptionError == null &&
        _codeController.text.isNotEmpty &&
        _nombreCortoController.text.isNotEmpty &&
        _nombreLargoController.text.isNotEmpty;
  }

  // 9. MÉTODOS AUXILIARES

  /// Limpia el formulario y restablece los estados
  void _clearForm() {
    setState(() {
      _editingProducts = null;
      _codeController.clear();
      _nombreCortoController.clear();
      _nombreLargoController.clear();
      _selectedProductSubCategories = null;
      _selectedProductSubCategoriesId = null;
      _codeError = null;
      _descriptionError = null;
    });
  }

  /// Prepara el formulario para editar un producto existente
  void _editProduct(ProductsModel product) {
    setState(() {
      _editingProducts = product;
      _codeController.text = product.code;
      _nombreCortoController.text = product.nameShort;
      _nombreLargoController.text = product.nameLarge;

      final productSubCategories = _productSubCategoriesList.firstWhere(
        (type) => type.id == product.idProductSubCategories,
        orElse: () => ProductSubCategories(id: 0, codigo: '', descripcion: ''),
      );

      _selectedProductSubCategoriesId = productSubCategories.id;
      _selectedProductSubCategories = '${productSubCategories.descripcion} [${productSubCategories.codigo}]';
    });
    Scrollable.ensureVisible(context);
  }

  /// Filtra los productos según el texto de búsqueda
  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts =
          _products.where((element) {
            return element.code.toLowerCase().contains(query) ||
                element.nameShort.toLowerCase().contains(query) ||
                element.nameLarge.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 10. MÉTODOS DE CARGA DE DATOS

  /// Carga la lista de subcategorías de productos
  Future<void> _loadProductSubCategoriesList() async {
    try {
      setState(() => _isLoadingProductSubCategories = true);
      final productSubCategories = await ProductSubcategoriesService().fetchProductSubcategories(0);
      setState(() {
        _productSubCategoriesList =
            productSubCategories.map((e) {
              final type = ProductSubCategories(id: e.id ?? 0, codigo: e.code, descripcion: e.description);
              return type;
            }).toList();

        _productSubCategories =
            _productSubCategoriesList.map((type) {
              final displayText = '${type.descripcion} [${type.codigo}]';
              return displayText;
            }).toList();

        _isLoadingProductSubCategories = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingProductSubCategories = false);
      MessageHelper.showError(_textStrings.fetchProductSubcategoriesFailed, e.toString());
    }
  }

  /// Carga la lista de productos
  Future<void> _loadProducts() async {
    try {
      setState(() => _isLoading = true);
      final products = await _service.fetchProducts();

      setState(() {
        _products = products;
        _filteredProducts = List.from(_products);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  // 11. MÉTODOS DE EVENTOS

  /// Guarda un producto nuevo o actualiza uno existente
  Future<void> _saveProduct() async {
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final product = ProductsModel(
        id: _editingProducts?.id,
        code: _codeController.text,
        nameShort: _nombreCortoController.text,
        nameLarge: _nombreLargoController.text,
        idProductSubCategories: _selectedProductSubCategoriesId ?? 0,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response = _editingProducts == null ? await _service.createProduct(product) : await _service.updateProduct(product);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadProducts();
        _clearForm();
        MessageHelper.showSuccess(_textStrings.success, _editingProducts == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
      } else {
        final errorJson = jsonDecode(response.body);
        if (errorJson is Map<String, dynamic>) errorJson.remove('detail');
        final prettyError = JsonEncoder.withIndent('  ').convert(errorJson);
        throw Exception(prettyError);
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorSaving, e.toString());
    } finally {
      setState(() => _isSaving = false);
    }
  }

  /// Elimina un producto existente
  Future<void> _deleteProduct(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteProduct(id);
      if (response.statusCode == 200) {
        _loadProducts();
        MessageHelper.showSuccess(_textStrings.success, _textStrings.deletedSuccess);
      } else {
        throw Exception('${_textStrings.deletedError} ${response.statusCode}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorDeleting, e.toString());
    }
  }
}
