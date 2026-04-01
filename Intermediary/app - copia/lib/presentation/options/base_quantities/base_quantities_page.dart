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
import 'base_quantities_model.dart';
import 'base_quantities_service.dart';

// 2. CONSTANTES
final _textStrings = const BaseQuantitiesStrings();

/// Página para la gestión de cantidades base.
/// Permite crear, editar, eliminar y buscar cantidades base.
class BaseQuantitiesPage extends StatefulWidget {
  const BaseQuantitiesPage({super.key});

  @override
  State<BaseQuantitiesPage> createState() => _BaseQuantitiesPageState();
}

// 3. ESTADO DEL WIDGET
class _BaseQuantitiesPageState extends State<BaseQuantitiesPage> {
  // 5. SERVICIOS/API CALLS
  final BaseQuantitiesService _service = BaseQuantitiesService();

  // 7. CONTROLADORES
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionEsController = TextEditingController();
  final TextEditingController _descriptionEnController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // 8. VARIABLES
  String? _codeError;
  String? _descriptionEsError;
  String? _descriptionEnError;
  BaseQuantitiesModel? _editingBaseQuantities;
  List<BaseQuantitiesModel> _baseQuantitiesList = [];
  List<BaseQuantitiesModel> _filteredBaseQuantities = [];
  bool _isLoading = true;
  bool _isSaving = false;

  // 9. MÉTODOS DE CICLO DE VIDA
  @override
  void initState() {
    super.initState();
    _loadBaseQuantities();
    _searchController.addListener(_filterBaseQuantities);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionEsController.dispose();
    _descriptionEnController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // 14. MÉTODOS DE CONSTRUCCIÓN DE UI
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterBaseQuantities),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionEsField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionEnField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildBaseQuantitiesList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo de entrada para el código.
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

  /// Construye el campo de entrada para la descripción en español.
  Widget _buildDescriptionEsField() {
    return CustomTextField(
      controller: _descriptionEsController,
      label: _textStrings.descriptionEs,
      icon: Icons.description,
      errorText: _descriptionEsError,
      onChanged: _validateDescriptionEs,
      maxLength: 128,
    );
  }

  /// Construye el campo de entrada para la descripción en inglés.
  Widget _buildDescriptionEnField() {
    return CustomTextField(
      controller: _descriptionEnController,
      label: _textStrings.descriptionEn,
      icon: Icons.description,
      errorText: _descriptionEnError,
      onChanged: _validateDescriptionEn,
      maxLength: 128,
    );
  }

  /// Construye los botones de acción (limpiar, guardar/actualizar).
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingBaseQuantities != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveBaseQuantities,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados.
  Widget _buildCounter() {
    return ResultsCounter(count: _filteredBaseQuantities.length, resultsText: _textStrings.results);
  }

  /// Construye la lista de cantidades base.
  Widget _buildBaseQuantitiesList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredBaseQuantities.isEmpty) {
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
          itemCount: _filteredBaseQuantities.length,
          itemBuilder: (context, index) {
            final baseQuantity = _filteredBaseQuantities[index];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(baseQuantity.descriptionEs, style: const TextStyle(fontSize: 16)),
                subtitle: Text('${_textStrings.code}: ${baseQuantity.code}', style: const TextStyle(fontSize: 14)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editBaseQuantities(baseQuantity)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: baseQuantity.id != null ? () => _deleteBaseQuantities(baseQuantity.id!) : null,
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

  // 12. MÉTODOS DE VALIDACIÓN
  /// Valida el campo de código.
  void _validateCode(String value) {
    setState(() {
      _codeError = FormValidators.validateOkRequired(value, _textStrings.codeRequired, minLength: 1, maxLength: 4);
    });
  }

  /// Valida el campo de descripción en español.
  void _validateDescriptionEs(String value) {
    setState(() {
      _descriptionEsError = FormValidators.validateOkRequired(value, _textStrings.descriptionEsRequired, minLength: 1, maxLength: 32);
    });
  }

  /// Valida el campo de descripción en inglés.
  void _validateDescriptionEn(String value) {
    setState(() {
      _descriptionEnError = FormValidators.validateOkRequired(value, _textStrings.descriptionEnRequired, minLength: 1, maxLength: 32);
    });
  }

  /// Verifica si el formulario es válido.
  bool get _isFormValid {
    return _codeError == null && _descriptionEsError == null && _codeController.text.isNotEmpty && _descriptionEsController.text.isNotEmpty;
  }

  // 11. MANEJO DE EVENTOS
  /// Limpia el formulario.
  void _clearForm() {
    setState(() {
      _editingBaseQuantities = null;
      _codeController.clear();
      _descriptionEsController.clear();
      _codeError = null;
      _descriptionEsError = null;
    });
  }

  /// Prepara el formulario para editar una cantidad base existente.
  void _editBaseQuantities(BaseQuantitiesModel baseQuantity) {
    setState(() {
      _editingBaseQuantities = baseQuantity;
      _codeController.text = baseQuantity.code;
      _descriptionEsController.text = baseQuantity.descriptionEs;
      _descriptionEnController.text = baseQuantity.descriptionEn;
    });
    Scrollable.ensureVisible(context);
  }

  /// Filtra la lista de cantidades base según el texto de búsqueda.
  void _filterBaseQuantities() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBaseQuantities =
          _baseQuantitiesList.where((element) {
            return element.code.toLowerCase().contains(query) ||
                element.descriptionEs.toLowerCase().contains(query) ||
                element.descriptionEn.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 10. MÉTODOS DE CARGA DE DATOS
  /// Carga la lista de cantidades base desde el servicio.
  Future<void> _loadBaseQuantities() async {
    try {
      setState(() => _isLoading = true);
      final baseQuantities = await _service.fetchBaseQuantities();
      setState(() {
        _baseQuantitiesList = baseQuantities;
        _filteredBaseQuantities = List.from(_baseQuantitiesList);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  /// Guarda o actualiza una cantidad base.
  Future<void> _saveBaseQuantities() async {
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final baseQuantity = BaseQuantitiesModel(
        id: _editingBaseQuantities?.id,
        code: _codeController.text,
        descriptionEs: _descriptionEsController.text,
        descriptionEn: _descriptionEnController.text,
      );

      final response =
          _editingBaseQuantities == null ? await _service.createBaseQuantities(baseQuantity) : await _service.updateBaseQuantities(baseQuantity);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadBaseQuantities();
        _clearForm();
        MessageHelper.showSuccess(_textStrings.success, _editingBaseQuantities == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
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

  /// Elimina una cantidad base.
  Future<void> _deleteBaseQuantities(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteBaseQuantities(id);
      if (response.statusCode == 200) {
        _loadBaseQuantities();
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
