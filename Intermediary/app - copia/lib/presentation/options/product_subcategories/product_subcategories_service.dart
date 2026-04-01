import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'product_subcategories_model.dart';

final _textStrings = const ProductSubcategoriesStrings();

class ProductSubcategoriesService {
  /// Construye headers comunes para todas las peticiones HTTP
  /// Incluye: Content-Type y Authorization con token JWT
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  /// Registra respuestas del servidor de forma legible (puedes extender para logs)
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
  }

  /// Obtiene la lista de subcategorías de producto filtradas por categoría
  Future<List<ProductSubcategoriesModel>> fetchProductSubcategories(int idProductCategories) async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t525eSubgrupoProductoUrl}${AppConst.listUrl}/$companyId/$idProductCategories';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => ProductSubcategoriesModel.fromJson(item)).toList();
      } else {
        throw Exception(
          '${_textStrings.failedToLoad}: '
          '${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      rethrow;
    }
  }

  /// Crea una nueva subcategoría de producto
  Future<http.Response> createProductSubcategory(ProductSubcategoriesModel productSubcategory) async {
    final url = '${AppConst.t525eSubgrupoProductoUrl}${AppConst.saveUrl}';

    final Map<String, dynamic> dataToSend = productSubcategory.toJson();
    dataToSend['idEmpresa'] = StorageService().getCompanyId();

    final body = jsonEncode(dataToSend);

    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);

    _logResponse(response, '20031');
    return response;
  }

  /// Actualiza una subcategoría de producto existente
  Future<http.Response> updateProductSubcategory(ProductSubcategoriesModel productSubcategory) async {
    final url = '${AppConst.t525eSubgrupoProductoUrl}${AppConst.updateUrl}${productSubcategory.id}';

    final Map<String, dynamic> dataToSend = productSubcategory.toJson();
    dataToSend['idEmpresa'] = StorageService().getCompanyId();

    final body = jsonEncode(dataToSend);

    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);

    _logResponse(response, '20041');
    return response;
  }

  /// Elimina una subcategoría de producto por ID
  Future<http.Response> deleteProductSubcategory(int id) async {
    final url = '${AppConst.t525eSubgrupoProductoUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
