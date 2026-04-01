// Importaciones organizadas por tipo (core, paquetes externos, locales)
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'searchs_products_model.dart';

// 2. CONSTANTES
final _textStrings = const SearchProductsStrings();

/// Servicio para manejar las búsquedas de productos en la aplicación
///
/// Gestiona las peticiones HTTP relacionadas con la búsqueda de productos
/// y transforma las respuestas en modelos de datos
class SearchProductsService {
  /// Construye los headers comunes para las peticiones HTTP
  ///
  /// Incluye el tipo de contenido y el token de autorización
  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${StorageService().getToken()}',
    };
  }

  /// Obtiene los productos buscados para la pantalla de inicio
  ///
  /// Realiza una petición GET al endpoint de búsqueda con los parámetros proporcionados
  /// Maneja los errores y transforma la respuesta en una lista de modelos
  Future<List<SearchProductsModel>> fetchSearchProductsHome(
    String selectedItemSearch,
    String searchTerm,
  ) async {
    // Construye la URL con los parámetros de búsqueda
    final url =
        '${AppConst.searchProductsUrl}${AppConst.homeUrl}$selectedItemSearch?searchTerm=${Uri.encodeQueryComponent(searchTerm.trim())}';

    // Registra la URL para propósitos de depuración

    try {
      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      // Procesa la respuesta exitosa
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // Convierte cada item JSON en un modelo SearchProductsModel
        final result =
            data.map((item) => SearchProductsModel.fromJson(item)).toList();

        return result;
      } else {
        // Maneja errores HTTP
        Logger.err('${AppConst.step}ERR', 'Error en la respuesta HTTP');
        throw Exception(
          '${_textStrings.failedToLoadProducts}: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      // Registra y relanza errores inesperados
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }
}
