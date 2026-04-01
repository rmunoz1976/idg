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
import 'package:app/presentation/options/product_categories/product_categories_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/services/storage_service.dart';
import 'product_subcategories_model.dart';
import 'product_subcategories_service.dart';

// 2. CONSTANTES
final _textStrings = const ProductSubcategoriesStrings();

/// Modelo que representa las categorías de productos
class ProductCategories {
  final int id;
  final String codigo;
  final String descripcion;

  ProductCategories({required this.id, required this.codigo, required this.descripcion});

  /// Constructor para crear una instancia desde JSON
  factory ProductCategories.fromJson(Map<String, dynamic> json) {
    return ProductCategories(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion']);
  }
}

// 2. WIDGET PRINCIPAL

/// Página para gestionar subcategorías de productos
class ProductSubcategoriesPage extends StatefulWidget {
  const ProductSubcategoriesPage({super.key});

  @override
  State<ProductSubcategoriesPage> createState() => _ProductSubcategoriesPageState();
}

// 3. ESTADO DEL WIDGET

/// Estado de la página de subcategorías de productos
class _ProductSubcategoriesPageState extends State<ProductSubcategoriesPage> {
  // 4. SERVICIOS Y CONTROLADORES
  final ProductSubcategoriesService _service = ProductSubcategoriesService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // 5.VARIABLES

  // Estados de validación
  String? _codeError; //rmunoz
  String? _descriptionError;
  String? _productCategoriesError;

  // Datos y estado
  ProductSubcategoriesModel? _editingProductSubCategories;
  List<ProductSubcategoriesModel> _productSubcategories = [];
  List<ProductSubcategoriesModel> _filteredProductSubcategories = [];
  bool _isLoading = true;
  bool _isSaving = false;

  // Categorías relacionadas
  int? _selectedProductCategoriesId;
  String? _selectedProductCategories;
  List<String> _productCategories = [];
  List<ProductCategories> _productCategoriesList = [];
  bool _isLoadingProductCategories = true;

  // 6. MÉTODOS DE CICLO DE VIDA

