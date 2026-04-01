// 1. Importaciones
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'colors_model.dart';

final _textStrings = const ColorsStrings();

/// El servicio `ColorsService` maneja la lógica de las operaciones CRUD
/// (crear, leer, actualizar, eliminar) de los colores, enviando solicitudes HTTP
/// y gestionando posibles errores al interactuar con el servidor.
class ColorsService {
  // 3. Modelos (Se utiliza el modelo `ColorsModel` para estructurar los datos)

  // 4. Servicios/API Calls (Este servicio gestiona las solicitudes HTTP para los colores)

  // 8. Variables
  /// Método para construir los headers que serán usados en todas las peticiones HTTP.
  /// Incluye Content-Type y Authorization con el token JWT.
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  // 9. Métodos de ciclo de vida (No aplican en este contexto)

  // 10. Métodos de carga de datos (Estos métodos realizan las solicitudes HTTP al servidor)

  /// Este método obtiene la lista de colores desde el servidor.
  /// Realiza una solicitud GET con el ID de la empresa para obtener los colores correspondientes.
  Future<List<ColorsModel>> fetchColors() async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t352eColorUrl}${AppConst.listUrl}/$companyId';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // Convierte la respuesta JSON en una lista de objetos `ColorsModel`
        return data.map((item) => ColorsModel.fromJson(item)).toList();
      } else {
        throw Exception('${_textStrings.failedToLoad}: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // Registra el error en el log
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  // 11. Manejo de eventos (No hay manejo de eventos explícito en este código)

  // 12. Métodos de validación (No se requieren validaciones adicionales en estos métodos)

  // 13. Métodos auxiliares
  /// Método para registrar las respuestas del servidor en formato legible.
  /// Utiliza el código de log para identificar las respuestas y facilitar la depuración.
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  // 14. Métodos de construcción de UI (Este servicio no tiene UI)

  // 10. Métodos de carga de datos - Crea un nuevo color en el servidor
  /// Crea un nuevo color en el servidor, enviando los datos de color junto con el ID de la empresa.
  Future<http.Response> createColor(ColorsModel color) async {
    final url = '${AppConst.t352eColorUrl}${AppConst.saveUrl}';
    final body = jsonEncode(color.toJson()..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);

    // Registra la respuesta del servidor
    _logResponse(response, '20032');
    return response;
  }

  // 10. Métodos de carga de datos - Actualiza un color existente en el servidor
  /// Actualiza un color en el servidor, enviando los datos actualizados junto con el ID de la empresa.
  Future<http.Response> updateColor(ColorsModel color) async {
    final url = '${AppConst.t352eColorUrl}${AppConst.updateUrl}${color.id}';
    final body = jsonEncode(color.toJson()..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);

    // Registra la respuesta del servidor
    _logResponse(response, '20042');
    return response;
  }

  // 10. Métodos de carga de datos - Elimina un color del servidor
  /// Elimina un color del servidor a través de su ID.
  Future<http.Response> deleteColor(int id) async {
    final url = '${AppConst.t352eColorUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
