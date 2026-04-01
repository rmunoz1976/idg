import 'dart:convert';
import 'dart:io';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
import 'package:app/bases/widget/counter_fields.dart';
import 'package:app/bases/widget/custom_button_file_selector.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
import 'package:app/bases/widget/delete_confirmation_dialog.dart';
import 'package:app/bases/widget/message_helper.dart';
import 'package:app/bases/widget/search_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/options/company_documents/company_documents_model.dart';
import 'package:app/presentation/options/company_documents/company_documents_service.dart';
import 'package:app/presentation/options/location_type/location_type_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/core/services/storage_service.dart';

// 2. Constantes
final _textStrings = const CompanyDocumentsStrings();

/// Modelo para representar las subcategorías de productos
class LocationType {
  final int id;
  final String codigo;
  final String descripcion;

  LocationType({required this.id, required this.codigo, required this.descripcion});

  /// Constructor para crear una instancia desde un mapa JSON
  factory LocationType.fromJson(Map<String, dynamic> json) {
    return LocationType(id: json['id'], codigo: json['codigo'], descripcion: json['descripcion']);
  }
}

// 5. Widget Principal
class CompanyDocumentsPage extends StatefulWidget {
  const CompanyDocumentsPage({super.key});

  @override
  State<CompanyDocumentsPage> createState() => _CompanyDocumentsPageState();
}

// 6. Estado del Widget
class _CompanyDocumentsPageState extends State<CompanyDocumentsPage> {
  // 7. Controladores
  final CompanyDocumentsService _service = CompanyDocumentsService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _fileTypeController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  // 8. Variables
  String? _fileError;
  String? _locationError;
  String? _descriptionError;
  CompanyDocumentsModel? _editingCompanyDocument;
  List<CompanyDocumentsModel> _documents = [];
  List<CompanyDocumentsModel> _filteredDocuments = [];
  bool _isLoading = true;
  bool _isUploading = false;
  File? _selectedFile;
  File? _originalFile;
  bool _fileWasSelected = false;

  int? _selectedLocationTypeId;
  String? _selectedLocationType;
  List<String> _locationType = [];
  List<LocationType> _locationTypeList = [];
  bool _isLoadingLocationType = true;

  // 9. Métodos de ciclo de vida
  @override
  void initState() {
    super.initState();
    _loadDocuments();
    _loadLocationTypeList();
    _searchController.addListener(_filterDocuments);
  }

