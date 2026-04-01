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
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/services/storage_service.dart';
import 'brands_model.dart';
import 'brands_service.dart';

// 2. CONSTANTES
final _textStrings = const BrandsStrings();

/// Página principal para la gestión de marcas.
/// Permite crear, editar, eliminar y buscar marcas.
class BrandsPage extends StatefulWidget {
  const BrandsPage({super.key});

  @override
  State<BrandsPage> createState() => _BrandsPageState();
}

// 3. ESTADO DEL WIDGET
class _BrandsPageState extends State<BrandsPage> {
  // 4. CONTROLADORES
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // 5. VARIABLES
  final BrandsService _service = BrandsService();
  String? _codeError;
  String? _descriptionError;
  BrandsModel? _editingBrands;
  List<BrandsModel> _brands = [];
  List<BrandsModel> _filteredBrands = [];
  bool _isLoading = true;
  bool _isSaving = false;

  // 6. MÉTODOS DE CICLO DE VIDA
  @override
  void initState() {
    super.initState();
    _loadBrands();
    _searchController.addListener(_filterBrands);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // 7. MÉTODOS DE CARGA DE DATOS
  Future<void> _loadBrands() async {
    try {
      setState(() => _isLoading = true);
      final brands = await _service.fetchBrands();
      setState(() {
        _brands = brands;
        _filteredBrands = List.from(_brands);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  // 8. MANEJO DE EVENTOS
  Future<void> _saveBrand() async {
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final brand = BrandsModel(
        id: _editingBrands?.id,
        code: _codeController.text,
        description: _descriptionController.text,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response = _editingBrands == null ? await _service.createBrand(brand) : await _service.updateBrand(brand);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadBrands();
        _clearForm();
        MessageHelper.showSuccess(_textStrings.success, _editingBrands == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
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

  Future<void> _deleteBrand(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteBrand(id);
      if (response.statusCode == 200) {
        _loadBrands();
        MessageHelper.showSuccess(_textStrings.success, _textStrings.deletedSuccess);
      } else {
        throw Exception('${_textStrings.deletedError} ${response.statusCode}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorDeleting, e.toString());
    }
  }

  // 9. MÉTODOS DE VALIDACIÓN
  void _validateCode(String value) {
    setState(() {
      _codeError = FormValidators.validateOkRequired(value, _textStrings.codeRequired, minLength: 1, maxLength: 4);
    });
  }

  void _validateDescription(String value) {
    setState(() {
      _descriptionError = FormValidators.validateOkRequired(value, _textStrings.descriptionRequired, minLength: 1, maxLength: 32);
    });
  }

  bool get _isFormValid {
    return _codeError == null && _descriptionError == null && _codeController.text.isNotEmpty && _descriptionController.text.isNotEmpty;
  }

  // 10. MÉTODOS AUXILIARES
  void _clearForm() {
    setState(() {
      _editingBrands = null;
      _codeController.clear();
      _descriptionController.clear();
      _codeError = null;
      _descriptionError = null;
    });
  }

  void _editBrand(BrandsModel brand) {
    setState(() {
      _editingBrands = brand;
      _codeController.text = brand.code;
      _descriptionController.text = brand.description;
    });
    Scrollable.ensureVisible(context);
  }

  void _filterBrands() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBrands =
          _brands.where((element) {
            return element.code.toLowerCase().contains(query) || element.description.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 11. MÉTODOS DE CONSTRUCCIÓN DE UI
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterBrands),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildBrandsList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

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

  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingBrands != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveBrand,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  Widget _buildCounter() {
    return ResultsCounter(count: _filteredBrands.length, resultsText: _textStrings.results);
  }

  Widget _buildBrandsList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredBrands.isEmpty) {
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
          itemCount: _filteredBrands.length,
          itemBuilder: (context, index) {
            final brand = _filteredBrands[index];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(brand.description, style: const TextStyle(fontSize: 16)),
                subtitle: Text('${_textStrings.code}: ${brand.code}', style: const TextStyle(fontSize: 14)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editBrand(brand)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: brand.id != null ? () => _deleteBrand(brand.id!) : null,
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
}
