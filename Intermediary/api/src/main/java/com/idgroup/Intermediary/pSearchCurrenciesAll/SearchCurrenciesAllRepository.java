package com.idgroup.Intermediary.pSearchCurrenciesAll;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SearchCurrenciesAllRepository
        extends JpaRepository<SearchCurrenciesAllEntity, Long> {

    @Query(value = """
            SELECT gc.id idCountry, gc.country country,
            tm.id idMoneda, tm.descripcion descripcion, tm.simbolo simbolo,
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
            ORDER BY gc.country, tm.descripcion, tm.codigo_iso_4217;
            """, nativeQuery = true)
    List<SearchCurrenciesAllInterface> searchCurrenciesAll();
}