import 'dart:io';
import 'dart:typed_data';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
import 'package:app/bases/widget/counter_fields.dart';
import 'package:app/bases/widget/custom_button_file_selector.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/delete_confirmation_dialog.dart';
import 'package:app/bases/widget/message_helper.dart';
import 'package:app/bases/widget/search_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/options/products/products_service.dart';
import 'package:app/presentation/options/product_specifications/product_specifications_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/core/services/storage_service.dart';
import 'product_images_model.dart';
import 'product_images_service.dart';

// 2. Constantes
final _textStrings = const ProductImagesStrings();

// 3. Modelos
/// Modelo para representar un producto con sus propiedades básicas.
class Products {
  final int id;
  final String codigo;
  final String nombreCorto;

  Products({required this.id, required this.codigo, required this.nombreCorto});

  factory Products.fromJson(Map<String, dynamic> json) {
    return Products(id: json['id'], codigo: json['codigo'], nombreCorto: json['descripcion']);
  }
}

/// Modelo para representar las especificaciones de un producto.
class ProductSpecifications {
  final int id;
  final String descripcion;

  ProductSpecifications({required this.id, required this.descripcion});

  factory ProductSpecifications.fromJson(Map<String, dynamic> json) {
    return ProductSpecifications(id: json['id'], descripcion: json['descripcion']);
  }
}

// 4. Servicios/API Calls
// Los servicios están importados pero no se definen nuevos aquí

// 5. Widget Principal
/// Widget principal que gestiona la página de archivos de productos.
class ProductImagesPage extends StatefulWidget {
  const ProductImagesPage({super.key});

  @override
  State<ProductImagesPage> createState() => _ProductImagesPageState();
}

// 6. Estado del Widget
class _ProductImagesPageState extends State<ProductImagesPage> {
  // 7. Controladores
  final ProductImagesService _service = ProductImagesService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _fileTypeController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  // 8. Variables
  String? _fileTypeError;
  String? _fileError;
  String? _productError;
  String? _productSpecificationsError;
  String? _locationError;
  ProductImagesModel? _editingProductImages;
  List<ProductImagesModel> _files = [];
  List<ProductImagesModel> _filteredFiles = [];
  bool _isLoading = true;
  bool _isUploading = false;
  File? _selectedFile;
  int? _selectedProductsId;
  String? _selectedProducts;
  List<String> _products = [];
  List<Products> _productsList = [];
  bool _isLoadingProducts = true;
  int? _selectedProductSpecificationsId;
  String? _selectedProductSpecifications;
  List<String> _productSpecifications = [];
  List<ProductSpecifications> _productSpecificationsList = [];
  bool _isLoadingProductSpecifications = true;
  List<ProductSpecifications> _productSpecificationsListAll = [];
  File? _originalFile;
  bool _fileWasSelected = false;

