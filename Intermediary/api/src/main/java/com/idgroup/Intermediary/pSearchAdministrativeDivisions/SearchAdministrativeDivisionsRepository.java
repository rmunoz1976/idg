package com.idgroup.Intermediary.pSearchAdministrativeDivisions;

import com.idgroup.Intermediary.pRegister.bRegisterEntity.SearchAdministrativeDivisionsEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SearchAdministrativeDivisionsRepository
        extends JpaRepository<SearchAdministrativeDivisionsEntity, Long> {

    @Query(value = """
            SELECT t.id, t.geoidp, t.descripcion_geo, t.id_pais, t.codigo,
            t.country, t.descripcion_es, t.descripcion_en, t.descripcion_iso,
            t.codigo_dane, t.codigo_dian,
            t.codigo_iso_alfanumerico, t.codigo_iso_3166_1_alfa_2, t.codigo_iso_3166_1_alfa_3,
            t.indicativo_telefono, t.codigo_dominio_tdl,
            t.id_continent, t.id_currency_code,
            t.geoidd, t.codigo_departamento, t.descripcion_departamento, t.tipo_departamento,
            t.geoidm, t.codigo_municipio,
            CONCAT(ROW_NUMBER() OVER(ORDER BY t.descripcion_municipio, t.descripcion_departamento),
            '. ', t.descripcion_municipio) 
            AS descripcion_municipio, 
            t.tipo_municipio
            FROM t152t_administrative_divisions t
            WHERE UPPER(t.descripcion_municipio) LIKE UPPER(CONCAT('%', :searchTerm, '%'))       
            ORDER BY t.descripcion_municipio, t.descripcion_departamento, t.descripcion_es
            """, nativeQuery = true)

    List<Object[]> searchAdministrativeDivisionsBySearchTerm(@Param("searchTerm") String searchTerm);

    @Query(value = """
            SELECT t.id, t.geoidp, t.descripcion_geo, t.id_pais, t.codigo,
            t.country, t.descripcion_es, t.descripcion_en, t.descripcion_iso,
            t.codigo_dane, t.codigo_dian,
            t.codigo_iso_alfanumerico, t.codigo_iso_3166_1_alfa_2, t.codigo_iso_3166_1_alfa_3,
            t.indicativo_telefono, t.codigo_dominio_tdl,
            t.id_continent, t.id_currency_code,
            t.geoidd, t.codigo_departamento, t.descripcion_departamento, t.tipo_departamento,
            t.geoidm, t.codigo_municipio, t.descripcion_municipio, t.tipo_municipio
            FROM t152t_administrative_divisions t
            WHERE t.id = :idMunicipio
            ORDER BY t.descripcion_municipio, t.descripcion_departamento, t.descripcion_es
            """, nativeQuery = true)
    List<Object[]> searchAdministrativeDivisionsByIdMunicipio(@Param("idMunicipio") Long idMunicipio);
}
