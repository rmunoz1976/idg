import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/bases/layout/footer_page.dart';
import 'package:app/presentation/options/company_documents/company_documents_page.dart';
import 'package:flutter/material.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:get/get.dart';

import '../../options/company/company_page.dart';
import '../../options/product_documents/product_documents_page.dart';
import '../../options/product_images/product_images_page.dart';

// 2. CONSTANTES
final _textStrings = const SettingsStrings();

/// Página principal de configuración que muestra opciones en forma de tarjetas
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      child: Column(
        children: [
          // Barra de aplicación con título y botón de retroceso
          AppBar(
            title: Text(_textStrings.pageName),
            leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
          ),

          // Contenido principal de la página
          Expanded(
            child: Container(
              decoration: BoxDecoration(image: DecorationImage(image: AssetImage(AppConst.backgroundImagePath), fit: BoxFit.cover)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // 1
                      _buildRow(
                        children: [
                          _buildSettingItem(Icons.category, _textStrings.materialTypes),
                          _buildSettingItem(Icons.inventory, _textStrings.packagingTypes),
                        ],
                      ),

                      // 2
                      _buildRow(
                        children: [
                          _buildSettingItem(Icons.straighten, _textStrings.measurementUnits),
                          _buildSettingItem(Icons.color_lens, _textStrings.colors),
                        ],
                      ),

                      // 3
                      _buildRow(
                        children: [
                          _buildSettingItem(Icons.price_change, _textStrings.currencies),
                          _buildSettingItem(Icons.branding_watermark, _textStrings.brands),
                        ],
                      ),

                      // 4
                      _buildRow(
                        children: [
                          _buildSettingItem(Icons.group_work, _textStrings.productCategories),
                          _buildSettingItem(Icons.widgets, _textStrings.productSubcategories),
                        ],
                      ),

                      // 5
                      _buildRow(
                        children: [
                          _buildSettingItem(Icons.shopping_bag, _textStrings.products),
                          _buildSettingItem(Icons.engineering, _textStrings.productSpecifications),
                        ],
                      ),

                      // 6
                      _buildRow(
                        children: [
                          _buildSettingItem(Icons.save_alt, _textStrings.productsImages),
                          _buildSettingItem(Icons.description_outlined, _textStrings.productsDocuments),
                        ],
                      ),

                      // 7
                      _buildRow(children: [_buildSettingItem(Icons.person_pin, _textStrings.userProfile)]),

                      // 8
                      _buildRow(
                        children: [
                          _buildSettingItem(Icons.save_alt, _textStrings.productsImages),
                          _buildSettingItem(Icons.description_outlined, _textStrings.productsDocuments),
                        ],
                      ),

                      // 9
                      _buildRow(
                        children: [
                          _buildSettingItem(Icons.business, _textStrings.company),
                          _buildSettingItem(Icons.description_outlined, _textStrings.companyDocuments),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Construye una fila de widgets con espaciado uniforme
  /// Puede usar Expanded para distribuir el espacio equitativamente
  Widget _buildRow({required List<Widget> children, double spacing = 8, bool useExpanded = true, EdgeInsetsGeometry? padding}) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 1.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Row(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (useExpanded) Expanded(child: children[i]) else children[i],
              if (i < children.length - 1) SizedBox(width: spacing),
            ],
          ],
        ),
      ),
    );
  }

  /// Construye un elemento de configuración individual con icono y título
  /// Maneja la navegación a diferentes páginas según el título
  Widget _buildSettingItem(IconData icon, String title) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 150, minHeight: 80),
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 4.0), child: Icon(icon)),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    // Navegación a diferentes páginas basada en el título del elemento
                    if (title == _textStrings.productsImages) {
                      Get.to(() => const ProductImagesPage());
                    } else if (title == _textStrings.productsDocuments) {
                      Get.to(() => const ProductDocumentsPage());
                      //newRmunoz
                    } else if (title == _textStrings.companyDocuments) {
                      Get.to(() => const CompanyDocumentsPage());
                    } else if (title == _textStrings.company) {
                      Get.to(() => const CompanyPage());
                    }
                  },
                  child: Text(title, style: const TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
