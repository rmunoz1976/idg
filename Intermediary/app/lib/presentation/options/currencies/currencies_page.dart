// 1. IMPORTACIONES
import 'dart:async';
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/bases/widget/action_buttons.dart';
import 'package:app/bases/widget/counter_fields.dart';
import 'package:app/bases/widget/custom_dropdown_button_form_field.dart';
import 'package:app/bases/widget/delete_confirmation_dialog.dart';
import 'package:app/bases/widget/message_helper.dart';
import 'package:app/bases/widget/search_field.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/searchs_currencies_countries/search_currencies_countries_model.dart';
import 'package:app/presentation/searchs_currencies_countries/search_currencies_countries_service.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/base_form_page.dart';
import 'package:app/bases/widget/custom_text_field.dart';
import 'package:app/bases/widget/form_container.dart';
import 'package:app/bases/widget/form_validators.dart';
import 'package:app/core/services/storage_service.dart';
import 'currencies_model.dart';
import 'currencies_service.dart';

// 2. CONSTANTES
final _textStrings = const CurrenciesStrings();

/// Página para la gestión de monedas, permite crear, editar, eliminar y listar monedas.
/// También incluye funcionalidad de búsqueda y selección de monedas predefinidas.
class CurrenciesPage extends StatefulWidget {
  const CurrenciesPage({super.key});

  @override
  State<CurrenciesPage> createState() => _CurrenciesPageState();
}

// 2. ESTADO DEL WIDGET
class _CurrenciesPageState extends State<CurrenciesPage> {
  // 3. SERVICIOS
  final CurrenciesService _service = CurrenciesService();

  // 4. CONTROLADORES
  final ScrollController _scrollController = ScrollController();

  final TextEditingController _currenciesCountriesSearchController =
      TextEditingController();

  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _symbolController = TextEditingController();
  final TextEditingController _iso4217CodeController = TextEditingController();
  final TextEditingController _thousandsSeparatorController =
      TextEditingController();
  final TextEditingController _decimalSeparatorController =
      TextEditingController();
  final TextEditingController _decimalPlacesController =
      TextEditingController();
  final TextEditingController _symbolPositionController =
      TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // 5. VARIABLES

  String? _codeError;
  String? _descriptionError;
  String? _symbolError;
  String? _iso4217CodeError;
  CurrenciesModel? _editingCurrencies;
  List<CurrenciesModel> _currencies = [];
  List<CurrenciesModel> _filteredCurrencies = [];
  bool _isLoading = true;
  bool _isSaving = false;
  int? _selectedCurrencyId;
  int? _selectedCountryId;

  List<SearchCurrenciesCountries> _currenciesCountries = [];
  bool _isSearchingCurrenciesCountries = false;
  String? _currenciesCountriesNameError;
  bool _hasCurrenciesCountriesLoaded = false;
  Timer? _debounce;

  // 6. MÉTODOS DE CICLO DE VIDA
  @override
  void initState() {
    super.initState();
    //  _loadCurrencyOptions();
    _loadCurrencies();
    _searchController.addListener(_filterCurrencies);
  }

  @override
  void dispose() {
    _currenciesCountriesSearchController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    _symbolController.dispose();
    _iso4217CodeController.dispose();
    _thousandsSeparatorController.dispose();
    _decimalSeparatorController.dispose();
    _decimalPlacesController.dispose();
    _symbolPositionController.dispose();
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
                      SearchField(
                        controller: _searchController,
                        labelText: _textStrings.search,
                        onFilter: _filterCurrencies,
                      ),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildSearchCurrenciesCountries(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildCodeField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildDescriptionField(),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      Row(
                        children: [
                          Expanded(child: _buildsymbolField()),
                          const SizedBox(width: AppConst.spaceSizedBox10),
                          Expanded(child: _buildIso4217CodeField()),
                          const SizedBox(width: AppConst.spaceSizedBox10),
                        ],
                      ),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      Row(
                        children: [
                          Expanded(child: _buildThousandsSeparatorField()),
                          const SizedBox(width: AppConst.spaceSizedBox10),
                          Expanded(child: _buildDecimalSeparatorField()),
                          const SizedBox(width: AppConst.spaceSizedBox10),
                        ],
                      ),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      Row(
                        children: [
                          Expanded(child: _buildDecimalPlacesField()),
                          const SizedBox(width: AppConst.spaceSizedBox10),
                          Expanded(child: _buildSymbolPositionField()),
                          const SizedBox(width: AppConst.spaceSizedBox10),
                        ],
                      ),
                      const SizedBox(height: AppConst.spaceSizedBox10),
                      _buildActionButtons(),
                    ],
                  ),
                  _buildCounter(),
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: _buildCurrenciesList(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchCurrenciesCountries() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          controller: _currenciesCountriesSearchController,
          label: _textStrings.nameCurrenciesCountries,
          hintText: _textStrings.hintCurrenciesCountries,
          prefixIcon: Icons.currency_exchange,
          suffixIcon: Icons.search,
          onChanged: (query) {
            if (query.isNotEmpty) {
              _hasCurrenciesCountriesLoaded = false;
            }
            if (_hasCurrenciesCountriesLoaded) {
            } else {}
            // Solo busca si hay 3 o más caracteres
            if (query.length >= 3) {
              _onSearchCurrenciesCountriesChanged(query);
            } else {
              setState(() {
                _currenciesCountries = [];
              });
            }
          },
          onTap: () {},
          errorText: _currenciesCountriesNameError,
        ),

