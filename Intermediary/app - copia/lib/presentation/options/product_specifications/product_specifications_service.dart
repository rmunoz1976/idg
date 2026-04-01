import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'product_specifications_model.dart';

final _textStrings = const ProductSpecificationsStrings();

class ProductSpecificationsService {
  /// Construye headers comunes para todas las peticiones HTTP
  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${StorageService().getToken()}',
    };
  }

  /// Registra respuestas del servidor (puedes agregar print o logging real aquí)
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
    // Puedes usar print o enviar el resultado a un logger
  }

  /// Obtiene todas las especificaciones de producto de la empresa
  Future<List<ProductSpecificationsModel>> fetchProductSpecifications() async {
    try {
      final companyId = StorageService().getCompanyId();
      final url =
          '${AppConst.t532eProductoFichaUrl}${AppConst.listUrl}/$companyId';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((item) => ProductSpecificationsModel.fromJson(item))
            .toList();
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

  /// Obtiene las especificaciones de un producto en particular
  Future<List<ProductSpecificationsModel>>
  fetchProductSpecificationsByProductId(int idProduct) async {
    try {
      final companyId = StorageService().getCompanyId();
      final url =
          '${AppConst.t532eProductoFichaUrl}${AppConst.listUrl}/$companyId/$idProduct';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((item) => ProductSpecificationsModel.fromJson(item))
            .toList();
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

  /// Crea una nueva especificación de producto
  Future<http.Response> createProductSpecifications(
    ProductSpecificationsModel productSpecifications,
  ) async {
    final url = '${AppConst.t532eProductoFichaUrl}${AppConst.saveUrl}';

    final Map<String, dynamic> dataToSend = productSpecifications.toJson();
    dataToSend['idEmpresa'] = StorageService().getCompanyId();

    final body = jsonEncode(dataToSend);

    final response = await http.post(
      Uri.parse(url),
      headers: _buildHeaders(),
      body: body,
    );

    _logResponse(response, '20032');
    return response;
  }

  /// Actualiza una especificación de producto existente
  Future<http.Response> updateProductSpecifications(
    ProductSpecificationsModel productSpecifications,
  ) async {
    final url =
        '${AppConst.t532eProductoFichaUrl}${AppConst.updateUrl}${productSpecifications.id}';

    final body = jsonEncode(
      productSpecifications.toJson()
        ..['idEmpresa'] = StorageService().getCompanyId(),
    );

    final response = await http.put(
      Uri.parse(url),
      headers: _buildHeaders(),
      body: body,
    );

    _logResponse(response, '20042');
    return response;
  }

  /// Elimina una especificación de producto por ID
  Future<http.Response> deleteProductSpecifications(int id) async {
    final url = '${AppConst.t532eProductoFichaUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
