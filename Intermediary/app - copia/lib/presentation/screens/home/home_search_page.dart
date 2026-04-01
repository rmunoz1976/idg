import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:app/presentation/searchs_products/searchs_products_model.dart';
import 'package:intl/intl.dart';
import 'dart:convert';

class HomeSearchResultsPage extends StatelessWidget {
  final bool isSearching;
  final List<SearchProductsModel> searchResults;
  final String backgroundImagePath;
  final HomeStrings textStrings;

  const HomeSearchResultsPage({
    super.key,
    required this.isSearching,
    required this.searchResults,
    required this.backgroundImagePath,
    required this.textStrings,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(backgroundImagePath),
              fit: BoxFit.cover,
            ),
          ),
        ),

        // Muestra un indicador de carga si se está buscando
        if (isSearching)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  textStrings.searching,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

        // Muestra un mensaje si no se encontraron resultados
        if (!isSearching && searchResults.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                textStrings.noResults,
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),

        // Muestra los productos encontrados si hay resultados
        if (!isSearching && searchResults.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 470, //altura card principal
              ),
              itemCount: searchResults.length,
              itemBuilder: (context, index) {
                final product = searchResults[index];
                final formattedPrice = NumberFormat.currency(
                  symbol: product.currencySymbol,
                  decimalDigits: product.currencyDecimalPlaces,
                  locale: 'en_US',
                ).format(product.priceValue);

                final parts = [
                  product.municipalityDescription,
                  product.departmentDescription,
                  product.country,
                ].where((part) => part.isNotEmpty);
                final fullLocation = parts.join(', ');
                // card principal datos
                return Card(
                  elevation: 4,
                  color: Colors.white.withAlpha((0.85 * 255).round()),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.productNameShort,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                            Text(
                              product.productNameLarge,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: 2),

                            Text(
                              '${textStrings.brand}: ${product.brandDescription}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: 2),

                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    product.companyFullName,
                                    style: const TextStyle(fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 2),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                //Precio
                                child: Text(
                                  '${textStrings.price}: $formattedPrice ${product.currencyIso4217Code}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[800],
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 2),

                            Text(
                              '${product.lengthValue}L × ${product.widthValue}W x ${product.heightValue}H ${product.umDimensionSymbol}  (${product.massValue} ${product.umMassSymbol})',
                              style: const TextStyle(fontSize: 12),
                            ),

                            const SizedBox(height: 2),

                            Text(
                              '${textStrings.packagingType}: ${product.packagingTypeDescription}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              '${textStrings.materialType}: ${product.materialTypeDescription}',
                              style: const TextStyle(fontSize: 12),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              fullLocation,
                              style: const TextStyle(fontSize: 12),
                            ),

                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${textStrings.productSpecifications}: ${product.productSpecificationDescription}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.green[100],
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.description_outlined,
                                    size: 24,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),

                            // card imagen
                            Card(
                              elevation: 4,
                              color: Colors.white.withAlpha(
                                (0.85 * 255).round(),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {},
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (product.imageBase64.isNotEmpty)
                                          SizedBox(
                                            width: double.infinity,
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.memory(
                                                base64Decode(
                                                  product.imageBase64,
                                                ),
                                                fit: BoxFit.cover,
                                                height: 150, //altura imagen
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
