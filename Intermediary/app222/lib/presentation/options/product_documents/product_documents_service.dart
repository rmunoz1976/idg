import 'dart:convert';
import 'dart:io';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/presentation/options/product_documents/product_documents_model.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:app/utils/logs/result.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime_type/mime_type.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';

final _textStrings = const CompanyDocumentsStrings();

class CompanyDocumentsService {
  /// Construye headers comunes para todas las peticiones HTTP
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  /// Registra respuestas del servidor de forma legible (puedes imprimir o enviar a logger)
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
    // Considera usar print o enviar a ErrorLogger aquí para que sea útil
  }

  /// Obtiene la lista de archivos de un producto
  Future<List<ProductDocumentsModel>> fetchProductDocuments(int idProduct) async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t533eProductoDocumentoUrl}${AppConst.listUrl}/$companyId/$idProduct';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        // Imprimir los datos formateados
        Result.jsonData(data);
        return data.map((item) => ProductDocumentsModel.fromJson(item)).toList();
      } else {
        throw Exception('Error ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  /// Sube un archivo para un producto (multipart/form-data)
  Future<http.Response> uploadProductDocument({required int idProductSpecifications, required File file, int? location, int? idEmpresa}) async {
    try {
      final url = '${AppConst.t533eProductoDocumentoUrl}${AppConst.urlSaveWithFileUrl}';

      final mimeType = mime(file.path);
      final mimeData = mimeType?.split('/');

      var request =
          http.MultipartRequest('POST', Uri.parse(url))
            ..headers.addAll(_buildHeaders())
            ..fields['idProductoFicha'] = idProductSpecifications.toString();

      if (idEmpresa != null) {
        request.fields['idEmpresa'] = idEmpresa.toString();
      }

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

  /// Actualiza un archivo de producto, opcionalmente con archivo nuevo
  Future<http.Response> updateProductDocument({
    required int id,
    required int idProductSpecifications,
    File? file,
    int? location,
    int? idEmpresa,
    bool? updateFile,
  }) async {
    try {
      final url = '${AppConst.t533eProductoDocumentoUrl}${AppConst.urlUpdateWithFileUrl}/$id?actualizarArchivo=${updateFile ?? false}';

      var request =
          http.MultipartRequest('PUT', Uri.parse(url))
            ..headers.addAll(_buildHeaders())
            ..fields['idProductoFicha'] = idProductSpecifications.toString();

      if (idEmpresa != null) {
        request.fields['idEmpresa'] = idEmpresa.toString();
      }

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

  /// Elimina un archivo por su ID
  Future<http.Response> deleteProductDocument(int id) async {
    final url = '${AppConst.t533eProductoDocumentoUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }

  /// Obtiene la lista general de productos (no archivos)
  Future<List<ProductDocumentsModel>> fetchProduct() async {
    try {
      final url = '${AppConst.t528eProductoUrl}${AppConst.listUrl}';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => ProductDocumentsModel.fromJson(item)).toList();
      } else {
        throw Exception('${_textStrings.failedToLoad}: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }
}