  @override
  void dispose() {
    _fileTypeController.dispose();
    _searchController.dispose();
    _locationController.dispose();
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterDocuments),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      //_buildLocationField(),
                      _buildIdLocationTypeDropdown(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildFileSelector(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildDocumentsList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /*   Widget _buildLocationField() {
    return CustomTextField(
      controller: _locationController,
      label: _textStrings.documentLocation,
      icon: Icons.location_on,
      errorText: _locationError,
      onChanged: _validateLocation,
      keyboardType: TextInputType.number,
    );
  } */

  /// Construye el dropdown para seleccionar subcategorías de productos
  Widget _buildIdLocationTypeDropdown() {
    if (_isLoadingLocationType) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_locationType.isEmpty) {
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
                Expanded(child: Text(_textStrings.noLocationTypeAvailable, style: const TextStyle(color: Colors.grey))),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.idLocationType,
      items: _locationType,
      value: _selectedLocationType,
      errorText: _descriptionError,
      onChanged: (value) {
        setState(() {
          _selectedLocationType = value;
          final parts = value?.split(' [');
          final desc = parts?.first.trim();

          final matched = _locationTypeList.firstWhere(
            (type) => type.descripcion == desc,
            orElse: () => LocationType(id: 0, codigo: '', descripcion: ''),
          );

          _selectedLocationTypeId = matched.id;
        });
        _validateIdProductoSubCategories(_selectedLocationTypeId ?? 0);
      },
      prefixIcon: Icons.widgets,
      iconSize: 24,
    );
  }

  Widget _buildFileSelector() {
    return CustomButtonFileSelector(
      label: _textStrings.file,
      onPressed: _pickFile,
      errorText: _fileError,
      selectedFile: _selectedFile,
      selectFileText: _textStrings.selectFile,
      fileNameText: _textStrings.fileName,
      extensionText: _textStrings.extension,
      primaryColor: AppConst.primaryLightGreen,
      textColor: AppConst.textLight,
      errorColor: AppConst.validationErrorTextColor,
    );
  }

  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isUploading,
      isFormValid: _isFormValid,
      isEditing: _editingCompanyDocument != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveCompanyDocument,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  Widget _buildCounter() {
    return ResultsCounter(count: _filteredDocuments.length, resultsText: _textStrings.results);
  }

  Widget _buildDocumentsList() {
    const double itemHeight = 70.0;
    final int visibleItems = 4;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredDocuments.isEmpty) {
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
          itemCount: _filteredDocuments.length,
          itemBuilder: (context, index) {
            final document = _filteredDocuments[index];

            // Búsqueda de la subcategoría asociada
            String selectedLocationTypeSearch = '';
            final locationType = _locationTypeList.firstWhere(
              (type) => type.id == document.location,
              orElse: () => LocationType(id: 0, codigo: '', descripcion: ''),
            );
            selectedLocationTypeSearch = locationType.descripcion;

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                leading: _buildDocumentThumbnail(document),
                title: Text(document.fullName, style: const TextStyle(fontSize: 16)),
                subtitle: Text(
                  '${_textStrings.nameFile} ${document.fileName}.${document.extension} - '
                  '${_textStrings.location} ${document.location} $selectedLocationTypeSearch',
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editDocument(document)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: document.id != null ? () => _deleteCompanyDocument(document.id!) : null,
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

  Widget _buildDocumentThumbnail(CompanyDocumentsModel document) {
    try {
      // Versión simplificada solo para PDFs
      return CircleAvatar(radius: 20, backgroundColor: Colors.grey[200], child: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 20));
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error al crear miniatura: ${e.toString()}');
      return CircleAvatar(radius: 20, backgroundColor: Colors.grey[200], child: const Icon(Icons.error_outline, color: Colors.red, size: 20));
    }
  }

  // 12. Métodos de validación
  void _validateLocation(String value) {
    setState(() {
      if (value.isEmpty) {
        _locationError = null;
      } else {
        final intValue = int.tryParse(value);
        _locationError = intValue == null ? _textStrings.locationMustBeNumber : null;
      }
    });
  }

  /// Valida la selección de subcategoría de producto
  void _validateIdProductoSubCategories(int value) {
    setState(() {
      _descriptionError = value == 0 ? _textStrings.idLocationTypeRequired : null;
    });
  }

  // 11. Manejo de eventos
  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _fileError = null;
        _fileWasSelected = true;
      });
    }
  }

  void _clearForm() {
    setState(() {
      _editingCompanyDocument = null;
      _locationController.clear();
      _selectedLocationType = null;
      _selectedLocationTypeId = null;
      _selectedFile = null;
      _fileError = null;
      _locationError = null;
      _originalFile = null;
      _fileWasSelected = false;
    });
  }

  void _editDocument(CompanyDocumentsModel document) {
    setState(() {
      _editingCompanyDocument = document;
      _locationController.text = document.location.toString();
      _originalFile = null;

      final locationType = _locationTypeList.firstWhere(
        (type) => type.id == document.location,
        orElse: () => LocationType(id: 0, codigo: '', descripcion: ''),
      );

      _selectedLocationTypeId = locationType.id;
      _selectedLocationType = '${locationType.descripcion} [${locationType.codigo}]';
    });
  }

  void _filterDocuments() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredDocuments =
          _documents.where((element) {
            return element.fileName.toLowerCase().contains(query) ||
                element.extension.toLowerCase().contains(query) ||
                element.location.toString().contains(query) ||
                element.fullName.toLowerCase().contains(query) ||
                element.identification.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 10. Métodos de carga de datos

  /// Carga la lista de subcategorías de productos
  Future<void> _loadLocationTypeList() async {
    try {
      setState(() => _isLoadingLocationType = true);
      final locationType = await LocationTypeService().fetchLocationType(0);
      setState(() {
        _locationTypeList =
            locationType.map((e) {
              final type = LocationType(id: e.id ?? 0, codigo: e.code, descripcion: e.description);
              return type;
            }).toList();

        _locationType =
            _locationTypeList.map((type) {
              final displayText = '${type.descripcion} [${type.codigo}]';
              return displayText;
            }).toList();

        _isLoadingLocationType = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingLocationType = false);
      MessageHelper.showError(_textStrings.fetchLocationTypeFailed, e.toString());
    }
  }

  Future<void> _loadDocuments() async {
    try {
      setState(() => _isLoading = true);
      final companyId = StorageService().getCompanyId()!;
      final documents = await _service.fetchCompanyDocuments(companyId);

      setState(() {
        _documents = documents;
        _filteredDocuments = List.from(_documents);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  Future<void> _saveCompanyDocument() async {
    _validateLocation(_locationController.text);

    if (!_isFormValid) {
      if (_selectedFile == null && _editingCompanyDocument == null) {
        setState(() {
          _fileError = _textStrings.fileRequired;
        });
      }
      return;
    }

    setState(() => _isUploading = true);

    try {
      final companyId = StorageService().getCompanyId()!;
      final location = _locationController.text.isEmpty ? null : int.tryParse(_locationController.text);

      bool fileChanged = false;
      if (_editingCompanyDocument != null && _selectedFile != null) {
        fileChanged = await _filesAreDifferent(_originalFile, _selectedFile);
      }

      if (fileChanged) {
        _fileWasSelected = true;
      }

      final response =
          _editingCompanyDocument == null
              ? await _service.uploadCompanyDocument(file: _selectedFile!, location: location, companyId: companyId)
              : await _service.updateCompanyDocument(
                id: _editingCompanyDocument!.id!,
                file: _selectedFile,
                location: location,
                companyId: companyId,
                updateFile: _fileWasSelected,
              );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadDocuments();
        _clearForm();
        setState(() => _fileWasSelected = false);
        MessageHelper.showSuccess(_textStrings.success, _editingCompanyDocument == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
      } else {
        final errorResponse = json.decode(response.body);
        final errorMessage = errorResponse['message'] ?? errorResponse['description'] ?? _textStrings.errorGeneric;
        MessageHelper.showError(_textStrings.errorUploading, errorMessage);
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorUploading, e.toString());
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _deleteCompanyDocument(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteCompanyDocument(id);
      if (response.statusCode == 200) {
        _loadDocuments();
        MessageHelper.showSuccess(_textStrings.success, _textStrings.deletedSuccess);
      } else {
        throw Exception('${_textStrings.deletedError} ${response.statusCode}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorDeleting, e.toString());
    }
  }

  Future<bool> _filesAreDifferent(File? file1, File? file2) async {
    if (file1 == null || file2 == null) return file1 != file2;

    final bytes1 = await file1.readAsBytes();
    final bytes2 = await file2.readAsBytes();

    if (bytes1.length != bytes2.length) return true;

    for (int i = 0; i < bytes1.length; i++) {
      if (bytes1[i] != bytes2[i]) return true;
    }

    return false;
  }

  bool get _isFormValid {
    return _fileError == null && _locationError == null && (_selectedFile != null || _editingCompanyDocument != null);
  }
}
