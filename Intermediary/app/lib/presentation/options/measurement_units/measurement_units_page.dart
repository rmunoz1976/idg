// 1. IMPORTACIONES
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
import 'package:app/bases/widget/counter_fields.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
import 'package:app/bases/widget/custom_switch_list_tile.dart';
import 'package:app/bases/widget/delete_confirmation_dialog.dart';
import 'package:app/bases/widget/message_helper.dart';
import 'package:app/bases/widget/search_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/options/base_quantities/base_quantities_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/services/storage_service.dart';
import 'measurement_units_model.dart';
import 'measurement_units_service.dart';

// 2. CONSTANTES
final _textStrings = const MeasurementUnitsStrings();

/// Modelo para representar las cantidades base
class BaseQuantities {
  final int id;
  final String codigo;
  final String descripcion;

  BaseQuantities({required this.id, required this.codigo, required this.descripcion});

  /// Constructor para crear una instancia desde JSON
  factory BaseQuantities.fromJson(Map<String, dynamic> json) {
    return BaseQuantities(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion']);
  }
}

// 2. WIDGET PRINCIPAL

/// Página principal para la gestión de unidades de medida
class MeasurementUnitsPage extends StatefulWidget {
  const MeasurementUnitsPage({super.key});

  @override
  State<MeasurementUnitsPage> createState() => _MeasurementUnitsPageState();
}

// 3. ESTADO DEL WIDGET

/// Estado que maneja la lógica y la interfaz de usuario de la página
class _MeasurementUnitsPageState extends State<MeasurementUnitsPage> {
  // 4. CONTROLADORES
  final MeasurementUnitsService _service = MeasurementUnitsService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _symbolController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // 5. VARIABLES
  String? _codeError;
  String? _descriptionError;
  String? _symbolError;
  bool _mainUnit = false;
  MeasurementUnitModel? _editingMeasurementUnits;
  List<MeasurementUnitModel> _measurementUnits = [];
  List<MeasurementUnitModel> _filteredMeasurementUnits = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _baseQuantitiesError;
  int? _selectedBaseQuantitiesId;
  String? _selectedBaseQuantities;
  List<String> _baseQuantities = [];
  List<BaseQuantities> _baseQuantitiesList = [];
  bool _isLoadingBaseQuantities = true;

  // 6. MÉTODOS DE CICLO DE VIDA

  @override
  void initState() {
    super.initState();
    _loadMeasurementUnits(0);
    _loadBaseQuantitiesList();
    _searchController.addListener(_filterMeasurementUnits);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
    _symbolController.dispose();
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterMeasurementUnits),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildsymbolField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildMainUnitField(),
                      const SizedBox(height: 4),
                      _buildIdBaseQuantitiesDropdown(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildMeasurementUnitsList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo para ingresar el código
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

  /// Construye el campo para ingresar la descripción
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

  /// Construye el campo para ingresar el símbolo
  Widget _buildsymbolField() {
    return CustomTextField(
      controller: _symbolController,
      label: _textStrings.symbol,
      icon: Icons.abc,
      errorText: _symbolError,
      onChanged: _validatesymbol,
      maxLength: 16,
    );
  }

  /// Construye el switch para indicar si es unidad principal
  Widget _buildMainUnitField() {
    return CustomSwitchListTile(
      title: _textStrings.mainUnit,
      value: _mainUnit,
      onChanged: (value) {
        setState(() {
          _mainUnit = value;
        });
      },
    );
  }

  /// Construye el dropdown para seleccionar cantidades base
  Widget _buildIdBaseQuantitiesDropdown() {
    if (_isLoadingBaseQuantities) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_baseQuantities.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(border: Border.all(color: AppConst.primaryLightGreen), borderRadius: BorderRadius.circular(10.0)),
            child: Row(
              children: [
                Icon(Icons.scale, size: 24, color: AppConst.primaryLightGreen),
                const SizedBox(width: 12),
                Expanded(child: Text(_textStrings.noBaseQuantitiesAvailable, style: const TextStyle(color: Colors.grey))),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.idBaseQuantities,
      items: _baseQuantities,
      value: _selectedBaseQuantities,
      errorText: _baseQuantitiesError,
      onChanged: (value) {
        setState(() {
          _selectedBaseQuantities = value;
          final parts = value?.split(' [');
          final desc = parts?.first.trim();

          final matched = _baseQuantitiesList.firstWhere(
            (type) => type.descripcion == desc,
            orElse: () => BaseQuantities(id: 0, codigo: '', descripcion: ''),
          );

          _selectedBaseQuantitiesId = matched.id;
        });
        _validateIdBaseQuantities(_selectedBaseQuantitiesId ?? 0);
      },
      prefixIcon: Icons.scale,
      iconSize: 24,
    );
  }

  /// Construye los botones de acción (limpiar, guardar/actualizar)
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingMeasurementUnits != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveMeasurementUnit,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados
  Widget _buildCounter() {
    return ResultsCounter(count: _filteredMeasurementUnits.length, resultsText: _textStrings.results);
  }

  /// Construye la lista de unidades de medida
  Widget _buildMeasurementUnitsList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredMeasurementUnits.isEmpty) {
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
          itemCount: _filteredMeasurementUnits.length,
          itemBuilder: (context, index) {
            final measurementUnit = _filteredMeasurementUnits[index];

            String selectedBaseQuantitiesSearch = '';
            final baseQuantities = _baseQuantitiesList.firstWhere(
              (type) => type.id == measurementUnit.idBaseQuantities,
              orElse: () => BaseQuantities(id: 0, codigo: '', descripcion: ''),
            );
            selectedBaseQuantitiesSearch = baseQuantities.descripcion;

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: Text(measurementUnit.description, style: const TextStyle(fontSize: 16)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_textStrings.code}: ${measurementUnit.code} | '
                      'Símbolo: ${measurementUnit.symbol}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      '${_textStrings.idBaseQuantities}: $selectedBaseQuantitiesSearch'
                      '${measurementUnit.mainUnit == 1 ? " (Main Unit)" : ""}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editMeasurementUnit(measurementUnit)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: measurementUnit.id != null ? () => _deleteMeasurementUnit(measurementUnit.id!) : null,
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
      _codeError = FormValidators.validateOkRequired(value, _textStrings.codeRequired, minLength: 1, maxLength: 4);
    });
  }