        if (_isSearchingCurrenciesCountries)
          const Center(child: CircularProgressIndicator())
        else if (_currenciesCountries.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: 200,
              minHeight: 0,
            ), //rmunoz Limita la altura máxima a 200px

            child: ListView.builder(
              physics:
                  ClampingScrollPhysics(), // Para un scroll más suave //rmunoz nuevo
              shrinkWrap: true,
              itemCount: _currenciesCountries.length,
              itemBuilder: (context, index) {
                final currenciesCountries = _currenciesCountries[index];
                if (!_hasCurrenciesCountriesLoaded) {
                  return Padding(
                    // ← Envuelve el Card con Padding
                    padding: const EdgeInsets.only(
                      bottom: 0.9,
                    ), // ↓ Espacio entre Cards (ajusta este valor)
                    child: Card(
                      color: Colors.grey[900],
                      margin: EdgeInsets.only(
                        left: 10.0,
                        right: 10.0,
                        top: 0.0,
                        bottom: 5.0,
                      ), // rmunoz antes margin: EdgeInsets.zero
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: SizedBox(
                        height:
                            30, //rmunoz Aumenté ligeramente la altura para mejor tacto
                        width: double.infinity,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            setState(() {
                              _currenciesCountriesSearchController.text =
                                  currenciesCountries
                                      .displayCurrenciesCountries;
                              _currenciesCountries = [];
                              _currenciesCountriesNameError = null;
                              _fillFormWithCurrencyData(currenciesCountries);
                            });
                          },
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                currenciesCountries.displayCurrenciesCountries,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                overflow:
                                    TextOverflow
                                        .ellipsis, // Para texto largo // rmunoz nuevo
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ),
      ],
    );
  }

  /// Construye el campo para ingresar el código de la moneda
  Widget _buildCodeField() {
    return CustomTextField(
      controller: _codeController,
      label: _textStrings.code,
      icon: Icons.code,
      errorText: _codeError,
      onChanged: _validateCode,
      maxLength: 4,
    );
  }

  /// Construye el campo para ingresar la descripción de la moneda
  Widget _buildDescriptionField() {
    return CustomTextField(
      controller: _descriptionController,
      label: _textStrings.description,
      icon: Icons.description,
      errorText: _descriptionError,
      onChanged: _validateDescription,
      maxLength: 32,
    );
  }

  /// Construye el campo para ingresar el símbolo de la moneda
  Widget _buildsymbolField() {
    return CustomTextField(
      controller: _symbolController,
      label: _textStrings.symbol,
      icon: Icons.monetization_on,
      errorText: _symbolError,
      onChanged: _validatesymbol,
      maxLength: 8,
    );
  }

  /// Construye el campo para ingresar el código ISO 4217 de la moneda
  Widget _buildIso4217CodeField() {
    return CustomTextField(
      controller: _iso4217CodeController,
      label: _textStrings.iso4217Code,
      icon: Icons.numbers,
      errorText: _iso4217CodeError,
      onChanged: _validateiso4217Code,
      maxLength: 8,
    );
  }

  /// Construye el campo para ingresar el separador de miles
  Widget _buildThousandsSeparatorField() {
    return CustomTextField(
      controller: _thousandsSeparatorController,
      label: _textStrings.thousandsSeparator,
      icon: Icons.money,
      maxLength: 32,
    );
  }

  /// Construye el campo para ingresar el separador decimal
  Widget _buildDecimalSeparatorField() {
    return CustomTextField(
      controller: _decimalSeparatorController,
      label: _textStrings.decimalSeparator,
      icon: Icons.adjust,
      errorText: null,
      maxLength: 2,
    );
  }

  /// Construye el campo para ingresar el número de decimales
  Widget _buildDecimalPlacesField() {
    return CustomTextField(
      controller: _decimalPlacesController,
      label: _textStrings.decimalPlaces,
      icon: Icons.exposure,
      keyboardType: TextInputType.number,
      errorText: null,
      maxLength: 2,
    );
  }

  /// Construye el dropdown para seleccionar la posición del símbolo
  Widget _buildSymbolPositionField() {
    return CustomDropdownButtonFormField<String>(
      value:
          _symbolPositionController.text.isNotEmpty
              ? _symbolPositionController.text
              : 'IZQUIERDA',
      items: [
        DropdownMenuItem(
          value: 'IZQUIERDA',
          child: Text(
            _textStrings.beforeAmount,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        DropdownMenuItem(
          value: 'DERECHA',
          child: Text(
            _textStrings.afterAmount,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
      onChanged: (value) {
        setState(() {
          _symbolPositionController.text = value ?? 'IZQUIERDA';
        });
      },
      label: _textStrings.symbolPosition,
      prefixIcon: Icons.swap_horiz,
    );
  }

  /// Construye los botones de acción (limpiar, guardar/actualizar)
  Widget _buildActionButtons() {
    return ActionButtons(
      isSaving: _isSaving,
      isFormValid: _isFormValid,
      isEditing: _editingCurrencies != null,
      onClearPressed: _clearForm,
      onSavePressed: _saveCurrency,
      clearText: _textStrings.clear,
      saveText: _textStrings.save,
      updateText: _textStrings.update,
    );
  }

  /// Construye el contador de resultados
  Widget _buildCounter() {
    return ResultsCounter(
      count: _filteredCurrencies.length,
      resultsText: _textStrings.results,
    );
  }

  /// Construye la lista de monedas
  Widget _buildCurrenciesList() {
    const double itemHeight = 55.0;
    final int visibleItems = 6;
    final double containerHeight = itemHeight * visibleItems;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_filteredCurrencies.isEmpty) {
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
          itemCount: _filteredCurrencies.length,
          itemBuilder: (context, index) {
            final currency = _filteredCurrencies[index];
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
                title: Text(
                  currency.description,
                  style: const TextStyle(fontSize: 16),
                ),
                subtitle: Text(
                  '${_textStrings.code}: ${currency.code} | '
                  'Símbolo: ${currency.symbol} | '
                  'ISO: ${currency.iso4217Code}',
                  style: const TextStyle(fontSize: 14),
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
                      onPressed: () => _editCurrency(currency),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 25,
                      ),
                      onPressed:
                          currency.id != null
                              ? () => _deleteCurrency(currency.id!)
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

  // 8. MÉTODOS DE VALIDACIÓN
  void _validateCode(String value) {
    setState(() {
      _codeError = FormValidators.validateOkRequired(
        value,
        _textStrings.codeRequired,
        minLength: 1,
        maxLength: 4,
      );
    });
  }

  void _validateDescription(String value) {
    setState(() {
      _descriptionError = FormValidators.validateOkRequired(
        value,
        _textStrings.descriptionRequired,
        minLength: 1,
        maxLength: 32,
      );
    });
  }

  void _validatesymbol(String value) {
    setState(() {
      _symbolError = FormValidators.validateOkRequired(
        value,
        _textStrings.symbolRequired,
        minLength: 1,
        maxLength: 8,
      );
    });
  }

  void _validateiso4217Code(String value) {
    setState(() {
      _iso4217CodeError = FormValidators.validateOkRequired(
        value,
        _textStrings.iso4217CodeRequired,
        minLength: 1,
        maxLength: 8,
      );
    });
  }

  /// Verifica si el formulario es válido
  bool get _isFormValid {
    return _codeError == null &&
        _descriptionError == null &&
        _symbolError == null &&
        _iso4217CodeError == null &&
        _codeController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _thousandsSeparatorController.text.isNotEmpty &&
        _symbolController.text.isNotEmpty &&
        _iso4217CodeController.text.isNotEmpty;
  }

  // 9. MÉTODOS AUXILIARES
  /// Limpia el formulario y restablece los estados
  void _clearForm() {
    setState(() {
      _editingCurrencies = null;
      _codeController.clear();
      _descriptionController.clear();
      _thousandsSeparatorController.clear();
      _symbolController.clear();
      _iso4217CodeController.clear();
      _codeError = null;
      _descriptionError = null;
      _symbolError = null;
      _iso4217CodeError = null;

      _currenciesCountriesSearchController.clear();
      _currenciesCountriesSearchController.clear();
      _currenciesCountries = [];
      _currenciesCountriesNameError = null;
      _hasCurrenciesCountriesLoaded = false;
    });
  }

  /// Edita una moneda existente llenando el formulario con sus datos
  void _editCurrency(CurrenciesModel currency) {
    //rmunoz

    setState(() {
      _editingCurrencies = currency;
      _codeController.text = currency.code;
      _descriptionController.text = currency.description;
      _symbolController.text = currency.symbol;
      _iso4217CodeController.text = currency.iso4217Code;
      _thousandsSeparatorController.text = currency.thousandsSeparator;
      _decimalSeparatorController.text = currency.decimalSeparator;
      _decimalPlacesController.text = currency.decimalPlaces.toString();
      _symbolPositionController.text = currency.symbolPosition;
      _selectedCountryId = currency.idCountry;
    });
    Scrollable.ensureVisible(context);
  }

  void _onSearchCurrenciesCountriesChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    if (query.isEmpty) {
      setState(() => _currenciesCountries = []);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;

      setState(() => _isSearchingCurrenciesCountries = true);

      try {
        List<SearchCurrenciesCountries> currenciesCountries =
            await fetchSearchCurrenciesCountries(query);

        if (!mounted) return;

        setState(() {
          _currenciesCountries = currenciesCountries;
          _isSearchingCurrenciesCountries = false;
        });
      } catch (e) {
        Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
        if (!mounted) return;
        setState(() => _isSearchingCurrenciesCountries = false);
      }

      _validateCurrenciesCountries(query);
    });
  }

  void _validateCurrenciesCountries(String value) {
    setState(() {
      _currenciesCountriesNameError =
          FormValidators.validateCurrenciesCountriesName(
            value,
            isRequired: true,
          );
    });
  }

  /// Filtra la lista de monedas según el texto de búsqueda
  void _filterCurrencies() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCurrencies =
          _currencies.where((element) {
            return element.code.toLowerCase().contains(query) ||
                element.description.toLowerCase().contains(query) ||
                element.symbol.toLowerCase().contains(query) ||
                element.iso4217Code.toLowerCase().contains(query) ||
                element.thousandsSeparator.toLowerCase().contains(query);
          }).toList();
    });
  }

  // 10. MÉTODOS DE CARGA DE DATOS
  /// Carga la lista de monedas desde el servicio
  Future<void> _loadCurrencies() async {
    try {
      setState(() => _isLoading = true);
      final currencies = await _service.fetchCurrencies();

      setState(() {
        _currencies = currencies;
        _filteredCurrencies = List.from(_currencies);
        _isLoading = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      setState(() => _isLoading = false);
      MessageHelper.showError(_textStrings.errorLoading, e.toString());
    }
  }

  // 11. MÉTODOS DE MANEJO DE EVENTOS
  /// Guarda o actualiza una moneda
  Future<void> _saveCurrency() async {
    _validateCurrenciesCountries(_currenciesCountriesSearchController.text);

    if (!_isFormValid) return;
    setState(() => _isSaving = true);

    try {
      final currency = CurrenciesModel(
        id: _editingCurrencies?.id ?? _selectedCurrencyId,
        code: _codeController.text,
        description: _descriptionController.text,
        symbol: _symbolController.text,
        iso4217Code: _iso4217CodeController.text,
        thousandsSeparator: _thousandsSeparatorController.text,
        decimalSeparator: _decimalSeparatorController.text,
        decimalPlaces: int.tryParse(_decimalPlacesController.text) ?? 2,
        symbolPosition: _symbolPositionController.text,
        idCountry: _selectedCountryId,
        idEmpresa: StorageService().getCompanyId(),
      );

      final response =
          _editingCurrencies == null
              ? await _service.createCurrency(currency)
              : await _service.updateCurrency(currency);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _loadCurrencies();
        _clearForm();
        MessageHelper.showSuccess(
          _textStrings.success,
          _editingCurrencies == null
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

  /// Elimina una moneda
  Future<void> _deleteCurrency(int id) async {
    final confirmed = await showDeleteConfirmationDialog(
      pageName: _textStrings.pageName,
    );
    if (confirmed != true) return;

    try {
      final response = await _service.deleteCurrency(id);
      if (response.statusCode == 200) {
        _loadCurrencies();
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

  /// Autocompleta el formulario con los datos de una moneda seleccionada
  void _fillFormWithCurrencyData(SearchCurrenciesCountries currency) {
    setState(() {
      _codeController.text = currency.iso4217Code ?? '';
      _descriptionController.text =
          '${currency.description ?? ''} (${currency.iso4217Code ?? ''})'
              .trim();

      _symbolController.text = currency.symbol ?? '';
      _iso4217CodeController.text = currency.iso4217Code ?? '';
      _thousandsSeparatorController.text = currency.thousandsSeparator ?? ',';
      _decimalSeparatorController.text = currency.decimalSeparator ?? '.';
      _decimalPlacesController.text = currency.decimalPlaces?.toString() ?? '2';
      _symbolPositionController.text = currency.symbolPosition ?? 'IZQUIERDA';
      _selectedCurrencyId = currency.idMoneda;
      _selectedCountryId = currency.idCountry;

      _validateCode(_codeController.text);
      _validateDescription(_descriptionController.text);
      _validatesymbol(_symbolController.text);
      _validateiso4217Code(_iso4217CodeController.text);
    });
  }
}
