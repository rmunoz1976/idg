package com.idgroup.Intermediary.pRegister.aRegisterDTO;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class SearchCurrenciesCountriesDTO {
    private final Long id;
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

    public SearchCurrenciesCountriesDTO(
            Long id, Long idCountry, String country, Long idMoneda,
            String descripcion, String simbolo, String codigoIso4217,
            String separadorMiles, String separadorDecimales, Long cantidadDecimales,
            String posicion, String formato
    ) {
        this.id = id;
        this.idCountry = idCountry;
        this.country = country;
        this.idMoneda = idMoneda;
        this.descripcion = descripcion;
        this.simbolo = simbolo;
        this.codigoIso4217 = codigoIso4217;
        this.separadorMiles = separadorMiles;
        this.separadorDecimales = separadorDecimales;
        this.cantidadDecimales = cantidadDecimales;
        this.posicion = posicion;
        this.formato = formato;
    }

}