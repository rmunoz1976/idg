import 'dart:convert';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:http/http.dart' as http;
import 'package:app/core/constans/app_constants.dart';
import 'package:app/core/services/storage_service.dart';
import 'product_categories_model.dart';

final _textStrings = const ProductCategoriesStrings();

class ProductCategoriesService {
  /// Construye headers comunes para todas las peticiones HTTP
  /// Incluye Content-Type y Authorization con token JWT
  Map<String, String> _buildHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer ${StorageService().getToken()}'};
  }

  /// Registra respuestas del servidor en formato legible (no imprime ni guarda)
  void _logResponse(http.Response response, String logCode) {
    JsonEncoder.withIndent('  ').convert(jsonDecode(response.body));
    // Aquí podrías hacer print o enviar a algún logger para que sea útil
  }

  /// Obtiene la lista de categorías de producto desde el servidor
  Future<List<ProductCategoriesModel>> fetchProductCategories() async {
    try {
      final companyId = StorageService().getCompanyId();
      final url = '${AppConst.t522eGrupoProductoUrl}${AppConst.listUrl}/$companyId';

      final response = await http.get(Uri.parse(url), headers: _buildHeaders());

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => ProductCategoriesModel.fromJson(item)).toList();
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

  /// Crea una nueva categoría de producto, añadiendo idEmpresa en el JSON
  Future<http.Response> createProductCategories(ProductCategoriesModel productCategories) async {
    final url = '${AppConst.t522eGrupoProductoUrl}${AppConst.saveUrl}';
    final body = jsonEncode(productCategories.toJson()..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.post(Uri.parse(url), headers: _buildHeaders(), body: body);

    _logResponse(response, '20031');
    return response;
  }

  /// Actualiza una categoría de producto existente
  Future<http.Response> updateProductCategories(ProductCategoriesModel productCategories) async {
    final url = '${AppConst.t522eGrupoProductoUrl}${AppConst.updateUrl}${productCategories.id}';
    final body = jsonEncode(productCategories.toJson()..['idEmpresa'] = StorageService().getCompanyId());

    final response = await http.put(Uri.parse(url), headers: _buildHeaders(), body: body);

    _logResponse(response, '20041');
    return response;
  }

  /// Elimina una categoría de producto por ID
  Future<http.Response> deleteProductCategories(int id) async {
    final url = '${AppConst.t522eGrupoProductoUrl}${AppConst.deleteUrl}$id';
    return await http.delete(Uri.parse(url), headers: _buildHeaders());
  }
}
