import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'products_model.dart';

final _textStrings = const ProductsStrings();

class ProductsService {
  /// Construye headers comunes para todas las peticiones HTTP
  /// Incluye: Content-Type y Authorization con token JWT
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  /// Registra respuestas del servidor de forma legible (puedes extender para logs)
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  /// Obtiene la lista de productos desde el servidor para la empresa actual
  Future<List<ProductsModel>> fetchProducts() async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t528eProductoUrl}${AppConst.listUrl}/$companyId';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final products = data.map((item) => ProductsModel.fromJson(item)).toList();
        return products;
      } else {
        final errorMsg =
            '${_textStrings.failedToLoad}: '
            '${response.statusCode} - ${response.body}';
        throw Exception(errorMsg);
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  /// Crea un nuevo producto
  Future<http.Response> createProduct(ProductsModel product) async {
    final url = '${AppConst.t528eProductoUrl}${AppConst.saveUrl}';

    // Construye el cuerpo con idEmpresa asignado
    final Map<String, dynamic> dataToSend = product.toJson();
    dataToSend['idEmpresa'] = StorageService().getCompanyId();

    final body = jsonEncode(dataToSend);

    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);

    _logResponse(response, '20031');
    return response;
  }

  /// Actualiza un producto existente
  Future<http.Response> updateProduct(ProductsModel product) async {
    final url = '${AppConst.t528eProductoUrl}${AppConst.updateUrl}${product.id}';

    final Map<String, dynamic> dataToSend = product.toJson();
    dataToSend['idEmpresa'] = StorageService().getCompanyId();

    final body = jsonEncode(dataToSend);

    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);

    _logResponse(response, '20041');
    return response;
  }

  /// Elimina un producto por ID
  Future<http.Response> deleteProduct(int id) async {
    final url = '${AppConst.t528eProductoUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
