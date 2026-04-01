// Importaciones organizadas por tipo (paquetes de Flutter primero, luego paquetes internos)
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/widget/custom_dropdown.dart';
import 'package:app/presentation/searchs_currencies_all/search_currencies_all_model.dart';
import 'package:app/presentation/searchs_currencies_all/search_currencies_all_service.dart';
import 'package:app/utils/logs/logger.dart';

// 2. CONSTANTES
final _textStrings = const SearchCurrenciesAllStrings();

/// Página para buscar y seleccionar todas las monedas disponibles
class SearchCurrenciesAllPage extends StatefulWidget {
  const SearchCurrenciesAllPage({super.key});

  @override
  State<SearchCurrenciesAllPage> createState() =>
      _SearchCurrenciesAllPageState();
}

// 5. VARIABLES

/// Estado de la página de búsqueda de monedas
class _SearchCurrenciesAllPageState extends State<SearchCurrenciesAllPage> {
  // Servicio para obtener las monedas
  final SearchCurrenciesAllService _service = SearchCurrenciesAllService();
  // Lista de monedas en formato string para mostrar en el dropdown
  final List<String> _currencies = [];
  // Lista completa de DTOs de monedas
  final List<SearchCurrenciesAll> _currencyList = [];
  // Moneda seleccionada actualmente
  String? _selectedCurrency;
  // ID de la moneda seleccionada
  int? _selectedCurrencyId;
  // Bandera para indicar carga
  bool _isLoading = true;
  // Mensaje de error para el dropdown
  String? _currencyError;

  @override
  void initState() {
    super.initState();
    // Cargar las monedas al iniciar el widget
    _loadCurrenciesAll();
  }

  /// Carga todas las monedas disponibles desde el servicio
  Future<void> _loadCurrenciesAll() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final currencies = await _service.fetchCurrenciesAll();

      if (!mounted) return;

      setState(() {
        _currencyList.addAll(currencies);
        _currencies.addAll(currencies.map((e) => e.toString()).toList());
        _isLoading = false;
      });
    } catch (e) {
      // Registrar error y mostrar mensaje al usuario
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showErrorSnackbar(
        '${_textStrings.errorLoadingCurrencies} ${e.toString()}',
      );
    }
  }

  /// Muestra un mensaje de error en un SnackBar
  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Valida si se ha seleccionado una moneda válida
  void _validateCurrency(int id) {
    setState(() {
      _currencyError = id == 0 ? _textStrings.selectCurrency : null;
    });
  }

  /// Construye el widget del dropdown de monedas
  Widget _buildCurrencyDropdown() {
    // Mostrar indicador de carga si está cargando
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Mostrar mensaje si no hay monedas disponibles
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
                  Icons.currency_exchange,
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

    // Construir el dropdown personalizado con las monedas disponibles
    return CustomDropdown(
      label: 'Currency',
      items: _currencies,
      value: _selectedCurrency,
      errorText: _currencyError,
      onChanged: (value) {
        setState(() {
          _selectedCurrency = value;

          // Extraer la descripción de la moneda seleccionada
          final parts = value?.split(' [');
          final desc = parts?.first.trim();

          // Buscar la moneda correspondiente en la lista completa
          final matched = _currencyList.firstWhere(
            (currency) => currency.description == desc,
            orElse:
                () => SearchCurrenciesAll(
                  idCountry: 0,
                  country: '',
                  idMoneda: 0,
                  description: '',
                  symbol: '',
                  iso4217Code: '',
                  thousandsSeparator: ',',
                  decimalSeparator: '.',
                  decimalPlaces: 2,
                  symbolPosition: 'IZQUIERDA',
                  formato: '',
                ),
          );

          _selectedCurrencyId = matched.idMoneda;
        });
        _validateCurrency(_selectedCurrencyId ?? 0);
      },
      prefixIcon: Icons.currency_exchange,
      iconSize: 24,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_textStrings.currenciesTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCurrencyDropdown(),
            const SizedBox(height: 20),
            if (_selectedCurrency != null)
              Text(
                '${_textStrings.selectedCurrencyId} $_selectedCurrencyId',
                style: const TextStyle(fontSize: 16),
              ),
          ],
        ),
      ),
    );
  }
}
