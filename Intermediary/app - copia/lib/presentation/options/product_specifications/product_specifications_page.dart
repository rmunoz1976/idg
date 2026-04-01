import 'dart:async';
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/formatter/decimal_number_us_formatter.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
import 'package:app/bases/widget/counter_fields.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field_miles_dec.dart';
import 'package:app/bases/widget/delete_confirmation_dialog.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/bases/widget/message_helper.dart';
import 'package:app/bases/widget/search_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:app/presentation/options/currencies/currencies_service.dart';
import 'package:app/presentation/options/material_types/material_types_model.dart';
import 'package:app/presentation/options/material_types/material_types_service.dart';
import 'package:app/presentation/options/measurement_units/measurement_units_service.dart';
import 'package:app/presentation/options/packaging_types/packaging_types_model.dart';
import 'package:app/presentation/options/product_specifications/product_specifications_validators.dart';
import 'package:app/presentation/options/product_specifications/product_specifications_search_page.dart';
import 'package:app/presentation/searchs_administrative_divisions/searchs_administrative_divisions_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/presentation/options/packaging_types/packaging_types_service.dart';
import 'package:app/presentation/options/products/products_service.dart';
import 'package:app/presentation/options/brands/brands_service.dart';
import 'package:app/presentation/options/colors/colors_service.dart';
import 'product_specifications_model.dart';
import 'product_specifications_service.dart';

// 2. CONSTANTES
final _textStrings = const ProductSpecificationsStrings();

class ProductSpecificationsPage extends StatefulWidget {
  const ProductSpecificationsPage({super.key});

  @override
  State<ProductSpecificationsPage> createState() =>
      _ProductSpecificationsPageState();
}

