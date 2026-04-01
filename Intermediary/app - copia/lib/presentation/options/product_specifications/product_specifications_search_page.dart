import 'package:app/bases/widget/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/presentation/searchs_administrative_divisions/searchs_administrative_divisions_model.dart';
import 'package:app/utils/logs/logger.dart';
import 'package:app/core/constans/app_constants.dart';

final _textStrings = const ProductSpecificationsStrings();

class ProductSpecificationsSearchPage extends StatefulWidget {
  final TextEditingController controller;
  final String? errorText;
  final Function(String) onSearchChanged;
  final Function(int) onItemSelected;
  final Future<List<SearchAdministrativeDivisions>> Function(String)
  fetchSearchFunction;
  final Future<List<SearchAdministrativeDivisions>> Function(int)
  fetchByIdFunction;

  const ProductSpecificationsSearchPage({
    super.key,
    required this.controller,
    required this.errorText,
    required this.onSearchChanged,
    required this.onItemSelected,
    required this.fetchSearchFunction,
    required this.fetchByIdFunction,
  });

  @override
  State<ProductSpecificationsSearchPage> createState() =>
      _ProductSpecificationsSearchPageState();
}

class _ProductSpecificationsSearchPageState
    extends State<ProductSpecificationsSearchPage> {
  List<SearchAdministrativeDivisions> _administrativeDivisions = [];
  bool _isSearching = false;
  bool _hasAdministrativeDivisionsLoaded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          controller: widget.controller,
          label: _textStrings.nameAdministrativeDivisions,
          hintText: _textStrings.hintAdministrativeDivisions,
          prefixIcon: Icons.location_city,
          suffixIcon: Icons.search,
          onChanged: (query) {
            if (query.isNotEmpty) {
              _hasAdministrativeDivisionsLoaded = false;
            }
            if (_hasAdministrativeDivisionsLoaded) {
              return;
            }
            if (query.length >= 3) {
              _onSearchChanged(query);
            } else {
              setState(() {
                _administrativeDivisions = [];
              });
            }
          },
          onTap: () {},
          errorText: widget.errorText,
        ),

        if (_isSearching)
          const Center(child: CircularProgressIndicator())
        else if (_administrativeDivisions.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200, minHeight: 0),
            child: ListView.builder(
              physics: const ClampingScrollPhysics(),
              shrinkWrap: true,
              itemCount: _administrativeDivisions.length,
              itemBuilder: (context, index) {
                final divisions = _administrativeDivisions[index];
                if (!_hasAdministrativeDivisionsLoaded) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 0.9),
                    child: Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.only(
                        left: 10.0,
                        right: 10.0,
                        top: 0.0,
                        bottom: 5.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: SizedBox(
                        height: 30,
                        width: double.infinity,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            setState(() {
                              widget.controller.text =
                                  divisions.displayLocation;
                              widget.onItemSelected(
                                divisions.idAdministativeDivision,
                              );
                              _administrativeDivisions = [];
                              _hasAdministrativeDivisionsLoaded = false;
                            });
                          },
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                divisions.displayLocation,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ),
      ],
    );
  }

  void _onSearchChanged(String query) async {
    setState(() => _isSearching = true);

    try {
      final results = await widget.fetchSearchFunction(query);

      if (!mounted) return;

      setState(() {
        _administrativeDivisions = results;
        _isSearching = false;
      });
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      if (!mounted) return;
      setState(() {
        _isSearching = false;
      });
    }
  }
}
