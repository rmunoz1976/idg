// 1. Importaciones
import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'measurement_units_model.dart';

final _textStrings = const MeasurementUnitsStrings();

/// Servicio que maneja las operaciones CRUD para unidades de medida,
/// realizando peticiones HTTP al backend con autenticación mediante JWT.
class MeasurementUnitsService {
  // 8. Variables y métodos auxiliares

  /// Construye headers para las peticiones HTTP incluyendo JWT en Authorization
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  /// Loguea respuestas del servidor con indentación para facilitar la lectura
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  // 10. Métodos de carga de datos

  /// Obtiene la lista de unidades de medida desde el servidor
  /// usando el id de la empresa y el id de cantidades base
  Future<List<MeasurementUnitModel>> fetchMeasurementUnits(int idBaseQuantities) async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t346eUnidadMedidaUrl}${AppConst.listUrl}/$companyId/$idBaseQuantities';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => MeasurementUnitModel.fromJson(item)).toList();
      } else {
        throw Exception('${_textStrings.failedToLoad}: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  /// Crea una nueva unidad de medida enviando la información al servidor
  Future<http.Response> createMeasurementUnit(MeasurementUnitModel measurementUnit) async {
    final url = '${AppConst.t346eUnidadMedidaUrl}${AppConst.saveUrl}';

    // Construye el cuerpo JSON incluyendo el idEmpresa
    final body = jsonEncode(measurementUnit.toJson()..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);

    _logResponse(response, '20031');
    return response;
  }

  /// Actualiza una unidad de medida existente
  Future<http.Response> updateMeasurementUnit(MeasurementUnitModel measurementUnit) async {
    final url = '${AppConst.t346eUnidadMedidaUrl}${AppConst.updateUrl}${measurementUnit.id}';
    final body = jsonEncode(measurementUnit.toJson()..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);

    _logResponse(response, '20041');
    return response;
  }

  /// Elimina una unidad de medida por su ID
  Future<http.Response> deleteMeasurementUnit(int id) async {
    final url = '${AppConst.t346eUnidadMedidaUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
