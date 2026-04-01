package com.idgroup.Intermediary.pSearchProducts;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SearchProductsRepository
        extends JpaRepository<SearchProductsEntity, Long> {

    @Query(value = """
               SELECT
                e.id AS empresaId,
                e.identificacion AS empresaIdentificacion,
                e.nombre_completo AS empresaNombre,
                ti.codigo AS tipoIdentificacionCodigo,
                ti.descripcion AS tipoIdentificacionDescripcion,
                p.id AS productoId,
                p.codigo AS productoCodigo,
                p.nombre_corto AS productoNombreCorto,
                p.nombre_largo AS productoNombreLargo,
                sg.id AS subgrupoId,
                sg.codigo AS subgrupoCodigo,
                sg.descripcion AS subgrupoDescripcion,
                gp.id AS grupoId,
                gp.codigo AS grupoCodigo,
                gp.descripcion AS grupoDescripcion,
                pf.id AS fichaId,
                pf.descripcion AS fichaDescripcion,
                m.codigo AS marcaCodigo,
                m.descripcion AS marcaDescripcion,
                te.codigo AS tipoEmpaqueCodigo,
                te.descripcion AS tipoEmpaqueDescripcion,
                tm.codigo AS tipoMaterialCodigo,
                tm.descripcion AS tipoMaterialDescripcion,
                um_dim.codigo AS umDimensionCodigo,
                um_dim.descripcion AS umDimensionDescripcion,
                um_dim.simbolo AS umDimensionSimbolo,
                pf.valor_largo AS valorLargo,
                pf.valor_ancho AS valorAncho,
                pf.valor_alto AS valorAlto,
                um_masa.codigo AS umMasaCodigo,
                um_masa.descripcion AS umMasaDescripcion,
                um_masa.simbolo AS umMasaSimbolo,
                pf.valor_masa AS valorMasa,
                pf.valor_precio AS valorPrecio,
                mon.codigo AS monedaCodigo,
                mon.descripcion AS monedaDescripcion,
                mon.simbolo AS monedaSimbolo,
                mon.codigo_iso_4217 AS monedaCodigoIso4217,
                mon.separador_miles AS separadorMiles,
                mon.separador_decimales AS separadorDecimales,
                mon.cantidad_decimales AS cantidadDecimales,
                mon.posicion AS posicion,
                c.codigo AS colorCodigo,
                c.descripcion AS colorDescripcion,
                c.rojo AS rojo,
                c.verde AS verde,
                c.azul AS azul,
                pa.id AS imagenId,
                pa.id_tipo_archivo AS imagenIdTipoArchivo,
                pa.base64 AS imagenBase64,
                pa.hash AS imagenHash,
                pa.nombre AS imagenNombre,
                pa.extension AS imagenExtension,
                pa.id_ubicacion AS imagenIdUbicacion,
                ad.id idAdministrativeDivision,
                ad.country,
                ad.descripcion_departamento,
                ad.descripcion_municipio
            FROM
                t330e_empresa e
                INNER JOIN t216t_tipo_identificacion ti ON e.id_tipo_identificacion = ti.id
                INNER JOIN t528e_producto p ON p.id_empresa = e.id
                INNER JOIN t525e_subgrupo_producto sg ON p.id_subgrupo_producto = sg.id AND sg.id_empresa = e.id
                INNER JOIN t522e_grupo_producto gp ON sg.id_grupo_producto = gp.id AND gp.id_empresa = e.id
                INNER JOIN t532e_producto_ficha pf ON pf.id_producto = p.id
                INNER JOIN t533e_producto_imagen pa ON pf.id = pa.id_producto_ficha AND pa.id_empresa = e.id
                INNER JOIN t342e_tipo_empaque te ON pf.id_tipo_empaque = te.id AND te.id_empresa = e.id
                INNER JOIN t340e_tipo_material tm ON te.id_tipo_material = tm.id AND tm.id_empresa = e.id
                INNER JOIN t346e_unidad_medida um_dim ON pf.id_um_dimension = um_dim.id AND um_dim.id_empresa = e.id
                INNER JOIN t346e_unidad_medida um_masa ON pf.id_um_masa = um_masa.id AND um_masa.id_empresa = e.id
                INNER JOIN t362e_marca m ON pf.id_marca = m.id AND m.id_empresa = e.id
                INNER JOIN t352e_color c ON pf.id_color = c.id AND c.id_empresa = e.id
                INNER JOIN t360e_moneda mon ON pf.id_moneda = mon.id AND mon.id_empresa = e.id
                INNER JOIN t152t_administrative_divisions ad ON pf.id_municipio = ad.id
            WHERE
                CASE
                    WHEN :opcion = 'Products' THEN UPPER(p.nombre_largo) LIKE UPPER(CONCAT('%', :searchTerm, '%'))
                    WHEN :opcion = 'Company' THEN UPPER(e.nombre_completo) LIKE UPPER(CONCAT('%', :searchTerm, '%'))
                    WHEN :opcion = 'Countries' THEN UPPER(ad.country) LIKE UPPER(CONCAT('%', :searchTerm, '%'))
                END
            AND pa.id_ubicacion = 1
            ORDER BY e.nombre_completo, p.nombre_corto, pf.descripcion
            """, nativeQuery = true)
    List<SearchProductsInterface> searchProductOption(
            @Param("opcion") String opcion,
            @Param("searchTerm") String searchTerm);
}

//, 5 calificacion, true esDestacado