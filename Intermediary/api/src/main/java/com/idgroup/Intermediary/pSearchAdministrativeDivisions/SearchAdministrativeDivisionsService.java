package com.idgroup.Intermediary.pSearchAdministrativeDivisions;

import com.idgroup.Intermediary.pRegister.aRegisterDTO.SearchAdministrativeDivisionsDTO;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class SearchAdministrativeDivisionsService {

    @Autowired
    private SearchAdministrativeDivisionsRepository searchAdministrativeDivisionsRepository;

    public List<SearchAdministrativeDivisionsDTO> searchAdministrativeDivisionsBySearchTerm(String searchTerm) {
        List<Object[]> results = searchAdministrativeDivisionsRepository.searchAdministrativeDivisionsBySearchTerm(searchTerm);
        return results.stream()
                .map(this::mapToSearchAdministrativeDivisionsDTO)
                .collect(Collectors.toList());
    }

    public List<SearchAdministrativeDivisionsDTO> searchAdministrativeDivisionsByIdMunicipio(Long idMunicipio) {
        List<Object[]> results = searchAdministrativeDivisionsRepository.searchAdministrativeDivisionsByIdMunicipio(idMunicipio);
        return results.stream()
                .map(this::mapToSearchAdministrativeDivisionsDTO)
                .collect(Collectors.toList());
    }

    private SearchAdministrativeDivisionsDTO mapToSearchAdministrativeDivisionsDTO(Object[] row) {
        return new SearchAdministrativeDivisionsDTO(
                row[0] != null ? ((Number) row[0]).longValue() : null,           // id
                row[1] != null ? ((Number) row[1]).longValue() : null,           // geoidp
                (String) row[2],                                               // descripcion_geo
                row[3] != null ? ((Number) row[3]).longValue() : null,          // id_pais
                (String) row[4],                                               // codigo
                (String) row[5],                                               // country
                (String) row[6],                                               // descripcion_es
                (String) row[7],                                               // descripcion_en
                (String) row[8],                                               // descripcion_iso
                (String) row[9],                                               // codigo_dane
                (String) row[10],                                              // codigo_dian
                (String) row[11],                                              // codigo_iso_alfanumerico
                (String) row[12],                                              // codigo_iso_3166_1_alfa_2
                (String) row[13],                                              // codigo_iso_3166_1_alfa_3
                (String) row[14],                                              // indicativo_telefono
                (String) row[15],                                              // codigo_dominio_tdl
                row[16] != null ? ((Number) row[16]).longValue() : null,        // id_continent
                row[17] != null ? ((Number) row[17]).longValue() : null,        // id_currency_code
                row[18] != null ? ((Number) row[18]).longValue() : null,        // geoidd
                (String) row[19],                                              // codigo_departamento
                (String) row[20],                                              // descripcion_departamento
                (String) row[21],                                              // tipo_departamento
                row[22] != null ? ((Number) row[22]).longValue() : null,        // geoidm
                row[23] != null ? (String) row[23] : null,                     // codigo_municipio
                row[24] != null ? (String) row[24] : null,                     // descripcion_municipio
                row[25] != null ? (String) row[25] : null                      // tipo_municipio
        );
    }
}
