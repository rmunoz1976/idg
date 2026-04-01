// 1. Importaciones
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'base_quantities_model.dart';

// 2. CONSTANTES
final _textStrings = const BaseQuantitiesStrings();

// 5. Widget Principal (En este caso, no existe un Widget Principal ya que estamos manejando servicios)
// 6. Estado del Widget (No aplica en este código)
/// El servicio BaseQuantitiesService se encarga de manejar las operaciones CRUD
/// (crear, leer, actualizar, eliminar) relacionadas con las cantidades base,
/// incluyendo las peticiones HTTP y el manejo de errores.
class BaseQuantitiesService {
  // 3. Modelos (Se utiliza el modelo BaseQuantitiesModel para parsear los datos)

  // 8. Variables
  /// Método para construir los headers que serán usados en todas las peticiones HTTP
  /// Incluye Content-Type y Authorization con token JWT
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  // 10. Métodos de carga de datos (Estos métodos manejan la obtención de datos desde el servidor)

  /// Este método obtiene la lista de cantidades base desde el servidor.
  /// Realiza una petición GET al endpoint correspondiente.
  Future<List<BaseQuantitiesModel>> fetchBaseQuantities() async {
    try {
      final url = '${AppConst.t132tMagnitudMedidaUrl}${AppConst.listUrl}';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // Mapea los datos a una lista de objetos BaseQuantitiesModel
        return data.map((item) => BaseQuantitiesModel.fromJson(item)).toList();
      } else {
        throw Exception('${_textStrings.failedToLoad}: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // Registra cualquier error en el log
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  // 11. Manejo de eventos (No hay manejo de eventos en este código)

  // 12. Métodos de validación (No se necesitan validaciones explícitas en estos métodos)

  // 13. Métodos auxiliares
  /// Registra las respuestas del servidor de forma legible para facilitar la depuración
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  // 14. Métodos de construcción de UI (No aplican ya que el código no involucra UI directamente)

  // 10. Métodos de carga de datos - Crea un nuevo registro en el servidor
  /// Crea un nuevo registro en el servidor con los datos de la cantidad base proporcionada
  Future<http.Response> createBaseQuantities(BaseQuantitiesModel baseQuantity) async {
    final url = '${AppConst.t132tMagnitudMedidaUrl}${AppConst.saveUrl}';
    final body = jsonEncode(baseQuantity.toJson());

    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);

    // Registra la respuesta del servidor
    _logResponse(response, '20031');
    return response;
  }

  // 10. Métodos de carga de datos - Actualiza un registro existente en el servidor
  /// Actualiza un registro existente de la cantidad base en el servidor
  Future<http.Response> updateBaseQuantities(BaseQuantitiesModel baseQuantity) async {
    final url = '${AppConst.t132tMagnitudMedidaUrl}${AppConst.updateUrl}${baseQuantity.id}';
    final body = jsonEncode(baseQuantity.toJson());

    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);

    // Registra la respuesta del servidor
    _logResponse(response, '20041');
    return response;
  }

  // 10. Métodos de carga de datos - Elimina un registro en el servidor
  /// Elimina un registro de la cantidad base en el servidor según su ID
  Future<http.Response> deleteBaseQuantities(int id) async {
    final url = '${AppConst.t132tMagnitudMedidaUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
