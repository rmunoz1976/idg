// 1. IMPORTACIONES
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
import 'package:app/bases/widget/counter_fields.dart';
import 'package:app/bases/widget/delete_confirmation_dialog.dart';
import 'package:app/bases/widget/message_helper.dart';
import 'package:app/bases/widget/search_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/options/product_categories/product_categories_model.dart';
import 'package:app/presentation/options/product_categories/product_categories_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/services/storage_service.dart';

// 2. CONSTANTES
final _textStrings = const ProductsStrings();

/// Página para gestionar las categorías de productos.
/// Permite crear, editar, eliminar y buscar categorías.
// 2. WIDGET PRINCIPAL
class ProductCategoriesPage extends StatefulWidget {
  const ProductCategoriesPage({super.key});

  @override
  State<ProductCategoriesPage> createState() => _ProductCategoriesPageState();
}

// 3. ESTADO DEL WIDGET
class _ProductCategoriesPageState extends State<ProductCategoriesPage> {
  // 4. SERVICIOS/LLAMADAS API
  final ProductCategoriesService _service = ProductCategoriesService();

  // 5. CONTROLADORES
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // 6. VARIABLES
  String? _codeError;
  String? _descriptionError;
  ProductCategoriesModel? _editingProductCategories;
  List<ProductCategoriesModel> _productCategoriesList = [];
  List<ProductCategoriesModel> _filteredProductCategories = [];
  bool _isLoading = true;
  bool _isSaving = false;

  // 7. MÉTODOS DE CICLO DE VIDA
  @override
  void initState() {
    super.initState();
    _loadProductCategories();
    _searchController.addListener(_filterProductCategories);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // 8. MÉTODOS DE CONSTRUCCIÓN DE UI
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterProductCategories),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildProductCategoriesList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo de texto para el código de categoría.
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

  /// Construye el campo de texto para la descripción de categoría.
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

  /// Construye los botones de acción (Guardar, Limpiar).
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingProductCategories != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveProductCategories,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados.
  Widget _buildCounter() {
    return ResultsCounter(count: _filteredProductCategories.length, resultsText: _textStrings.results);
  }

  /// Construye la lista de categorías de productos.
  Widget _buildProductCategoriesList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredProductCategories.isEmpty) {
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
          itemCount: _filteredProductCategories.length,
          itemBuilder: (context, index) {
            final productCategory = _filteredProductCategories[index];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(productCategory.description, style: const TextStyle(fontSize: 16)),
                subtitle: Text('${_textStrings.code}: ${productCategory.code}', style: const TextStyle(fontSize: 14)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editProductCategories(productCategory)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: productCategory.id != null ? () => _deleteProductCategories(productCategory.id!) : null,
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

  // 9. MÉTODOS DE VALIDACIÓN
  /// Valida el campo de código.
  void _validateCode(String value) {
    setState(() {
      _codeError = FormValidators.validateOkRequired(value, _textStrings.codeRequired, minLength: 1, maxLength: 8);
    });
  }

  /// Valida el campo de descripción.
  void _validateDescription(String value) {
    setState(() {
      _descriptionError = FormValidators.validateOkRequired(value, _textStrings.descriptionRequired, minLength: 1, maxLength: 32);
    });
  }

  // 10. MÉTODOS AUXILIARES
  /// Verifica si el formulario es válido.
  bool get _isFormValid {
    return _codeError == null && _descriptionError == null && _codeController.text.isNotEmpty && _descriptionController.text.isNotEmpty;
  }

  /// Limpia el formulario.
  void _clearForm() {
    setState(() {
      _editingProductCategories = null;
      _codeController.clear();
      _descriptionController.clear();
      _codeError = null;
      _descriptionError = null;
    });
  }

  /// Prepara el formulario para editar una categoría existente.
  void _editProductCategories(ProductCategoriesModel productCategories) {
    setState(() {
      _editingProductCategories = productCategories;
      _codeController.text = productCategories.code;
      _descriptionController.text = productCategories.description;
    });
    Scrollable.ensureVisible(context);
  }

  /// Filtra las categorías según el texto de búsqueda.
  void _filterProductCategories() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProductCategories =
          _productCategoriesList
              .where((element) => element.code.toLowerCase().contains(query) || element.description.toLowerCase().contains(query))
              .toList();
    });
  }

  // 11. MÉTODOS DE CARGA DE DATOS
  /// Carga las categorías de productos desde el servicio.
  Future<void> _loadProductCategories() async {
    try {
      setState(() => _isLoading = true);
      final productCategories = await _service.fetchProductCategories();
      setState(() {
        _productCategoriesList = productCategories;
        _filteredProductCategories = List.from(_productCategoriesList);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  // 12. MANEJO DE EVENTOS
  /// Guarda una nueva categoría o actualiza una existente.
  Future<void> _saveProductCategories() async {
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final productCategories = ProductCategoriesModel(
        id: _editingProductCategories?.id,
        code: _codeController.text,
        description: _descriptionController.text,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response =
          _editingProductCategories == null
              ? await _service.createProductCategories(productCategories)
              : await _service.updateProductCategories(productCategories);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadProductCategories();
        _clearForm();
        MessageHelper.showSuccess(
          _textStrings.success,
          _editingProductCategories == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess,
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

  /// Elimina una categoría existente.
  Future<void> _deleteProductCategories(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteProductCategories(id);
      if (response.statusCode == 200) {
        _loadProductCategories();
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
