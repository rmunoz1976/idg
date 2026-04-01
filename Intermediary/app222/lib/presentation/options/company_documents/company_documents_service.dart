import 'dart:convert';
import 'dart:io';
import 'package:app/utils/logs/logger.dart';
import 'package:app/utils/logs/result.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime_type/mime_type.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'company_documents_model.dart';

class CompanyDocumentsService {
  /// Construye headers comunes para todas las peticiones HTTP
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  /// Registra respuestas del servidor de forma legible
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  /// Obtiene la lista de documentos de una empresa
  Future<List<CompanyDocumentsModel>> fetchCompanyDocuments(int companyId) async {
    try {
      final url = '${AppConst.t333eCompanyDocumentsUrl}${AppConst.listUrl}/$companyId';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // Imprimir los datos formateados
        Result.jsonData(data);
        return data.map((item) => CompanyDocumentsModel.fromJson(item)).toList();
      } else {
        throw Exception('Error ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  /// Sube un documento para una empresa (multipart/form-data)
  Future<http.Response> uploadCompanyDocument({required File file, int? location, required int companyId}) async {
    try {
      final url = '${AppConst.t333eCompanyDocumentsUrl}${AppConst.urlSaveWithFileUrl}';

      final mimeType = mime(file.path);
      final mimeData = mimeType?.split('/');

      var request =
          http.MultipartRequest('POST', Uri.parse(url))
            ..headers.addAll(_buildHeaders())
            ..fields['idEmpresa'] = companyId.toString();

      if (location != null) {
        request.fields['idUbicacion'] = location.toString();
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          'archivo',
          file.path,
          contentType: MediaType(mimeData?[0] ?? 'application', mimeData?[1] ?? 'octet-stream'),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      _logResponse(response, '20051');
      return response;
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  /// Actualiza un documento de empresa, opcionalmente con archivo nuevo
  Future<http.Response> updateCompanyDocument({required int id, File? file, int? location, required int companyId, bool? updateFile}) async {
    try {
      final url = '${AppConst.t333eCompanyDocumentsUrl}${AppConst.urlUpdateWithFileUrl}/$id?actualizarArchivo=${updateFile ?? false}';

      var request =
          http.MultipartRequest('PUT', Uri.parse(url))
            ..headers.addAll(_buildHeaders())
            ..fields['idEmpresa'] = companyId.toString();

      if (location != null) {
        request.fields['idUbicacion'] = location.toString();
      }

      if (file != null) {
        final mimeType = mime(file.path);
        final mimeData = mimeType?.split('/');
        final multipartFile = await http.MultipartFile.fromPath(
          'archivo',
          file.path,
          contentType: MediaType(mimeData?[0] ?? 'application', mimeData?[1] ?? 'octet-stream'),
        );
        request.files.add(multipartFile);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      _logResponse(response, '20061');
      return response;
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  /// Elimina un documento por su ID
  Future<http.Response> deleteCompanyDocument(int id) async {
    final url = '${AppConst.t333eCompanyDocumentsUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