class _ProductSpecificationsPageState extends State<ProductSpecificationsPage>
    with SingleTickerProviderStateMixin {
  final ProductSpecificationsService _service = ProductSpecificationsService();

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _massController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _administrativeDivisionsSearchController =
      TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  final _validators = ProductSpecificationsValidators();

  String? _descriptionError;
  String? _lengthError;
  String? _widthError;
  String? _heightError;
  String? _massError;
  String? _priceError;
  ProductSpecificationsModel? _editingProductSpecifications;
  List<ProductSpecificationsModel> _productSpecifications = [];
  List<ProductSpecificationsModel> _filteredProductSpecifications = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _productError;
  String? _packagingTypeError;
  String? _umDimensionError;
  String? _umMassError;
  String? _brandError;
  String? _colorError;
  String? _currencyError;

  // Add these new variables to your state class
  List<MaterialTypesModel> _newMaterialTypesList = [];
  bool _newIsLoadingMaterialTypes = true;
  Map<int, String> _newPackagingTypeDisplayMap = {};

  // Dropdown fields
  int? _selectedProductId;
  String? _selectedProduct;
  List<String> _products = [];
  List<Product> _productsList = [];
  bool _isLoadingProducts = true;

  int? _selectedPackagingTypeId;
  String? _selectedPackagingType;
  List<String> _packagingTypes = [];
  List<PackagingType> _packagingTypesList = [];
  bool _isLoadingPackagingTypes = true;

  int? _selectedDimensionUnitId;
  String? _selectedDimensionUnit;
  List<String> _dimensionUnits = [];
  List<MeasurementUnitDimension> _dimensionUnitsList = [];
  bool _isLoadingDimensionUnits = true;

  int? _selectedMassUnitId;
  String? _selectedMassUnit;
  List<String> _massUnits = [];
  List<MeasurementUnitMass> _massUnitsList = [];
  bool _isLoadingMassUnits = true;

  int? _selectedBrandId;
  String? _selectedBrand;
  List<String> _brands = [];
  List<Brand> _brandsList = [];
  bool _isLoadingBrands = true;

  int? _selectedColorId;
  String? _selectedColor;
  List<String> _colors = [];
  List<Color> _colorsList = [];
  bool _isLoadingColors = true;

  int? _selectedCurrencyId;
  String? _selectedCurrency;
  List<String> _currencies = [];
  List<Currency> _currenciesList = [];
  bool _isLoadingCurrencies = true;

  int _selectedAdministrativeDivisionsId = 0;
  String? _administrativeDivisionsNameError;

  // Tab controller
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProductSpecifications();
    _loadProductsList();
    _loadPackagingTypesList();
    _loadDimensionUnitsList();
    _loadMassUnitsList();
    _loadBrandsList();
    _loadColorsList();
    _loadCurrenciesList();
    _searchController.addListener(_filterProductSpecifications);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _massController.dispose();
    _priceController.dispose();
    _administrativeDivisionsSearchController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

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
                      SearchField(
                        controller: _searchController,
                        labelText: _textStrings.search,
                        onFilter: _filterProductSpecifications,
                      ),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      // Tab bar mejorado
                      Container(
                        height: 45,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: TabBar(
                          controller: _tabController,
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.black,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: AppConst.primaryLightGreen,
                          ),
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 1,
                            vertical: 1,
                          ),
                          tabs: [
                            Tab(
                              text: _textStrings.basicInfo,
                              iconMargin: EdgeInsets.zero,
                            ),
                            Tab(
                              text: _textStrings.dimensionsInfo,
                              iconMargin: EdgeInsets.zero,
                            ),
                            Tab(
                              text: _textStrings.additionalInfo,
                              iconMargin: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                      //RMUNOZ CAMBIAR
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      // Tab bar view mejorado
                      SizedBox(
                        height: 350, //Tamaño sopmbra gris
                        child: NotificationListener<
                          OverscrollIndicatorNotification
                        >(
                          onNotification: (notification) {
                            notification.disallowIndicator();
                            return true;
                          },
                          child: TabBarView(
                            controller: _tabController,
                            physics: const ClampingScrollPhysics(),
                            children: [
                              // Primer tab - Basic Information
                              ListView(
                                shrinkWrap: true,
                                physics: const ClampingScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 16),
                                children: [
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  _buildProductDropdown(),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  _buildDescriptionField(),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  _buildPackagingTypeDropdown(),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                ],
                              ),

                              // Segundo tab - Dimensions Information
                              ListView(
                                shrinkWrap: true,
                                physics: const ClampingScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 16),

                                children: [
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  _buildDimensionUnitDropdown(),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  Row(
                                    children: [
                                      Expanded(child: _buildLengthField()),
                                      const SizedBox(
                                        width: AppConst.spaceSizedBox10,
                                      ),
                                      Expanded(child: _buildWidthField()),
                                      const SizedBox(
                                        width: AppConst.spaceSizedBox10,
                                      ),
                                      Expanded(child: _buildHeightField()),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 225,
                                        child: _buildMassUnitDropdown(),
                                      ),
                                      const SizedBox(
                                        width: AppConst.spaceSizedBox10,
                                      ),
                                      Expanded(child: _buildMassField()),
                                    ],
                                  ),
                                ],
                              ),

                              // Tercer tab - Additional Information
                              ListView(
                                shrinkWrap: true,
                                physics: const ClampingScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 16),
                                children: [
                                  _buildSearchAdministrativeDivisions(),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  _buildBrandDropdown(),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  _buildColorDropdown(),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 225,
                                        child: _buildCurrencyDropdown(),
                                      ),
                                      const SizedBox(
                                        width: AppConst.spaceSizedBox10,
                                      ),
                                      Expanded(child: _buildPriceField()),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: AppConst.spaceSizedBox10,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: _buildProductSpecificationsList(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductDropdown() {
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
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.shopping_bag,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noProductsAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.product,
      items: _products,
      value: _selectedProduct,
      errorText: _productError,
      onChanged: (value) {
        setState(() {
          _selectedProduct = value;
          _selectedProductId =
              _productsList.firstWhere((type) => type.nombreCorto == value).id;
        });
        _validators.validateIdProduct(_selectedProductId ?? 0);
      },
      prefixIcon: Icons.shopping_bag,
      iconSize: 24,
    );
  }

  Widget _buildDescriptionField() {
    return CustomTextField(
      controller: _descriptionController,
      label: _textStrings.description,
      icon: Icons.description,
      errorText: _descriptionError,
      onChanged: _validators.validateDescription,
      maxLength: 128,
    );
  }

  Widget _buildPackagingTypeDropdown() {
    if (_isLoadingPackagingTypes || _newIsLoadingMaterialTypes) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_packagingTypes.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.inventory,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noPackagingTypesAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.packagingType,
      items: _packagingTypes,
      value: _selectedPackagingType,
      errorText: _packagingTypeError,
      onChanged: (value) {
        setState(() {
          _selectedPackagingType = value;

          final entry = _newPackagingTypeDisplayMap.entries.firstWhere(
            (entry) => entry.value == value,
            orElse: () => MapEntry(0, ''),
          );

          if (entry.key != 0) {
            _selectedPackagingTypeId = entry.key;
          }
        });

        _validators.validateIdTipoEmpaque(_selectedPackagingTypeId ?? 0);
      },
      prefixIcon: Icons.inventory,
      iconSize: 24,
    );
  }

  Widget _buildDimensionUnitDropdown() {
    if (_isLoadingDimensionUnits) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_dimensionUnits.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.straighten,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noDimensionUnitsAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.dimensionUnit,
      items: _dimensionUnits,
      value: _selectedDimensionUnit,
      errorText: _umDimensionError,
      onChanged: (value) {
        setState(() {
          _selectedDimensionUnit = value;
          _selectedDimensionUnitId =
              _dimensionUnitsList
                  .firstWhere((type) => type.descripcion == value)
                  .id;
        });
        _validators.validateIdUmDimension(_selectedDimensionUnitId ?? 0);
      },
      prefixIcon: Icons.straighten,
      iconSize: 24,
    );
  }

  Widget _buildLengthField() {
    return CustomTextFieldMilesDec(
      controller: _lengthController,
      label: _textStrings.length,
      //icon: Icons.open_in_full,
      iconSize: 20, // <-- Tamaño personalizado
      errorText: _lengthError,
      onChanged: (value) {
        _validators.validateLength(value);
      },
    );
  }

  Widget _buildWidthField() {
    return CustomTextFieldMilesDec(
      controller: _widthController,
      label: _textStrings.width,
      //icon: Icons.width_full,
      iconSize: 20, // <-- Tamaño personalizado
      errorText: _widthError,
      onChanged: (value) {
        _validators.validateWidth(value);
      },
    );
  }

  Widget _buildHeightField() {
    return CustomTextFieldMilesDec(
      controller: _heightController,
      label: _textStrings.height,
      //icon: Icons.height,
      iconSize: 20, // <-- Tamaño personalizado
      errorText: _heightError,
      onChanged: (value) {
        _validators.validateHeight(value);
      },
    );
  }

  Widget _buildMassUnitDropdown() {
    if (_isLoadingMassUnits) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_massUnits.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.straighten_sharp,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noMassUnitsAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.massUnit,
      items: _massUnits,
      value: _selectedMassUnit,
      errorText: _umMassError,
      onChanged: (value) {
        setState(() {
          _selectedMassUnit = value;
          _selectedMassUnitId =
              _massUnitsList.firstWhere((type) => type.descripcion == value).id;
        });
        _validators.validateIdUmMass(_selectedMassUnitId ?? 0);
      },
      prefixIcon: Icons.straighten_sharp,
      iconSize: 24,
    );
  }

  Widget _buildMassField() {
    return CustomTextFieldMilesDec(
      controller: _massController,
      label: _textStrings.mass,
      //icon: Icons.line_weight,
      iconSize: 20, // <-- Tamaño personalizado
      errorText: _massError,
      onChanged: (value) {
        _validators.validateMass(value);
      },
    );
  }

  Widget _buildSearchAdministrativeDivisions() {
    return ProductSpecificationsSearchPage(
      controller: _administrativeDivisionsSearchController,
      errorText: _administrativeDivisionsNameError,
      onSearchChanged: _onSearchAdministrativeDivisionsChanged,
      onItemSelected: (id) {
        setState(() {
          _selectedAdministrativeDivisionsId = id;
          _administrativeDivisionsNameError = null;
        });
      },
      fetchSearchFunction: fetchSearchAdministrativeDivisions,
      fetchByIdFunction: fetchSearchAdministrativeDivisionsByIdMunicipality,
    );
  }

  Widget _buildBrandDropdown() {
    if (_isLoadingBrands) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_brands.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.branding_watermark,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noBrandsAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.brand,
      items: _brands,
      value: _selectedBrand,
      errorText: _brandError,
      onChanged: (value) {
        setState(() {
          _selectedBrand = value;
          _selectedBrandId =
              _brandsList.firstWhere((type) => type.descripcion == value).id;
        });
        _validators.validateIdMarca(_selectedBrandId ?? 0);
      },
      prefixIcon: Icons.branding_watermark,
      iconSize: 24,
    );
  }

  Widget _buildColorDropdown() {
    if (_isLoadingColors) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_colors.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.color_lens,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noColorsAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.color,
      items: _colors,
      value: _selectedColor,
      errorText: _colorError,
      onChanged: (value) {
        setState(() {
          _selectedColor = value;
          _selectedColorId =
              _colorsList.firstWhere((type) => type.descripcion == value).id;
        });
        _validators.validateIdColor(_selectedColorId ?? 0);
      },
      prefixIcon: Icons.color_lens,
      iconSize: 24,
    );
  }

  Widget _buildCurrencyDropdown() {
    if (_isLoadingCurrencies) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_currencies.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppConst.primaryLightGreen),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.price_change,
                  size: 24,
                  color: AppConst.primaryLightGreen,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _textStrings.noCurrenciesAvailable,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, size: 24, color: Colors.grey),
              ],
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: _textStrings.currency,
      items:
          _currenciesList
              .map((currency) => _formatCurrencyItem(currency))
              .toList(),
      value:
          _selectedCurrency != null
              ? _formatCurrencyItem(
                _currenciesList.firstWhere(
                  (c) => c.descripcion == _selectedCurrency,
                ),
              )
              : null,
      errorText: _currencyError,
      onChanged: (value) {
        setState(() {
          _selectedCurrency =
              _currenciesList
                  .firstWhere((c) => _formatCurrencyItem(c) == value)
                  .descripcion;
          _selectedCurrencyId =
              _currenciesList
                  .firstWhere((c) => _formatCurrencyItem(c) == value)
                  .id;
        });
        _validators.validateIdMoneda(_selectedCurrencyId ?? 0);
      },
      prefixIcon: Icons.price_change,
      iconSize: 24,
    );
  }

  String _formatCurrencyItem(Currency currency) {
    return "${currency.descripcion} (${currency.simbolo}) - ${currency.codigoIso4217}";
  }

  Widget _buildPriceField() {
    return CustomTextFieldMilesDec(
      controller: _priceController,
      label: _textStrings.price,
      icon: Icons.attach_money,
      errorText: _priceError,
      onChanged: (value) {
        _validators.validatePrice(value);
      },
    );
  }

  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingProductSpecifications != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveProductSpecifications,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  Widget _buildCounter() {
    return ResultsCounter(
      count: _filteredProductSpecifications.length,
      resultsText: _textStrings.results,
    );
  }

  Widget _buildProductSpecificationsList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredProductSpecifications.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.isEmpty
              ? _textStrings.noListAvailable
              : _textStrings.noResults,
          style: const TextStyle(fontSize: 16),
        ),
      );
    }

    return Container(
      height: containerHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[100],
      ),
      margin: const EdgeInsets.only(bottom: 20),
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _scrollController,
          itemCount: _filteredProductSpecifications.length,
          itemBuilder: (context, index) {
            final productSpec = _filteredProductSpecifications[index];

            // Búsquedas asociadas
            final product = _productsList.firstWhere(
              (type) => type.id == productSpec.idProduct,
              orElse: () => Product(id: 0, codigo: '', nombreCorto: ''),
            );

            final packagingType = _packagingTypesList.firstWhere(
              (type) => type.id == productSpec.idPackagingType,
              orElse:
                  () => PackagingType(
                    id: 0,
                    codigo: '',
                    descripcion: '',
                    idMaterialType: 0,
                  ),
            );

            final dimensionUnit = _dimensionUnitsList.firstWhere(
              (type) => type.id == productSpec.idUmDimension,
              orElse:
                  () => MeasurementUnitDimension(
                    id: 0,
                    codigo: '',
                    descripcion: '',
                    simbolo: '',
                  ),
            );

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
              ),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                minLeadingWidth: 30,
                minVerticalPadding: 8,
                title: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                    ), // Estilo base para todos los TextSpan
                    children: [
                      TextSpan(text: productSpec.description),
                      TextSpan(
                        text: AppConst.stringSeparator,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                        ), // Estilo explícito
                      ),
                      TextSpan(
                        text: '(${product.nombreCorto})',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                subtitle: RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                    children: [
                      TextSpan(
                        text:
                            '${_textStrings.packagingType}: ${packagingType.descripcion}',
                      ),
                      TextSpan(text: AppConst.stringSeparator),
                      TextSpan(
                        text:
                            '${DecimalNumberUSFormatter.formatToUSNumberString(productSpec.valueLength.toString())}L x '
                            '${DecimalNumberUSFormatter.formatToUSNumberString(productSpec.valueWidth.toString())}W x '
                            '${DecimalNumberUSFormatter.formatToUSNumberString(productSpec.valueHeight.toString())}H '
                            '(${dimensionUnit.simbolo})',
                      ),
                    ],
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.blue,
                        size: 25,
                      ),
                      onPressed: () => _editProductSpecifications(productSpec),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 25,
                      ),
                      onPressed:
                          productSpec.id != null
                              ? () =>
                                  _deleteProductSpecifications(productSpec.id!)
                              : null,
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

  bool get _isFormValid {
    return _descriptionError == null &&
        _lengthError == null &&
        _widthError == null &&
        _heightError == null &&
        _massError == null &&
        _priceError == null &&
        _descriptionController.text.isNotEmpty &&
        _lengthController.text.isNotEmpty &&
        _widthController.text.isNotEmpty &&
        _heightController.text.isNotEmpty &&
        _massController.text.isNotEmpty &&
        _priceController.text.isNotEmpty &&
        _selectedProductId != null &&
        _selectedProductId != 0 &&
        _selectedPackagingTypeId != null &&
        _selectedPackagingTypeId != 0 &&
        _selectedDimensionUnitId != null &&
        _selectedDimensionUnitId != 0 &&
        _selectedMassUnitId != null &&
        _selectedMassUnitId != 0 &&
        _selectedBrandId != null &&
        _selectedBrandId != 0 &&
        _selectedColorId != null &&
        _selectedColorId != 0 &&
        _selectedCurrencyId != null &&
        _selectedCurrencyId != 0;
  }

  // Helper methods
  void _clearForm() {
    setState(() {
      _editingProductSpecifications = null;
      _selectedProduct = null;
      _selectedProductId = null;
      _selectedPackagingType = null;
      _selectedPackagingTypeId = null;
      _selectedDimensionUnit = null;
      _selectedDimensionUnitId = null;
      _descriptionController.clear();

      _lengthController.clear();
      _widthController.clear();
      _heightController.clear();
      _selectedMassUnit = null;
      _selectedMassUnitId = null;
      _massController.clear();
      _selectedBrand = null;
      _selectedBrandId = null;
      _selectedColor = null;
      _selectedColorId = null;
      _selectedCurrency = null;
      _selectedCurrencyId = null;
      _priceController.clear();
      _descriptionError = null;

      _lengthError = null;
      _widthError = null;
      _heightError = null;
      _massError = null;
      _priceError = null;

      // Limpiar campos de divisiones administrativas
      _administrativeDivisionsSearchController.clear();
      _selectedAdministrativeDivisionsId = 0;
      _administrativeDivisionsNameError = null;
    });
  }

  void _editProductSpecifications(
    ProductSpecificationsModel productSpecifications,
  ) {
    final products = _productsList.firstWhere(
      (type) => type.id == productSpecifications.idProduct,
      orElse: () => Product(id: 0, codigo: '', nombreCorto: ''),
    );

    final packagingTypes = _packagingTypesList.firstWhere(
      (type) => type.id == productSpecifications.idPackagingType,
      orElse:
          () => PackagingType(
            id: 0,
            codigo: '',
            descripcion: '',
            idMaterialType: 0,
          ),
    );

    final dimensionUnits = _dimensionUnitsList.firstWhere(
      (type) => type.id == productSpecifications.idUmDimension,
      orElse:
          () => MeasurementUnitDimension(
            id: 0,
            codigo: '',
            descripcion: '',
            simbolo: '',
          ),
    );

    final massUnits = _massUnitsList.firstWhere(
      (type) => type.id == productSpecifications.idUmMass,
      orElse:
          () => MeasurementUnitMass(
            id: 0,
            codigo: '',
            descripcion: '',
            simbolo: '',
          ),
    );

    final brands = _brandsList.firstWhere(
      (type) => type.id == productSpecifications.idBrand,
      orElse: () => Brand(id: 0, codigo: '', descripcion: ''),
    );

    final colors = _colorsList.firstWhere(
      (type) => type.id == productSpecifications.idColor,
      orElse: () => Color(id: 0, codigo: '', descripcion: ''),
    );

    final currencies = _currenciesList.firstWhere(
      (type) => type.id == productSpecifications.idCurrency,
      orElse:
          () => Currency(
            id: 0,
            codigo: '',
            descripcion: '',
            codigoIso4217: '',
            simbolo: '',
            separadorMiles: '',
            separadorDecimales: '',
            cantidadDecimales: 0,
            posicion: '',
          ),
    );

    //rmunoz

    fetchSearchAdministrativeDivisionsByIdMunicipality(
          productSpecifications.idMunicipality,
        )
        .then((administrativeDivisions) {
          if (!mounted) return;
          setState(() {
            if (administrativeDivisions.isNotEmpty) {
              _administrativeDivisionsSearchController.text =
                  administrativeDivisions.first.displayLocation;
              _selectedAdministrativeDivisionsId =
                  administrativeDivisions.first.idAdministativeDivision;
            }
          });
        })
        .catchError((e) {
          Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
          if (!mounted) return;
        });

    /////

    setState(() {
      _editingProductSpecifications = productSpecifications;

      _selectedProductId = products.id;
      _selectedProduct = products.nombreCorto;

      _selectedPackagingTypeId = packagingTypes.id;
      _selectedPackagingType =
          _newPackagingTypeDisplayMap[packagingTypes.id] ??
          packagingTypes.descripcion;

      _selectedDimensionUnitId = dimensionUnits.id;
      _selectedDimensionUnit = dimensionUnits.descripcion;

      _descriptionController.text = productSpecifications.description;

      _lengthController.text = DecimalNumberUSFormatter.formatToUSNumberString(
        productSpecifications.valueLength.toString(),
      );
      _widthController.text = DecimalNumberUSFormatter.formatToUSNumberString(
        productSpecifications.valueWidth.toString(),
      );
      _heightController.text = DecimalNumberUSFormatter.formatToUSNumberString(
        productSpecifications.valueHeight.toString(),
      );

      _selectedMassUnitId = massUnits.id;
      _selectedMassUnit = massUnits.descripcion;

      _massController.text = DecimalNumberUSFormatter.formatToUSNumberString(
        productSpecifications.valueMass.toString(),
      );

      _selectedBrandId = brands.id;
      _selectedBrand = brands.descripcion;

      _selectedColorId = colors.id;
      _selectedColor = colors.descripcion;

      _selectedCurrencyId = currencies.id;
      _selectedCurrency = currencies.descripcion;

      _priceController.text = DecimalNumberUSFormatter.formatToUSNumberString(
        productSpecifications.valuePrice.toString(),
      );
    });

    Scrollable.ensureVisible(context);
  }

  void _filterProductSpecifications() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProductSpecifications =
          _productSpecifications.where((element) {
            return element.idProduct.toString().contains(query) ||
                element.description.toLowerCase().contains(query) ||
                element.idPackagingType.toString().contains(query) ||
                element.idUmDimension.toString().contains(query) ||
                element.valueLength.toString().contains(query) ||
                element.valueWidth.toString().contains(query) ||
                element.valueHeight.toString().contains(query) ||
                element.idUmMass.toString().contains(query) ||
                element.valueMass.toString().contains(query) ||
                element.idBrand.toString().contains(query) ||
                element.idColor.toString().contains(query) ||
                element.idCurrency.toString().contains(query) ||
                element.valuePrice.toString().contains(query);
          }).toList();
    });
  }

  void _onSearchAdministrativeDivisionsChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    if (query.isEmpty) {
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;

      try {
        if (!mounted) return;
      } catch (e) {
        Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
        if (!mounted) return;
      }

      _validateAdministrativeDivisionsName(query);
    });
  }

  void _validateAdministrativeDivisionsName(String value) {
    setState(() {
      _administrativeDivisionsNameError =
          FormValidators.validateAdministrativeDivisionsName(
            value,
            isRequired: true,
          );
    });
  }

  Future<void> _loadProductsList() async {
    try {
      setState(() => _isLoadingProducts = true);

      final products = await ProductsService().fetchProducts();
      setState(() {
        _productsList =
            products
                .map(
                  (e) => Product(
                    id: e.id ?? 0,
                    codigo: e.code,
                    nombreCorto: e.nameShort,
                  ),
                )
                .toList();
        _products = products.map((type) => type.nameShort).toList();
        _isLoadingProducts = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingProducts = false);
      MessageHelper.showError(_textStrings.fetchProductsFailed, e.toString());
    }
  }

  Future<void> _loadPackagingTypesList() async {
    try {
      setState(() {
        _isLoadingPackagingTypes = true;
        _newIsLoadingMaterialTypes = true;
      });

      final results = await Future.wait([
        PackagingTypesService().fetchPackagingTypes(0),
        MaterialTypesService().fetchMaterialTypes(0),
      ]);

      final packagingTypes = results[0] as List<PackagingTypesModel>;
      final rawMaterialTypes = results[1] as List<MaterialTypesModel>;

      _newMaterialTypesList =
          rawMaterialTypes.map((e) {
            return MaterialTypesModel(
              id: e.id ?? 0,
              code: e.code,
              description: e.description,
            );
          }).toList();

      final newMaterialTypeMap = <int, String>{};
      for (var type in _newMaterialTypesList) {
        if (type.id != null) {
          newMaterialTypeMap[type.id!] = type.description;
        }
      }

      final newUniqueDescriptions = <String, int>{};
      _newPackagingTypeDisplayMap = {};

      setState(() {
        _packagingTypesList =
            packagingTypes.map((e) {
              final newPackagingType = PackagingType(
                id: e.id ?? 0,
                codigo: e.code,
                descripcion: e.description,
                idMaterialType: e.idMaterialType,
              );

              final newOriginalDesc = newPackagingType.descripcion;
              String newDisplayText = newOriginalDesc;

              final newMaterialTypeDesc =
                  newMaterialTypeMap[newPackagingType.idMaterialType] ?? '';

              if (newMaterialTypeDesc.isNotEmpty) {
                newDisplayText = '$newOriginalDesc ($newMaterialTypeDesc)';
              }

              if (newUniqueDescriptions.containsKey(newDisplayText)) {
                newDisplayText = '$newDisplayText (ID: ${newPackagingType.id})';
              } else {
                newUniqueDescriptions[newDisplayText] = newPackagingType.id;
              }

              _newPackagingTypeDisplayMap[newPackagingType.id] = newDisplayText;
              return newPackagingType;
            }).toList();

        _packagingTypes =
            _packagingTypesList
                .map(
                  (type) =>
                      _newPackagingTypeDisplayMap[type.id] ?? type.descripcion,
                )
                .toList();

        _isLoadingPackagingTypes = false;
        _newIsLoadingMaterialTypes = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() {
        _isLoadingPackagingTypes = false;
        _newIsLoadingMaterialTypes = false;
      });
      MessageHelper.showError(
        _textStrings.fetchPackagingTypeFailed,
        e.toString(),
      );
    }
  }

  Future<void> _loadDimensionUnitsList() async {
    try {
      setState(() => _isLoadingDimensionUnits = true);

      final units = await MeasurementUnitsService().fetchMeasurementUnits(1);
      setState(() {
        _dimensionUnitsList =
            units
                .map(
                  (e) => MeasurementUnitDimension(
                    id: e.id ?? 0,
                    codigo: e.code,
                    descripcion: e.description,
                    simbolo: e.symbol,
                  ),
                )
                .toList();
        _dimensionUnits = units.map((type) => type.description).toList();
        _isLoadingDimensionUnits = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingDimensionUnits = false);
      MessageHelper.showError(
        _textStrings.fetchMeasurementUnitFailed,
        e.toString(),
      );
    }
  }

  Future<void> _loadMassUnitsList() async {
    try {
      setState(() => _isLoadingMassUnits = true);

      final units = await MeasurementUnitsService().fetchMeasurementUnits(2);
      setState(() {
        _massUnitsList =
            units
                .map(
                  (e) => MeasurementUnitMass(
                    id: e.id ?? 0,
                    codigo: e.code,
                    descripcion: e.description,
                    simbolo: e.symbol,
                  ),
                )
                .toList();
        _massUnits = units.map((type) => type.description).toList();
        _isLoadingMassUnits = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingMassUnits = false);
      MessageHelper.showError(
        _textStrings.fetchMeasurementUnitFailed,
        e.toString(),
      );
    }
  }

  Future<void> _loadBrandsList() async {
    try {
      setState(() => _isLoadingBrands = true);

      final brands = await BrandsService().fetchBrands();
      setState(() {
        _brandsList =
            brands
                .map(
                  (e) => Brand(
                    id: e.id ?? 0,
                    codigo: e.code,
                    descripcion: e.description,
                  ),
                )
                .toList();
        _brands = brands.map((type) => type.description).toList();
        _isLoadingBrands = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingBrands = false);
      MessageHelper.showError(_textStrings.fetchBrandsFailed, e.toString());
    }
  }

  Future<void> _loadColorsList() async {
    try {
      setState(() => _isLoadingColors = true);

      final colors = await ColorsService().fetchColors();
      setState(() {
        _colorsList =
            colors
                .map(
                  (e) => Color(
                    id: e.id ?? 0,
                    codigo: e.code,
                    descripcion: e.description,
                  ),
                )
                .toList();
        _colors = colors.map((type) => type.description).toList();
        _isLoadingColors = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingColors = false);
      MessageHelper.showError(_textStrings.fetchColorFailed, e.toString());
    }
  }

  Future<void> _loadCurrenciesList() async {
    try {
      setState(() => _isLoadingCurrencies = true);

      final currencies = await CurrenciesService().fetchCurrencies();
      setState(() {
        _currenciesList =
            currencies
                .map(
                  (e) => Currency(
                    id: e.id ?? 0,
                    codigo: e.code,
                    descripcion: e.description,
                    codigoIso4217: e.iso4217Code,
                    simbolo: e.symbol,
                    separadorMiles: e.thousandsSeparator,
                    separadorDecimales: e.decimalSeparator,
                    cantidadDecimales: e.decimalPlaces,
                    posicion: e.symbolPosition,
                  ),
                )
                .toList();
        _currencies = currencies.map((type) => type.description).toList();
        _isLoadingCurrencies = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoadingCurrencies = false);
      MessageHelper.showError(_textStrings.fetchCurrenciesFailed, e.toString());
    }
  }

  // Data methods
  Future<void> _loadProductSpecifications() async {
    try {
      setState(() => _isLoading = true);

      final productSpecifications = await _service.fetchProductSpecifications();

      setState(() {
        _productSpecifications = productSpecifications;
        _filteredProductSpecifications = List.from(_productSpecifications);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  Future<void> _saveProductSpecifications() async {
    _validators.validateLength(_lengthController.text);
    _validators.validateWidth(_widthController.text);
    _validators.validateHeight(_heightController.text);
    _validators.validateMass(_massController.text);
    _validators.validatePrice(_priceController.text);
    _validateAdministrativeDivisionsName(
      _administrativeDivisionsSearchController.text,
    );
    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final productSpecifications = ProductSpecificationsModel(
        id: _editingProductSpecifications?.id,
        idProduct: _selectedProductId ?? 0,
        description: _descriptionController.text,
        idPackagingType: _selectedPackagingTypeId ?? 0,
        idUmDimension: _selectedDimensionUnitId ?? 0,

        valueLength: DecimalNumberUSFormatter.parseUSDecimal(
          _lengthController.text,
        ),
        valueWidth: DecimalNumberUSFormatter.parseUSDecimal(
          _widthController.text,
        ),
        valueHeight: DecimalNumberUSFormatter.parseUSDecimal(
          _heightController.text,
        ),
        idUmMass: _selectedMassUnitId ?? 0,
        valueMass: DecimalNumberUSFormatter.parseUSDecimal(
          _massController.text,
        ),
        idBrand: _selectedBrandId ?? 0,
        idColor: _selectedColorId ?? 0,
        idCurrency: _selectedCurrencyId ?? 0,
        valuePrice: DecimalNumberUSFormatter.parseUSDecimal(
          _priceController.text,
        ),
        idMunicipality: _selectedAdministrativeDivisionsId,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response =
          _editingProductSpecifications == null
              ? await _service.createProductSpecifications(
                productSpecifications,
              )
              : await _service.updateProductSpecifications(
                productSpecifications,
              );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadProductSpecifications();
        _clearForm();
        MessageHelper.showSuccess(
          _textStrings.success,
          _editingProductSpecifications == null
              ? _textStrings.createdSuccess
              : _textStrings.updatedSuccess,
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

  Future<void> _deleteProductSpecifications(int id) async {
    final confirmed = await showDeleteConfirmationDialog(
      pageName: _textStrings.pageName,
    );
    if (confirmed != true) return;

    try {
      final response = await _service.deleteProductSpecifications(id);
      if (response.statusCode == 200) {
        _loadProductSpecifications();
        MessageHelper.showSuccess(
          _textStrings.success,
          _textStrings.deletedSuccess,
        );
      } else {
        throw Exception('${_textStrings.deletedError} ${response.statusCode}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      MessageHelper.showError(_textStrings.errorDeleting, e.toString());
    }
  }
}
