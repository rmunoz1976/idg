// 1. Importaciones
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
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
import 'colors_model.dart';
import 'colors_service.dart';

// 2. CONSTANTES
final _textStrings = const ColorsStrings();

/// 5. Widget Principal
/// Página para gestionar colores, permite crear, editar, eliminar y buscar colores.
/// Muestra un formulario para ingresar los valores RGB y una lista de colores existentes.
class ColorsPage extends StatefulWidget {
  const ColorsPage({super.key});

  @override
  State<ColorsPage> createState() => _ColorsPageState();
}

// 6. Estado del Widget
class _ColorsPageState extends State<ColorsPage> {
  // 7. Controladores
  final ColorsService _service = ColorsService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _redController = TextEditingController(text: '255');
  final TextEditingController _greenController = TextEditingController(text: '255');
  final TextEditingController _blueController = TextEditingController(text: '255');
  final TextEditingController _searchController = TextEditingController();

  // 8. Variables
  String? _codeError;
  String? _descriptionError;
  String? _redError;
  String? _greenError;
  String? _blueError;
  ColorsModel? _editingColors;
  List<ColorsModel> _colors = [];
  List<ColorsModel> _filteredColors = [];
  bool _isLoading = true;
  bool _isSaving = false;

  // 9. Métodos de ciclo de vida
  @override
  void initState() {
    super.initState();
    _loadColors();
    _searchController.addListener(_filterColors);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
    _redController.dispose();
    _greenController.dispose();
    _blueController.dispose();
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterColors),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      Row(
                        children: [
                          Expanded(child: _buildRedField()),
                          const SizedBox(width: 10),
                          Expanded(child: _buildGreenField()),
                          const SizedBox(width: 10),
                          Expanded(child: _buildBlueField()),
                        ],
                      ),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildColorPreview(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildColorsList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo de texto para el código del color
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

  /// Construye el campo de texto para la descripción del color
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

  /// Construye el campo de texto para el valor rojo del color
  Widget _buildRedField() {
    return CustomTextField(
      controller: _redController,
      label: _textStrings.red,
      icon: Icons.color_lens,
      errorText: _redError,
      keyboardType: TextInputType.number,
      onChanged: _validateRed,
      maxLength: 3,
    );
  }

  /// Construye el campo de texto para el valor verde del color
  Widget _buildGreenField() {
    return CustomTextField(
      controller: _greenController,
      label: _textStrings.green,
      icon: Icons.color_lens,
      errorText: _greenError,
      keyboardType: TextInputType.number,
      onChanged: _validateGreen,
      maxLength: 3,
    );
  }

  /// Construye el campo de texto para el valor azul del color
  Widget _buildBlueField() {
    return CustomTextField(
      controller: _blueController,
      label: _textStrings.blue,
      icon: Icons.color_lens,
      errorText: _blueError,
      keyboardType: TextInputType.number,
      onChanged: _validateBlue,
      maxLength: 3,
    );
  }

  /// Construye la vista previa del color basado en los valores RGB
  Widget _buildColorPreview() {
    final red = int.tryParse(_redController.text) ?? 0;
    final green = int.tryParse(_greenController.text) ?? 0;
    final blue = int.tryParse(_blueController.text) ?? 0;

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Color.fromRGBO(red.clamp(0, 255), green.clamp(0, 255), blue.clamp(0, 255), 1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: Center(
        child: Text('RGB: $red, $green, $blue', style: TextStyle(color: _getContrastColor(red, green, blue), fontWeight: FontWeight.bold)),
      ),
    );
  }

  /// Construye los botones de acción (Guardar/Actualizar y Limpiar)
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingColors != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveColor,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados encontrados
  Widget _buildCounter() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.blue[100]!)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.list_alt, size: 16, color: Colors.blue),
          const SizedBox(width: 4),
          Text(
            "${_filteredColors.length} ${_textStrings.results}",
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blue[800]),
          ),
        ],
      ),
    );
  }

  /// Construye la lista de colores con opciones para editar y eliminar
  Widget _buildColorsList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredColors.isEmpty) {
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
          itemCount: _filteredColors.length,
          itemBuilder: (context, index) {
            final color = _filteredColors[index];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(color.red, color.green, color.blue, 1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.grey),
                  ),
                ),
                title: Text(color.description, style: const TextStyle(fontSize: 16)),
                subtitle: Text(
                  '${_textStrings.code}: ${color.code} | RGB: ${color.red}, ${color.green}, ${color.blue}',
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editColor(color)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: color.id != null ? () => _deleteColor(color.id!) : null,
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

  // 11. Manejo de eventos
  /// Filtra la lista de colores basado en el texto de búsqueda
  void _filterColors() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredColors =
          _colors.where((element) {
            return element.code.toLowerCase().contains(query) ||
                element.description.toLowerCase().contains(query) ||
                element.red.toString().contains(query) ||
                element.green.toString().contains(query) ||
                element.blue.toString().contains(query);
          }).toList();
    });
  }

  /// Edita un color existente cargando sus valores en el formulario
  void _editColor(ColorsModel color) {
    setState(() {
      _editingColors = color;
      _codeController.text = color.code;
      _descriptionController.text = color.description;
      _redController.text = color.red.toString();
      _greenController.text = color.green.toString();
      _blueController.text = color.blue.toString();
    });
    Scrollable.ensureVisible(context);
  }

  // 10. Métodos de carga de datos
  /// Carga la lista de colores desde el servicio
  Future<void> _loadColors() async {
    try {
      setState(() => _isLoading = true);
      final colors = await _service.fetchColors();
      setState(() {
        _colors = colors;
        _filteredColors = List.from(_colors);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  /// Guarda o actualiza un color según corresponda
  Future<void> _saveColor() async {
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final color = ColorsModel(
        id: _editingColors?.id,
        code: _codeController.text,
        description: _descriptionController.text,
        red: int.parse(_redController.text),
        green: int.parse(_greenController.text),
        blue: int.parse(_blueController.text),
        idEmpresa: StorageService().getCompanyId(),
      );

      final response = await (_editingColors == null ? _service.createColor(color) : _service.updateColor(color));

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadColors();
        _clearForm();
        MessageHelper.showSuccess(_textStrings.success, _editingColors == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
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

  /// Elimina un color después de confirmación
  Future<void> _deleteColor(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteColor(id);
      if (response.statusCode == 200) {
        _loadColors();
        MessageHelper.showSuccess(_textStrings.success, _textStrings.deletedSuccess);
      } else {
        throw Exception('${_textStrings.deletedError} ${response.statusCode}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorDeleting, e.toString());
    }
  }

  // 12. Métodos de validación
  /// Valida que el código del color no esté vacío
  void _validateCode(String value) {
    setState(() {
      _codeError = FormValidators.validateOkRequired(value, _textStrings.codeRequired, minLength: 1, maxLength: 8);
    });
  }

  /// Valida que la descripción del color no esté vacía
  void _validateDescription(String value) {
    setState(() {
      _descriptionError = FormValidators.validateOkRequired(value, _textStrings.descriptionRequired, minLength: 1, maxLength: 64);
    });
  }

  /// Valida que el valor rojo esté entre 0 y 255
  void _validateRed(String value) {
    setState(() {
      _redError = FormValidators.validateNumberRange(value, 0, 255, _textStrings.colorValueRequired);
    });
  }

  /// Valida que el valor verde esté entre 0 y 255
  void _validateGreen(String value) {
    setState(() {
      _greenError = FormValidators.validateNumberRange(value, 0, 255, _textStrings.colorValueRequired);
    });
  }

  /// Valida que el valor azul esté entre 0 y 255
  void _validateBlue(String value) {
    setState(() {
      _blueError = FormValidators.validateNumberRange(value, 0, 255, _textStrings.colorValueRequired);
    });
  }

  // 13. Métodos auxiliares
  /// Determina el estado de validación del formulario completo
  bool get _isFormValid {
    return _codeError == null &&
        _descriptionError == null &&
        _redError == null &&
        _greenError == null &&
        _blueError == null &&
        _codeController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _redController.text.isNotEmpty &&
        _greenController.text.isNotEmpty &&
        _blueController.text.isNotEmpty;
  }

  /// Limpia el formulario y restablece los estados
  void _clearForm() {
    setState(() {
      _editingColors = null;
      _codeController.clear();
      _descriptionController.clear();
      _redController.text = '255';
      _greenController.text = '255';
      _blueController.text = '255';
      _codeError = null;
      _descriptionError = null;
      _redError = null;
      _greenError = null;
      _blueError = null;
    });
  }

  /// Calcula el color de contraste para el texto basado en el color de fondo
  Color _getContrastColor(int red, int green, int blue) {
    final luminance = (0.299 * red + 0.587 * green + 0.114 * blue) / 255;
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
