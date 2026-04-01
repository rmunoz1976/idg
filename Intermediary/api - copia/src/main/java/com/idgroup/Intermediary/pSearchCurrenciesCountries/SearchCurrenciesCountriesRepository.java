package com.idgroup.Intermediary.pSearchCurrenciesCountries;

import com.idgroup.Intermediary.pRegister.bRegisterEntity.SearchCurrenciesCountriesEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SearchCurrenciesCountriesRepository
        extends JpaRepository<SearchCurrenciesCountriesEntity, Long> {

    @Query(value = """
            SELECT tm.id, gc.id idCountry, gc.country country,
            tm.id idMoneda,
            CONCAT(ROW_NUMBER() OVER(ORDER BY tm.descripcion, tm.codigo_iso_4217, gc.country), '. ', tm.descripcion)
            AS descripcion, 
            tm.simbolo simbolo,
            tm.codigo_iso_4217 codigoIso4217,
            tm.separador_miles separadorMiles, tm.separador_decimales separadorDecimales,
            tm.cantidad_decimales cantidadDecimales, tm.posicion posicion,
            CONCAT('e.g. ', tm.descripcion, ' (', tm.codigo_iso_4217, ') ',
            CASE
            WHEN tm.posicion = 'IZQUIERDA' THEN
            	CONCAT( tm.simbolo, REPLACE( REPLACE('9M870D', 'M', tm.separador_miles), 'D', tm.separador_decimales ),
            		CASE
            			WHEN tm.cantidad_decimales = 0 THEN ''
            			WHEN tm.cantidad_decimales = 1 THEN '1'
            			WHEN tm.cantidad_decimales = 2 THEN '12'
            			WHEN tm.cantidad_decimales = 3 THEN '123'
            			WHEN tm.cantidad_decimales = 4 THEN '1234'
            			ELSE SUBSTRING('1234', 1, LEAST(tm.cantidad_decimales, 4))
            		END
            	)
            WHEN tm.posicion = 'DERECHA' THEN
            	CONCAT( REPLACE( REPLACE('9M870D', 'M', tm.separador_miles), 'D', tm.separador_decimales ),
            		CASE
            			WHEN tm.cantidad_decimales = 0 THEN ''
            			WHEN tm.cantidad_decimales = 1 THEN '1'
            			WHEN tm.cantidad_decimales = 2 THEN '12'
            			WHEN tm.cantidad_decimales = 3 THEN '123'
            			WHEN tm.cantidad_decimales = 4 THEN '1234'
            			ELSE SUBSTRING('1234', 1, LEAST(tm.cantidad_decimales, 4))
            		END,
            		' ', tm.simbolo
            	)
            ELSE NULL
            END ) AS formato
            FROM t061c_geo_countries gC, t053c_geo_tipo_moneda tm
            WHERE gc.id_currency_code = tm.id
            AND UPPER(tm.descripcion) LIKE UPPER(CONCAT('%', :searchTerm, '%'))
            ORDER BY tm.descripcion, tm.codigo_iso_4217, gc.country;
            """, nativeQuery = true)
    List<Object[]> searchCurrenciesCountriesBySearchTerm(@Param("searchTerm") String searchTerm);
}
