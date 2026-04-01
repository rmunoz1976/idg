// 1. Importaciones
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
import 'material_types_model.dart';
import 'material_types_service.dart';

// 2. CONSTANTES
final _textStrings = const MaterialTypesStrings();

// 5. Widget Principal
/// Página para gestionar tipos de materiales, permite crear, editar, eliminar y buscar.
class MaterialTypesPage extends StatefulWidget {
  const MaterialTypesPage({super.key});

  @override
  State<MaterialTypesPage> createState() => _MaterialTypesPageState();
}

// 6. Estado del Widget
class _MaterialTypesPageState extends State<MaterialTypesPage> {
  // 8. Variables
  final MaterialTypesService _service = MaterialTypesService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  String? _codeError;
  String? _descriptionError;
  MaterialTypesModel? _editingMaterialTypes;
  List<MaterialTypesModel> _materialTypes = [];
  List<MaterialTypesModel> _filteredMaterialTypes = [];
  bool _isLoading = true;
  bool _isSaving = false;

  // 9. Métodos de ciclo de vida
  @override
  void initState() {
    super.initState();
    _loadMaterialTypes();
    _searchController.addListener(_filterMaterialTypes);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // 14. Métodos de construcción de UI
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterMaterialTypes),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildMaterialTypesList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo de entrada para el código del tipo de material.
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

  /// Construye el campo de entrada para la descripción del tipo de material.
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

  /// Construye los botones de acción (Guardar/Actualizar y Limpiar).
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingMaterialTypes != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveMaterialType,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Muestra el contador de resultados encontrados.
  Widget _buildCounter() {
    return ResultsCounter(count: _filteredMaterialTypes.length, resultsText: _textStrings.results);
  }

  /// Construye la lista de tipos de materiales.
  Widget _buildMaterialTypesList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredMaterialTypes.isEmpty) {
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
          itemCount: _filteredMaterialTypes.length,
          itemBuilder: (context, index) {
            final materialType = _filteredMaterialTypes[index];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(materialType.description, style: const TextStyle(fontSize: 16)),
                subtitle: Text('${_textStrings.code}: ${materialType.code}', style: const TextStyle(fontSize: 14)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editMaterialType(materialType)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: materialType.id != null ? () => _deleteMaterialType(materialType.id!) : null,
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

  // 12. Métodos de validación
  /// Valida el campo de código.
  void _validateCode(String value) {
    setState(() {
      _codeError = FormValidators.validateOkRequired(value, _textStrings.codeRequired, minLength: 1, maxLength: 4);
    });
  }

  /// Valida el campo de descripción.
  void _validateDescription(String value) {
    setState(() {
      _descriptionError = FormValidators.validateOkRequired(value, _textStrings.descriptionRequired, minLength: 1, maxLength: 64);
    });
  }

  /// Verifica si el formulario es válido.
  bool get _isFormValid {
    return _codeError == null && _descriptionError == null && _codeController.text.isNotEmpty && _descriptionController.text.isNotEmpty;
  }

  // 13. Métodos auxiliares
  /// Limpia el formulario y restablece el estado de edición.
  void _clearForm() {
    setState(() {
      _editingMaterialTypes = null;
      _codeController.clear();
      _descriptionController.clear();
      _codeError = null;
      _descriptionError = null;
    });
  }

  /// Prepara el formulario para editar un tipo de material existente.
  void _editMaterialType(MaterialTypesModel materialType) {
    setState(() {
      _editingMaterialTypes = materialType;
      _codeController.text = materialType.code;
      _descriptionController.text = materialType.description;
    });
    Scrollable.ensureVisible(context);
  }

  /// Filtra la lista de tipos de materiales según el texto de búsqueda.
  void _filterMaterialTypes() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMaterialTypes =
          _materialTypes.where((element) {
            return element.code.toLowerCase().contains(query) || element.description.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 10. Métodos de carga de datos
  /// Carga la lista de tipos de materiales desde el servicio.
  Future<void> _loadMaterialTypes() async {
    try {
      setState(() => _isLoading = true);
      final materialTypes = await _service.fetchMaterialTypes(0);
      setState(() {
        _materialTypes = materialTypes;
        _filteredMaterialTypes = List.from(_materialTypes);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  // 11. Manejo de eventos
  /// Guarda o actualiza un tipo de material.
  Future<void> _saveMaterialType() async {
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final materialType = MaterialTypesModel(
        id: _editingMaterialTypes?.id,
        code: _codeController.text,
        description: _descriptionController.text,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response = await (_editingMaterialTypes == null ? _service.createMaterialType(materialType) : _service.updateMaterialType(materialType));

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadMaterialTypes();
        _clearForm();
        MessageHelper.showSuccess(_textStrings.success, _editingMaterialTypes == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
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

  /// Elimina un tipo de material después de confirmación.
  Future<void> _deleteMaterialType(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteMaterialType(id);
      if (response.statusCode == 200) {
        _loadMaterialTypes();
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