  /// Valida el campo de descripción
  void _validateDescription(String value) {
    setState(() {
      _descriptionError = FormValidators.validateOkRequired(value, _textStrings.descriptionRequired, minLength: 1, maxLength: 32);
    });
  }

  /// Valida el campo de símbolo
  void _validatesymbol(String value) {
    setState(() {
      _symbolError = FormValidators.validateOkRequired(value, _textStrings.symbolRequired, minLength: 1, maxLength: 8);
    });
  }

  /// Valida la selección de cantidades base
  void _validateIdBaseQuantities(int? value) {
    setState(() {
      _baseQuantitiesError = (value == null || value == 0) ? _textStrings.idBaseQuantitiesRequired : null;
    });
  }

  /// Verifica si el formulario es válido
  bool get _isFormValid {
    return _codeError == null &&
        _descriptionError == null &&
        _symbolError == null &&
        _baseQuantitiesError == null &&
        _codeController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _symbolController.text.isNotEmpty &&
        _selectedBaseQuantitiesId != null &&
        _selectedBaseQuantitiesId != 0;
  }

  // 9. MÉTODOS AUXILIARES

  /// Limpia todos los campos del formulario
  void _clearForm() {
    setState(() {
      _editingMeasurementUnits = null;
      _codeController.clear();
      _descriptionController.clear();
      _symbolController.clear();
      _mainUnit = false;
      _selectedBaseQuantities = null;
      _selectedBaseQuantitiesId = null;
      _codeError = null;
      _descriptionError = null;
      _symbolError = null;
    });
  }

  /// Prepara el formulario para editar una unidad existente
  void _editMeasurementUnit(MeasurementUnitModel measurementUnit) {
    setState(() {
      _editingMeasurementUnits = measurementUnit;
      _codeController.text = measurementUnit.code;
      _descriptionController.text = measurementUnit.description;
      _symbolController.text = measurementUnit.symbol;
      _mainUnit = measurementUnit.mainUnit == 1;

      final baseQuantities = _baseQuantitiesList.firstWhere(
        (type) => type.id == measurementUnit.idBaseQuantities,
        orElse: () => BaseQuantities(id: 0, codigo: '', descripcion: ''),
      );

      _selectedBaseQuantitiesId = baseQuantities.id;
      _selectedBaseQuantities = '${baseQuantities.descripcion} [${baseQuantities.codigo}]';
    });
    Scrollable.ensureVisible(context);
  }

  /// Filtra las unidades de medida según el texto de búsqueda
  void _filterMeasurementUnits() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMeasurementUnits =
          _measurementUnits.where((element) {
            return element.code.toLowerCase().contains(query) ||
                element.description.toLowerCase().contains(query) ||
                element.symbol.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 10. MÉTODOS DE CARGA DE DATOS

  /// Carga la lista de cantidades base disponibles
  Future<void> _loadBaseQuantitiesList() async {
    try {
      setState(() => _isLoadingBaseQuantities = true);
      final baseQuantities = await BaseQuantitiesService().fetchBaseQuantities();
      setState(() {
        _baseQuantitiesList = baseQuantities.map((e) => BaseQuantities(id: e.id ?? 0, codigo: e.code, descripcion: e.descriptionEs)).toList();
        _baseQuantities = _baseQuantitiesList.map((type) => '${type.descripcion} [${type.codigo}]').toList();
        _isLoadingBaseQuantities = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingBaseQuantities = false);
      MessageHelper.showError(_textStrings.fetchBaseQuantitiesFailed, e.toString());
    }
  }

  /// Carga las unidades de medida desde el servicio
  Future<void> _loadMeasurementUnits(int idBaseQuantities) async {
    try {
      setState(() => _isLoading = true);
      final measurementUnits = await _service.fetchMeasurementUnits(idBaseQuantities);
      setState(() {
        _measurementUnits = measurementUnits;
        _filteredMeasurementUnits = List.from(_measurementUnits);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  // 11. MÉTODOS DE MANEJO DE EVENTOS

  /// Guarda o actualiza una unidad de medida
  Future<void> _saveMeasurementUnit() async {
    _validateCode(_codeController.text);
    _validateDescription(_descriptionController.text);
    _validatesymbol(_symbolController.text);
    _validateIdBaseQuantities(_selectedBaseQuantitiesId!);
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final measurementUnit = MeasurementUnitModel(
        id: _editingMeasurementUnits?.id,
        code: _codeController.text,
        description: _descriptionController.text,
        mainUnit: _mainUnit ? 1 : 0,
        symbol: _symbolController.text,
        idBaseQuantities: _selectedBaseQuantitiesId ?? 0,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response =
          _editingMeasurementUnits == null
              ? await _service.createMeasurementUnit(measurementUnit)
              : await _service.updateMeasurementUnit(measurementUnit);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadMeasurementUnits(0);
        _clearForm();
        MessageHelper.showSuccess(_textStrings.success, _editingMeasurementUnits == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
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

  /// Elimina una unidad de medida
  Future<void> _deleteMeasurementUnit(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteMeasurementUnit(id);
      if (response.statusCode == 200) {
        _loadMeasurementUnits(0);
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
