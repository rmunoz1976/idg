// Importaciones organizadas por tipo (librerías de Dart primero, luego paquetes externos y finalmente locales)
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/presentation/searchs_currencies_countries/search_currencies_countries_model.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';

// 2. CONSTANTES
final _textStrings = const SearchCurrenciesCountriesStrings();

/// Realiza una búsqueda de divisiones administrativas por término de búsqueda.
/// Convierte la respuesta HTTP en una lista de objetos AdministrativeDivisions.
/// Maneja errores de respuesta HTTP lanzando una excepción con mensaje descriptivo.
Future<List<SearchCurrenciesCountries>> fetchSearchCurrenciesCountries(
  String searchTerm,
) async {
  final url =
      '${AppConst.searchSearchCurrenciesCountriesUrl}/Param?searchTerm=$searchTerm';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data
        .map((item) => SearchCurrenciesCountries.fromJson(item))
        .toList();
  } else {
    throw Exception(
      '${_textStrings.failedToLoadCurrenciesCountriesStrings}: ${response.statusCode} - ${response.body}',
    );
  }
}