  // 9. Métodos de ciclo de vida
  @override
  void initState() {
    super.initState();
    _loadFiles(0);
    _loadProductSpecificationsAll();
    _loadProductsList();
    _searchController.addListener(_filterFiles);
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
                      SearchField(controller: _searchController, labelText: _textStrings.search, onFilter: _filterFiles),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildIdProductsDropdown(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildIdProductSpecificationsDropdown(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildLocationField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildFileSelector(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(padding: const EdgeInsets.only(top: 20), child: _buildFilesList()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Construye el campo de texto para la ubicación de la imagen.
  Widget _buildLocationField() {
    return CustomTextField(
      controller: _locationController,
      label: _textStrings.imageLocation,
      icon: Icons.location_on,
      errorText: _locationError,
      onChanged: _validateLocation,
      keyboardType: TextInputType.number,
    );
  }

  /// Construye el dropdown para seleccionar productos.
  Widget _buildIdProductsDropdown() {
    if (_isLoadingProducts) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_products.isEmpty) {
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
                Expanded(child: Text(_textStrings.noProductsAvailable, style: const TextStyle(color: Colors.grey))),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.idProducts,
      items: _products,
      value: _selectedProducts,
      errorText: _productError,
      onChanged: (value) {
        setState(() {
          _selectedProducts = value;
          _selectedProductsId = _productsList.firstWhere((type) => type.nombreCorto == value).id;
        });
        _validateIdProducts(_selectedProductsId ?? 0);
        _loadProductSpecificationsByProductId(_selectedProductsId!);
      },
      prefixIcon: Icons.widgets,
      iconSize: 24,
    );
  }

  /// Construye el dropdown para seleccionar especificaciones de producto.
  Widget _buildIdProductSpecificationsDropdown() {
    if (_isLoadingProductSpecifications) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_productSpecificationsList.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(border: Border.all(color: AppConst.primaryLightGreen), borderRadius: BorderRadius.circular(10.0)),
            child: Row(
              children: [
                Icon(Icons.engineering, size: 24, color: AppConst.primaryLightGreen),
                const SizedBox(width: 12),
                Expanded(child: Text(_textStrings.noProductSpecificationsAvailable, style: const TextStyle(color: Colors.grey))),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.productSpecifications,
      items: _productSpecifications,
      value: _selectedProductSpecifications,
      errorText: _productSpecificationsError,
      onChanged: (value) {
        setState(() {
          _selectedProductSpecifications = value;
          _selectedProductSpecificationsId = _productSpecificationsList.firstWhere((type) => type.descripcion == value).id;
        });
        _validateIdProductSpecifications(_selectedProductSpecificationsId ?? 0);
      },
      prefixIcon: Icons.engineering,
      iconSize: 24,
    );
  }

  /// Construye el selector de archivos.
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

  /// Construye los botones de acción (limpiar, guardar/actualizar).
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isUploading,
      isFormValid: _isFormValid,
      isEditing: _editingProductImages != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveProductImage,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados.
  Widget _buildCounter() {
    return ResultsCounter(count: _filteredFiles.length, resultsText: _textStrings.results);
  }

  /// Construye la lista de archivos.
  Widget _buildFilesList() {
    const double itemHeight = 70.0;
    final int visibleItems = 4;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredFiles.isEmpty) {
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
          itemCount: _filteredFiles.length,
          itemBuilder: (context, index) {
            final file = _filteredFiles[index];
            String selectedFileSearch = '';
            final fileType = _productSpecificationsListAll.firstWhere(
              (type) => type.id == file.idProductSpecifications,
              orElse: () => ProductSpecifications(id: 0, descripcion: ''),
            );

            selectedFileSearch = fileType.descripcion;

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                leading: _buildImageThumbnail(file),
                title: Text('$selectedFileSearch : ${_getProductNameById(file.idProduct)}', style: const TextStyle(fontSize: 16)),
                subtitle: Text(
                  ' ${_textStrings.nameFile} ${file.fileName}.${file.extension}- ${_textStrings.location} ${file.location}',
                  style: const TextStyle(fontSize: 14),
                ),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 25), onPressed: () => _editFile(file)),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                      onPressed: file.id != null ? () => _deleteProductImage(file.id!) : null,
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

  String _getProductNameById(int productId) {
    try {
      final product = _productsList.firstWhere((p) => p.id == productId, orElse: () => Products(id: 0, codigo: '', nombreCorto: 'N/A'));
      return product.nombreCorto;
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error getting product name: ${e.toString()}');
      return 'N/A';
    }
  }

  /// Construye la miniatura de la imagen o el icono del archivo.
  Widget _buildImageThumbnail(ProductImagesModel file) {
    try {
      if (['jpg', 'jpeg', 'png'].contains(file.extension.toLowerCase())) {
        if (file.base64 != null && file.base64!.isNotEmpty) {
          String base64Data = file.base64!;
          if (base64Data.contains(',')) {
            base64Data = base64Data.split(',').last;
          }

          try {
            Uint8List bytes = base64Decode(base64Data);
            return CircleAvatar(radius: 20, backgroundImage: MemoryImage(bytes), child: bytes.isEmpty ? _buildPlaceholderThumbnail() : null);
          } catch (e) {
            Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
            return _buildErrorThumbnail();
          }
        } else {
          return _buildPlaceholderThumbnail();
        }
      } else {
        return CircleAvatar(radius: 20, backgroundColor: Colors.grey[200], child: _getFileIcon(file.extension));
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      return _buildErrorThumbnail();
    }
  }

  // 13. Métodos auxiliares
  CircleAvatar _buildPlaceholderThumbnail() {
    return CircleAvatar(radius: 20, child: Icon(Icons.image, size: 20));
  }

  CircleAvatar _buildErrorThumbnail() {
    return CircleAvatar(radius: 20, child: Icon(Icons.error, size: 20));
  }

  Widget _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return const Icon(Icons.picture_as_pdf, color: Colors.red);
      case 'doc':
      case 'docx':
        return const Icon(Icons.description, color: Colors.blue);
      case 'xls':
      case 'xlsx':
        return const Icon(Icons.table_chart, color: Colors.green);
      default:
        return const Icon(Icons.insert_drive_file);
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

  void _validateIdProducts(int value) {
    setState(() {
      _productError = value == 0 ? _textStrings.idProductsRequired : null;
    });
  }

  void _validateIdProductSpecifications(int? value) {
    setState(() {
      _productSpecificationsError = (value == null || value == 0) ? _textStrings.productSpecificationsRequired : null;
    });
  }
  /* 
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
  } */

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.single.path!);
        final fileSize = await file.length();

        if (fileSize > 0) {
          setState(() {
            _selectedFile = file;
            _fileError = null;
            _fileWasSelected = true;
          });
        } else {
          setState(() {
            _fileError = 'El archivo seleccionado está vacío';
          });
        }
      }
    } catch (e) {
      setState(() {
        _fileError = 'Error al seleccionar el archivo: ${e.toString()}';
      });
    }
  }

  void _clearForm() {
    setState(() {
      _editingProductImages = null;
      _fileTypeController.clear();
      _locationController.clear();
      _selectedProducts = null;
      _selectedProductsId = null;
      _selectedProductSpecifications = null;
      _selectedProductSpecificationsId = null;
      _selectedFile = null;
      _fileTypeError = null;
      _fileError = null;
      _locationError = null;
      _originalFile = null;
      _fileWasSelected = false;
    });
  }

  void _editFile(ProductImagesModel file) {
    final products = _productsList.firstWhere(
      (type) => type.id == file.idProduct,
      orElse: () {
        return Products(id: 0, codigo: '', nombreCorto: '');
      },
    );

    _editFileAsync(file, products);
  }

  void _filterFiles() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredFiles =
          _files.where((element) {
            return element.fileName.toLowerCase().contains(query) ||
                element.extension.toLowerCase().contains(query) ||
                element.idFileType.toString().contains(query) ||
                (element.location.toString().contains(query));
          }).toList();
    });
  }

  // 10. Métodos de carga de datos
  Future<void> _loadProductsList() async {
    try {
      setState(() => _isLoadingProducts = true);

      final products = await ProductsService().fetchProducts();

      setState(() {
        _productsList = products.map((e) => Products(id: e.id ?? 0, codigo: e.code, nombreCorto: e.nameShort)).toList();
        _products = products.map((type) => type.nameShort).toList();
        _isLoadingProducts = false;
      });

      if (_productsList.isNotEmpty) {
        await _loadProductSpecificationsByProductId(_productsList.first.id);
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingProducts = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  Future<void> _loadProductSpecificationsByProductId(int productId) async {
    try {
      setState(() {
        _isLoadingProductSpecifications = true;
        _productSpecificationsList = [];
        _productSpecifications = [];
      });

      final productSpecifications = await ProductSpecificationsService().fetchProductSpecificationsByProductId(productId);

      setState(() {
        _productSpecificationsList = productSpecifications.map((e) => ProductSpecifications(id: e.id ?? 0, descripcion: e.description)).toList();
        _productSpecifications = _productSpecificationsList.map((e) => e.descripcion).toList();
        _isLoadingProductSpecifications = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() {
        _isLoadingProductSpecifications = false;
        _productSpecificationsList = [];
        _productSpecifications = [];
      });
    }
  }

  Future<void> _loadProductSpecificationsAll() async {
    try {
      final specs = await ProductSpecificationsService().fetchProductSpecifications();
      setState(() {
        _productSpecificationsListAll = specs.map((e) => ProductSpecifications(id: e.id ?? 0, descripcion: e.description)).toList();
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
    }
  }

  Future<void> _loadFiles(int idProductSpecification) async {
    try {
      setState(() => _isLoading = true);

      final files = await _service.fetchProductImages(idProductSpecification);

      final productIds = files.map((file) => file.idProduct).toSet();
      for (final productId in productIds) {
        await _loadProductSpecificationsByProductId(productId);
      }

      setState(() {
        _files = files;
        _filteredFiles = List.from(_files);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  Future<void> _saveProductImage() async {
    _validateIdProducts(_selectedProductsId!);
    _validateIdProductSpecifications(_selectedProductSpecificationsId!);
    _validateLocation(_locationController.text);

    if (!_isFormValid) {
      if (_selectedFile == null && _editingProductImages == null) {
        setState(() {
          _fileError = _textStrings.fileRequired;
        });
      }
      return;
    }

    setState(() => _isUploading = true);

    try {
      final idEmpresa = StorageService().getCompanyId();

      final location = _locationController.text.isEmpty ? null : int.tryParse(_locationController.text);

      bool fileChanged = false;
      if (_editingProductImages != null && _selectedFile != null) {
        fileChanged = await _filesAreDifferent(_originalFile, _selectedFile);
      }

      if (fileChanged) {
        _fileWasSelected = true;
      }

      final response =
          _editingProductImages == null || _editingProductImages?.id == null
              ? await _service.uploadProductImage(
                idProductSpecifications: _selectedProductSpecificationsId ?? 0,
                file: _selectedFile!,
                location: location,
                idEmpresa: idEmpresa,
              )
              : await _service.updateProductImage(
                id: _editingProductImages!.id!,
                idProductSpecifications: _selectedProductSpecificationsId ?? 0,
                file: _selectedFile,
                location: location,
                idEmpresa: idEmpresa,
                updateFile: _fileWasSelected,
              );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadFiles(0);
        _clearForm();
        setState(() => _fileWasSelected = false);
        MessageHelper.showSuccess(_textStrings.success, _editingProductImages == null ? _textStrings.createdSuccess : _textStrings.updatedSuccess);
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

  Future<void> _deleteProductImage(int id) async {
    final confirmed = await showDeleteConfirmationDialog(pageName: _textStrings.pageName);
    if (confirmed != true) return;

    try {
      final response = await _service.deleteProductImage(id);
      if (response.statusCode == 200) {
        _loadFiles(0);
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

  /// Método auxiliar async para manejar la edición de archivos.
  Future<void> _editFileAsync(ProductImagesModel file, Products products) async {
    try {
      await _loadProductSpecificationsByProductId(file.idProduct);

      if (!mounted) {
        return;
      }

      final productSpecifications = _productSpecificationsList.firstWhere(
        (type) => type.id == file.idProductSpecifications,
        orElse: () {
          return ProductSpecifications(id: 0, descripcion: '');
        },
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _editingProductImages = file;
        _fileTypeController.text = file.idFileType.toString();
        _locationController.text = file.location.toString();
        _selectedProducts = products.nombreCorto;
        _selectedProductsId = products.id;
        _selectedProductSpecifications = productSpecifications.descripcion;
        _selectedProductSpecificationsId = productSpecifications.id;
        _originalFile = null;
      });

      if (mounted) {
        Scrollable.ensureVisible(context);
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (mounted) {
        MessageHelper.showError(_textStrings.fetchProductSpecificationsFailed, e.toString());
      }
    }
  }

  /// Verifica si el formulario es válido.
  bool get _isFormValid {
    return _fileTypeError == null &&
        _productError == null &&
        _productSpecificationsError == null &&
        _locationError == null &&
        _selectedProductsId != null &&
        _selectedProductsId != 0 &&
        _selectedProductSpecificationsId != null &&
        _selectedProductSpecificationsId != 0 &&
        (_selectedFile != null || _editingProductImages != null);
  }
}
