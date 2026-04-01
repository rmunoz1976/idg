package com.idgroup.Intermediary.pSearchCurrenciesAll;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class SearchCurrenciesAllDTO {
    private final Long idCountry;
    private final String country;
    private final Long idMoneda;
    private final String descripcion;
    private final String simbolo;
    private final String codigoIso4217;
    private final String separadorMiles;
    private final String separadorDecimales;
    private final Long cantidadDecimales;
    private final String posicion;
    private final String formato;
}