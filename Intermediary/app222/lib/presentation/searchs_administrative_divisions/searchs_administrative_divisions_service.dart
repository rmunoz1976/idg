// Importaciones organizadas: primero librerías de Dart, luego paquetes externos y finalmente locales
import 'dart:convert';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/presentation/searchs_administrative_divisions/searchs_administrative_divisions_model.dart';
import 'package:http/http.dart' as http;
import 'package:app/bases/Strings/base_ui_strings.dart';

// 2. CONSTANTES
final _textStrings = const AdministrativeDivisionsStrings();

/// Realiza una búsqueda de divisiones administrativas por término de búsqueda.
/// Convierte la respuesta HTTP en una lista de objetos AdministrativeDivisions.
/// Maneja errores de respuesta HTTP lanzando una excepción con mensaje descriptivo.
Future<List<SearchAdministrativeDivisions>> fetchSearchAdministrativeDivisions(
  String searchTerm,
) async {
  final url =
      '${AppConst.searchAdministrativeDivisionsUrl}/Param?searchTerm=$searchTerm';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data
        .map((item) => SearchAdministrativeDivisions.fromJson(item))
        .toList();
  } else {
    throw Exception(
      '${_textStrings.failedToLoadAdministrativeDivisions}: ${response.statusCode} - ${response.body}',
    );
  }
}

/// Realiza una búsqueda de divisiones administrativas por ID de municipio.
/// Convierte la respuesta HTTP en una lista de objetos AdministrativeDivisions.
/// Maneja errores de respuesta HTTP similar a la función anterior.
Future<List<SearchAdministrativeDivisions>>
fetchSearchAdministrativeDivisionsByIdMunicipality(int? idMunicipality) async {
  final url =
      '${AppConst.searchAdministrativeDivisionsByIdMunicipalityUrl}/$idMunicipality';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data
        .map((item) => SearchAdministrativeDivisions.fromJson(item))
        .toList();
  } else {
    throw Exception(
      '${_textStrings.failedToLoadAdministrativeDivisions}: ${response.statusCode} - ${response.body}',
    );
  }
}
