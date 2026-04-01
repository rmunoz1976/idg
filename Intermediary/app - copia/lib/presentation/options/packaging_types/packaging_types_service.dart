import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'packaging_types_model.dart';

final _textStrings = const PackagingTypesStrings();

// 4. Servicio para operaciones CRUD con Packaging Types
class PackagingTypesService {
  // 8. Método para construir headers comunes con JWT
  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${StorageService().getToken()}',
    };
  }

  // 8. Método para formatear y registrar respuestas JSON legibles (actualmente no imprime)
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  // 10. Obtiene lista de packaging types filtrados por idMaterialType
  Future<List<PackagingTypesModel>> fetchPackagingTypes(
    int idMaterialType,
  ) async {
    try {
      final companyId = StorageService().getCompanyId();

      final url =
          '${AppConst.t342eTipoEmpaqueUrl}${AppConst.listUrl}/$companyId/$idMaterialType';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => PackagingTypesModel.fromJson(item)).toList();
      } else {
        throw Exception(
          '${_textStrings.failedToLoad}: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  // Crea un nuevo Packaging Type, añadiendo idEmpresa al JSON enviado
  Future<http.Response> createPackagingType(
    PackagingTypesModel packagingType,
  ) async {
    final url = '${AppConst.t342eTipoEmpaqueUrl}${AppConst.saveUrl}';

    // Nota: la variable dataToSend no se usa, podría eliminarse para simplificar
    final body = jsonEncode(
      packagingType.toJson()..['idEmpresa'] = StorageService().getCompanyId(),
    );

    final response = await http.post(
      Uri.parse(url),
      headers: _buildHeaders(),
      body: body,
    );

    _logResponse(response, '20031');
    return response;
  }

  // Actualiza un Packaging Type existente identificando por id
  Future<http.Response> updatePackagingType(
    PackagingTypesModel packagingType,
  ) async {
    final url =
        '${AppConst.t342eTipoEmpaqueUrl}${AppConst.updateUrl}${packagingType.id}';
    final body = jsonEncode(
      packagingType.toJson()..['idEmpresa'] = StorageService().getCompanyId(),
    );

    final response = await http.put(
      Uri.parse(url),
      headers: _buildHeaders(),
      body: body,
    );

    _logResponse(response, '20041');
    return response;
  }

  // Elimina un Packaging Type por id
  Future<http.Response> deletePackagingType(int id) async {
    final url = '${AppConst.t342eTipoEmpaqueUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
