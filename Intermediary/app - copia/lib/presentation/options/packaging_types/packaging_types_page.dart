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
import 'package:app/presentation/options/material_types/material_types_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/services/storage_service.dart';
import 'packaging_types_model.dart';
import 'packaging_types_service.dart';

// 2. CONSTANTES
final _textStrings = const PackagingTypesStrings();

/// Modelo para representar un tipo de material
class MaterialType {
  final int id;
  final String codigo;
  final String descripcion;

  MaterialType({required this.id, required this.codigo, required this.descripcion});

  /// Constructor para crear un MaterialType desde un mapa JSON
  factory MaterialType.fromJson(Map<String, dynamic> json) {
    return MaterialType(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion']);
  }
}

// 2. WIDGET PRINCIPAL

/// Página para gestionar los tipos de embalaje
class PackagingTypesPage extends StatefulWidget {
  const PackagingTypesPage({super.key});

  @override
  State<PackagingTypesPage> createState() => _PackagingTypesPageState();
}

// 3. ESTADO DEL WIDGET

/// Estado de la página de tipos de embalaje
class _PackagingTypesPageState extends State<PackagingTypesPage> {
  // 4. SERVICIOS
  final PackagingTypesService _service = PackagingTypesService();

  // 5. CONTROLADORES
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // 6. VARIABLES
  String? _codeError;
  String? _descriptionError;
  String? _materialTypeError;
  PackagingTypesModel? _editingPackagingTypes;
  List<PackagingTypesModel> _packagingTypes = [];
  List<PackagingTypesModel> _filteredPackagingTypes = [];
  bool _isLoading = true;
  bool _isSaving = false;
  int? _selectedMaterialTypeId;
  String? _selectedMaterialType;
  List<String> _materialTypes = [];
  List<MaterialType> _materialTypeList = [];
  bool _isLoadingMaterialTypes = true;

  // 7. MÉTODOS DE CICLO DE VIDA

