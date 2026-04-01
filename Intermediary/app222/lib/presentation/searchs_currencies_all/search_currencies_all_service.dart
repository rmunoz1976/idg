// Importaciones organizadas por tipo (librerías de Dart primero, luego paquetes externos y finalmente locales)
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:app/presentation/searchs_currencies_all/search_currencies_all_model.dart';
import 'package:app/utils/logs/logger.dart';

final _textStrings = const SearchCurrenciesAllStrings();

/// Servicio para manejar las operaciones de búsqueda de todas las monedas
class SearchCurrenciesAllService {
  /// Construye y retorna los headers comunes para las peticiones HTTP
  /// Incluye el tipo de contenido y el token de autorización
  Map<String, String> _buildHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${StorageService().getToken()}',
    };

    return headers;
  }

  /// Obtiene la lista completa de monedas desde el servidor
  /// Realiza una petición GET y procesa la respuesta
  /// Lanza una excepción si la petición falla o si hay un error en el procesamiento
  Future<List<SearchCurrenciesAll>> fetchCurrenciesAll() async {
    try {
      // Construye la URL completa concatenando las constantes
      final url = '${AppConst.searchCurrenciesUrl}${AppConst.allUrl}';

      // Realiza la petición HTTP GET
      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      // Procesa la respuesta si es exitosa (código 200)
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // Mapea cada item del JSON a un objeto SearchCurrenciesAllDTO
        final result =
            data.map((item) => SearchCurrenciesAll.fromJson(item)).toList();

        return result;
      } else {
        // Lanza excepción con detalles del error si la respuesta no es exitosa
        throw Exception(
          '${_textStrings.failedToLoadCurrencies}: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      // Registra el error y relanza la excepción
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }
}
