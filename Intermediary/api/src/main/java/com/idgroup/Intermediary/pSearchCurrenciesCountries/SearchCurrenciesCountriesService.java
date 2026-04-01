package com.idgroup.Intermediary.pSearchCurrenciesCountries;

import com.idgroup.Intermediary.pRegister.aRegisterDTO.SearchCurrenciesCountriesDTO;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class SearchCurrenciesCountriesService {

    @Autowired
    private SearchCurrenciesCountriesRepository searchCurrenciesCountriesRepository;

    public List<SearchCurrenciesCountriesDTO> searchCurrenciesCountriesBySearchTerm(String searchTerm) {
        List<Object[]> results = searchCurrenciesCountriesRepository.searchCurrenciesCountriesBySearchTerm(searchTerm);
        return results.stream()
                .map(this::mapToSearchCurrenciesCountriesDTO)
                .collect(Collectors.toList());
    }

    private SearchCurrenciesCountriesDTO mapToSearchCurrenciesCountriesDTO(Object[] row) {
        return new SearchCurrenciesCountriesDTO(
                row[0] != null ? ((Number) row[0]).longValue() : null,       // id
                row[1] != null ? ((Number) row[1]).longValue() : null,       // idCountry
                (String) row[2],                                             // country
                row[3] != null ? ((Number) row[3]).longValue() : null,       // idMoneda
                (String) row[4],                                             // descripcion
                (String) row[5],                                             // simbolo
                (String) row[6],                                             // codigoIso4217
                (String) row[7],                                             // separadorMiles
                (String) row[8],                                             // separadorDecimales
                row[9] != null ? ((Number) row[9]).longValue() : null,        // cantidadDecimales
                (String) row[10],                                            // posicion
                (String) row[11]                                             // formato
        );
    }
}