  @override
  void initState() {
    super.initState();
    _loadPackagingTypes(0);
    _loadMaterialTypesList();
    _searchController.addListener(_filterPackagingTypes);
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterPackagingTypes),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildIdMaterialTypeDropdown(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildPackagingTypesList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo de entrada para el código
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

  /// Construye el campo de entrada para la descripción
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

  /// Construye el dropdown para seleccionar el tipo de material
  Widget _buildIdMaterialTypeDropdown() {
    if (_isLoadingMaterialTypes) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_materialTypes.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(border: Border.all(color: AppConst.primaryLightGreen), borderRadius: BorderRadius.circular(10.0)),
            child: Row(
              children: [
                Icon(Icons.category, size: 24, color: AppConst.primaryLightGreen),
                const SizedBox(width: 12),
                Expanded(child: Text(_textStrings.noMaterialTypesAvailable, style: const TextStyle(color: Colors.grey))),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.materialType,
      items: _materialTypes,
      value: _selectedMaterialType,
      errorText: _materialTypeError,
      onChanged: (value) {
        setState(() {
          _selectedMaterialType = value;
          final parts = value?.split(' [');
          final desc = parts?.first.trim();
          final matched = _materialTypeList.firstWhere(
            (type) => type.descripcion == desc,
            orElse: () => MaterialType(id: 0, codigo: '', descripcion: ''),
          );
          _selectedMaterialTypeId = matched.id;
        });
        _validateIdMaterialType(_selectedMaterialTypeId ?? 0);
      },
      prefixIcon: Icons.category,
      iconSize: 24,
    );
  }

  /// Construye los botones de acción (limpiar, guardar/actualizar)
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingPackagingTypes != null,
      onClearPressed: _clearForm,
      onSavePressed: _savePackagingType,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados
  Widget _buildCounter() {
    return ResultsCounter(count: _filteredPackagingTypes.length, resultsText: _textStrings.results);
  }

  /// Construye la lista de tipos de embalaje
  Widget _buildPackagingTypesList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredPackagingTypes.isEmpty) {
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
          itemCount: _filteredPackagingTypes.length,
          itemBuilder: (context, index) {
            final packagingType = _filteredPackagingTypes[index];
            String selectedMaterialTypeSearch = '';
            final materialType = _materialTypeList.firstWhere(
              (type) => type.id == packagingType.idMaterialType,
              orElse: () => MaterialType(id: 0, codigo: '', descripcion: ''),
            );
            selectedMaterialTypeSearch = materialType.descripcion;

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(packagingType.description, style: const TextStyle(fontSize: 16)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${_textStrings.code}: ${packagingType.code}', style: const TextStyle(fontSize: 14)),
                    Text('${_textStrings.materialType}: $selectedMaterialTypeSearch', style: const TextStyle(fontSize: 14)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editPackagingType(packagingType)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: packagingType.id != null ? () => _deletePackagingType(packagingType.id!) : null,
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

  /// Valida el campo de código
  void _validateCode(String value) {
    setState(() {
      _codeError = FormValidators.validateOkRequired(value, _textStrings.codeRequired, minLength: 1, maxLength: 4);
    });
  }

  /// Valida el campo de descripción
  void _validateDescription(String value) {
    setState(() {
      _descriptionError = FormValidators.validateOkRequired(value, _textStrings.descriptionRequired, minLength: 1, maxLength: 64);
    });
  }

  /// Valida la selección del tipo de material
  void _validateIdMaterialType(int? value) {
    setState(() {
      _materialTypeError = (value == null || value == 0) ? _textStrings.materialTypeRequired : null;
    });
  }

  /// Verifica si el formulario es válido
  bool get _isFormValid {
    return _codeError == null &&
        _descriptionError == null &&
        _materialTypeError == null &&
        _codeController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _selectedMaterialTypeId != null &&
        _selectedMaterialTypeId != 0;
  }

  // 10. MÉTODOS AUXILIARES

  /// Limpia el formulario
  void _clearForm() {
    setState(() {
      _editingPackagingTypes = null;
      _codeController.clear();
      _descriptionController.clear();
      _selectedMaterialType = null;
      _selectedMaterialTypeId = null;
      _codeError = null;
      _descriptionError = null;
    });
  }

  /// Prepara el formulario para editar un tipo de embalaje
  void _editPackagingType(PackagingTypesModel packagingType) {
    setState(() {
      _editingPackagingTypes = packagingType;
      _codeController.text = packagingType.code;
      _descriptionController.text = packagingType.description;

      final materialType = _materialTypeList.firstWhere(
        (type) => type.id == packagingType.idMaterialType,
        orElse: () => MaterialType(id: 0, codigo: '', descripcion: ''),
      );

      _selectedMaterialTypeId = materialType.id;
      _selectedMaterialType = '${materialType.descripcion} [${materialType.codigo}]';
    });
    Scrollable.ensureVisible(context);
  }

  /// Filtra la lista de tipos de embalaje según el texto de búsqueda
  void _filterPackagingTypes() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredPackagingTypes =
          _packagingTypes.where((element) {
            return element.code.toLowerCase().contains(query) || element.description.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 11. MÉTODOS DE CARGA DE DATOS

  /// Carga la lista de tipos de material
  Future<void> _loadMaterialTypesList() async {
    try {
      setState(() => _isLoadingMaterialTypes = true);
      final materialTypes = await MaterialTypesService().fetchMaterialTypes(0);
      setState(() {
        _materialTypeList =
            materialTypes.map((e) {
              final type = MaterialType(id: e.id ?? 0, codigo: e.code, descripcion: e.description);
              return type;
            }).toList();
        _materialTypes =
            _materialTypeList.map((type) {
              final displayText = '${type.descripcion} [${type.codigo}]';
              return displayText;
            }).toList();
        _isLoadingMaterialTypes = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingMaterialTypes = false);
      MessageHelper.showError(_textStrings.fetchMaterialTypeFailed, e.toString());
    }
  }

  /// Carga la lista de tipos de embalaje
  Future<void> _loadPackagingTypes(int idMaterialType) async {
    try {
      setState(() => _isLoading = true);
      final packagingTypes = await _service.fetchPackagingTypes(idMaterialType);
      setState(() {
        _packagingTypes = packagingTypes;
        _filteredPackagingTypes = List.from(_packagingTypes);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  // 12. MANEJO DE EVENTOS

  /// Guarda o actualiza un tipo de embalaje
  Future<void> _savePackagingType() async {
    _validateCode(_codeController.text);
    _validateDescription(_descriptionController.text);
    _validateIdMaterialType(_selectedMaterialTypeId!);
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final packagingType = PackagingTypesModel(
        id: _editingPackagingTypes?.id,
        code: _codeController.text,
        description: _descriptionController.text,
        idMaterialType: _selectedMaterialTypeId ?? 0,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response =
          _editingPackagingTypes == null ? await _service.createPackagingType(packagingType) : await _service.updatePackagingType(packagingType);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadPackagingTypes(0);
        _clearForm();
        MessageHelper.showSuccess(_textStrings.success, _editingPackagingTypes == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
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

  /// Elimina un tipo de embalaje
  Future<void> _deletePackagingType(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deletePackagingType(id);
      if (response.statusCode == 200) {
        _loadPackagingTypes(0);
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
