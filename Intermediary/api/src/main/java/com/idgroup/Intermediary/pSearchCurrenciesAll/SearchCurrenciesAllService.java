package com.idgroup.Intermediary.pSearchCurrenciesAll;

import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class SearchCurrenciesAllService {

    private final SearchCurrenciesAllRepository searchCurrenciesAllRepository;

    public SearchCurrenciesAllService(SearchCurrenciesAllRepository searchCurrenciesAllRepository) {
        this.searchCurrenciesAllRepository = searchCurrenciesAllRepository;
    }

    public List<SearchCurrenciesAllDTO> searchCurrenciesAll() {
        List<SearchCurrenciesAllInterface> resultados = searchCurrenciesAllRepository.searchCurrenciesAll();

        return resultados.stream()
                .map(this::InterfaceToDto)
                .collect(Collectors.toList());
    }

    private SearchCurrenciesAllDTO InterfaceToDto(SearchCurrenciesAllInterface proyeccion) {
        return SearchCurrenciesAllDTO.builder()
                .idCountry(proyeccion.getIdCountry())
                .country(proyeccion.getCountry())
                .idMoneda(proyeccion.getIdMoneda())
                .descripcion(proyeccion.getDescripcion())
                .simbolo(proyeccion.getSimbolo())
                .codigoIso4217(proyeccion.getCodigoIso4217())
                .separadorMiles(proyeccion.getSeparadorMiles())
                .separadorDecimales(proyeccion.getSeparadorDecimales())
                .cantidadDecimales(proyeccion.getCantidadDecimales())
                .posicion(proyeccion.getPosicion())
                .formato(proyeccion.getFormato())
                .build();
    }
}