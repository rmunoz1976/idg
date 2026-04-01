// 1. Importaciones
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'currencies_model.dart';

final _textStrings = const CurrenciesStrings();

/// El servicio `CurrenciesService` maneja las operaciones CRUD (crear, leer, actualizar, eliminar)
/// para las monedas, interactuando con el servidor a través de peticiones HTTP.
class CurrenciesService {
  // 3. Modelos (Se utiliza el modelo `CurrenciesModel` para estructurar los datos)

  // 4. Servicios/API Calls (Este servicio gestiona las solicitudes HTTP para las monedas)

  // 8. Controladores (No hay controladores explícitos en este código)

  // 8. Variables
  /// Construye los headers necesarios para todas las solicitudes HTTP,
  /// incluyendo el token JWT para la autorización.
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  // 9. Métodos de ciclo de vida (No aplican en este contexto)

  // 10. Métodos de carga de datos (Estos métodos realizan las solicitudes HTTP al servidor)

  /// Obtiene la lista de monedas desde el servidor. Realiza una solicitud GET
  /// al servidor utilizando el ID de la empresa.
  Future<List<CurrenciesModel>> fetchCurrencies() async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t360eMonedaUrl}${AppConst.listUrl}/$companyId';

      final headers = _buildHeaders();

      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // Convierte la respuesta JSON en una lista de objetos `CurrenciesModel`
        return data.map((item) => CurrenciesModel.fromJson(item)).toList();
      } else {
        throw Exception('${_textStrings.failedToLoad}: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // Registra el error en los logs
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  // 11. Manejo de eventos (Este código no tiene eventos asociados a UI)

  // 12. Métodos de validación (No se requieren validaciones adicionales en estos métodos)

  // 13. Métodos auxiliares
  /// Registra las respuestas del servidor en un formato legible para facilitar la depuración.
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  // 14. Métodos de construcción de UI (No hay UI en este servicio)

  // 10. Métodos de carga de datos - Crea un nuevo registro de moneda en el servidor
  /// Crea un nuevo registro de moneda, enviando los datos necesarios incluyendo el `idEmpresa`.
  Future<http.Response> createCurrency(CurrenciesModel currency) async {
    final url = '${AppConst.t360eMonedaUrl}${AppConst.saveUrl}';
    final companyId = StorageService().getCompanyId();
    final currencyJson = currency.toJson();

    // Añadir idEmpresa al JSON para asociar la moneda a la empresa
    currencyJson['idEmpresa'] = companyId;
    final body = jsonEncode(currencyJson);

    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);

    // Registra la respuesta del servidor para este registro
    _logResponse(response, '20031');
    return response;
  }

  // 10. Métodos de carga de datos - Actualiza un registro existente de moneda
  /// Actualiza un registro de moneda existente, enviando los datos modificados junto con el `idEmpresa`.
  Future<http.Response> updateCurrency(CurrenciesModel currency) async {
    final url = '${AppConst.t360eMonedaUrl}${AppConst.updateUrl}${currency.id}';

    final jsonData = currency.toJson();
    final body = jsonEncode(jsonData..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);

    // Registra la respuesta del servidor para este registro actualizado
    _logResponse(response, '20041');
    return response;
  }

  // 10. Métodos de carga de datos - Elimina un registro de moneda
  /// Elimina un registro de moneda en el servidor a través de su ID.
  Future<http.Response> deleteCurrency(int id) async {
    final url = '${AppConst.t360eMonedaUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