  @override
  void initState() {
    super.initState();
    _loadProductSubcategories(0);
    _loadProductCategoriesList();
    _searchController.addListener(_filterProductSubcategories);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterProductSubcategories),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildIdProductSubCategoriesDropdown(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildProductSubcategoriesList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo para ingresar el código de la subcategoría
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

  /// Construye el campo para ingresar la descripción de la subcategoría
  Widget _buildDescriptionField() {
    return CustomTextField(
      controller: _descriptionController,
      label: _textStrings.description,
      icon: Icons.description,
      errorText: _descriptionError,
      onChanged: _validateDescription,
      maxLength: 128,
    );
  }

  /// Construye el dropdown para seleccionar la categoría padre
  Widget _buildIdProductSubCategoriesDropdown() {
    if (_isLoadingProductCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_productCategories.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(border: Border.all(color: AppConst.primaryLightGreen), borderRadius: BorderRadius.circular(10.0)),
            child: Row(
              children: [
                Icon(Icons.group_work, size: 24, color: AppConst.primaryLightGreen),
                const SizedBox(width: 12),
                Expanded(child: Text(_textStrings.noProductCategoriesAvailable, style: const TextStyle(color: Colors.grey))),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.idProductCategories,
      items: _productCategories,
      value: _selectedProductCategories,
      errorText: _productCategoriesError,
      onChanged: (value) {
        setState(() {
          _selectedProductCategories = value;
          final parts = value?.split(' [');
          final desc = parts?.first.trim();

          final matched = _productCategoriesList.firstWhere(
            (type) => type.descripcion == desc,
            orElse: () => ProductCategories(id: 0, codigo: '', descripcion: ''),
          );

          _selectedProductCategoriesId = matched.id;
        });
        _validateIdProductCategories(_selectedProductCategoriesId ?? 0);
      },
      prefixIcon: Icons.group_work,
      iconSize: 24,
    );
  }

  /// Construye los botones de acción (guardar, limpiar)
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingProductSubCategories != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveProductSubcategory,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados
  Widget _buildCounter() {
    return ResultsCounter(count: _filteredProductSubcategories.length, resultsText: _textStrings.results);
  }

  /// Construye la lista de subcategorías
  Widget _buildProductSubcategoriesList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredProductSubcategories.isEmpty) {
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
          itemCount: _filteredProductSubcategories.length,
          itemBuilder: (context, index) {
            final productSubcategory = _filteredProductSubcategories[index];

            // Obtiene la descripción de la categoría padre
            String selectedProductCategoriesSearch = '';
            final productCategories = _productCategoriesList.firstWhere(
              (type) => type.id == productSubcategory.idProductCategories,
              orElse: () => ProductCategories(id: 0, codigo: '', descripcion: ''),
            );
            selectedProductCategoriesSearch = productCategories.descripcion;

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(productSubcategory.description, style: const TextStyle(fontSize: 16)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${_textStrings.code}: ${productSubcategory.code}', style: const TextStyle(fontSize: 14)),
                    Text('${_textStrings.idProductCategories}: $selectedProductCategoriesSearch', style: const TextStyle(fontSize: 14)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue, size: 25),
                      onPressed: () => _editProductSubcategory(productSubcategory),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: productSubcategory.id != null ? () => _deleteProductSubcategory(productSubcategory.id!) : null,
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

  /// Valida el campo de descripción
  void _validateDescription(String value) {
    setState(() {
      _descriptionError = FormValidators.validateOkRequired(value, _textStrings.descriptionRequired, minLength: 1, maxLength: 32);
    });
  }

  /// Valida la selección de categoría padre
  void _validateIdProductCategories(int? value) {
    setState(() {
      _productCategoriesError = (value == null || value == 0) ? _textStrings.idProductCategoriesRequired : null;
    });
  }

  /// Verifica si el formulario es válido
  bool get _isFormValid {
    return _codeError == null &&
        _descriptionError == null &&
        _productCategoriesError == null &&
        _codeController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _selectedProductCategoriesId != null &&
        _selectedProductCategoriesId != 0;
  }

  // 9. MÉTODOS AUXILIARES

  /// Limpia el formulario
  void _clearForm() {
    setState(() {
      _editingProductSubCategories = null;
      _codeController.clear();
      _descriptionController.clear();
      _selectedProductCategories = null;
      _selectedProductCategoriesId = null;
      _codeError = null;
      _descriptionError = null;
    });
  }

  /// Prepara el formulario para editar una subcategoría existente
  void _editProductSubcategory(ProductSubcategoriesModel productSubcategory) {
    setState(() {
      _editingProductSubCategories = productSubcategory;
      _codeController.text = productSubcategory.code;
      _descriptionController.text = productSubcategory.description;
      final productCategories = _productCategoriesList.firstWhere(
        (type) => type.id == productSubcategory.idProductCategories,
        orElse: () => ProductCategories(id: 0, codigo: '', descripcion: ''),
      );
      _selectedProductCategoriesId = productCategories.id;
      _selectedProductCategories = '${productCategories.descripcion} [${productCategories.codigo}]';
    });
    Scrollable.ensureVisible(context);
  }

  /// Filtra las subcategorías según el texto de búsqueda
  void _filterProductSubcategories() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProductSubcategories =
          _productSubcategories.where((element) {
            return element.code.toLowerCase().contains(query) || element.description.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 10. MÉTODOS DE CARGA DE DATOS

  /// Carga la lista de categorías padre disponibles
  Future<void> _loadProductCategoriesList() async {
    try {
      setState(() => _isLoadingProductCategories = true);

      final productCategories = await ProductCategoriesService().fetchProductCategories();
      setState(() {
        _productCategoriesList =
            productCategories.map((e) {
              return ProductCategories(id: e.id ?? 0, codigo: e.code, descripcion: e.description);
            }).toList();

        _productCategories =
            _productCategoriesList.map((type) {
              return '${type.descripcion} [${type.codigo}]';
            }).toList();

        _isLoadingProductCategories = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingProductCategories = false);
      MessageHelper.showError(_textStrings.fetchProductCategoriesFailed, e.toString());
    }
  }

  /// Carga la lista de subcategorías
  Future<void> _loadProductSubcategories(int idProductCategories) async {
    try {
      setState(() => _isLoading = true);
      final productSubcategories = await _service.fetchProductSubcategories(idProductCategories);
      setState(() {
        _productSubcategories = productSubcategories;
        _filteredProductSubcategories = List.from(_productSubcategories);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  // 11. MÉTODOS DE MANEJO DE EVENTOS

  /// Guarda o actualiza una subcategoría
  Future<void> _saveProductSubcategory() async {
    _validateCode(_codeController.text);
    _validateDescription(_descriptionController.text);
    _validateIdProductCategories(_selectedProductCategoriesId!);

    if (!_isFormValid) return;

    setState(() => _isSaving = true);

    try {
      final productSubcategory = ProductSubcategoriesModel(
        id: _editingProductSubCategories?.id,
        code: _codeController.text,
        description: _descriptionController.text,
        idProductCategories: _selectedProductCategoriesId ?? 0,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response =
          _editingProductSubCategories == null
              ? await _service.createProductSubcategory(productSubcategory)
              : await _service.updateProductSubcategory(productSubcategory);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadProductSubcategories(0);
        _clearForm();
        MessageHelper.showSuccess(
          _textStrings.success,
          _editingProductSubCategories == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess,
        );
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

  /// Elimina una subcategoría
  Future<void> _deleteProductSubcategory(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteProductSubcategory(id);
      if (response.statusCode == 200) {
        _loadProductSubcategories(0);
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
