package com.idgroup.Intermediary.pSearchProducts;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class SearchProductsDTO {
    // Datos de la empresa
    private final Long empresaId;
    private final String empresaIdentificacion;
    private final String empresaNombre;

    // Tipo de identificación de la empresa
    private final String tipoIdentificacionCodigo;
    private final String tipoIdentificacionDescripcion;

    // Datos del producto
    private final Long productoId;
    private final String productoCodigo;
    private final String productoNombreCorto;
    private final String productoNombreLargo;

    // Datos del subgrupo
    private final Long subgrupoId;
    private final String subgrupoCodigo;
    private final String subgrupoDescripcion;

    // Datos del grupo
    private final Long grupoId;
    private final String grupoCodigo;
    private final String grupoDescripcion;

    // Datos de la ficha del producto
    private final Long fichaId;
    private final String fichaDescripcion;

    // Datos de marca
    private final String marcaCodigo;
    private final String marcaDescripcion;

    // Datos de tipo de empaque
    private final String tipoEmpaqueCodigo;
    private final String tipoEmpaqueDescripcion;

    // Datos de tipo de material
    private final String tipoMaterialCodigo;
    private final String tipoMaterialDescripcion;

    // Unidad de medida para dimensiones
    private final String umDimensionCodigo;
    private final String umDimensionDescripcion;
    private final String umDimensionSimbolo;
    private final Double valorLargo;
    private final Double valorAncho;
    private final Double valorAlto;

    // Unidad de medida para masa
    private final String umMasaCodigo;
    private final String umMasaDescripcion;
    private final String umMasaSimbolo;
    private final Double valorMasa;

    // Datos de precio y moneda
    private final Double valorPrecio;
    private final String monedaCodigo;
    private final String monedaDescripcion;
    private final String monedaSimbolo;
    private final String monedaCodigoIso4217;
    private final String separadorMiles;
    private final String separadorDecimales;
    private final Long cantidadDecimales;
    private final String posicion;

    // Datos de color
    private final String colorCodigo;
    private final String colorDescripcion;
    private final Long rojo;
    private final Long verde;
    private final Long azul;

    // Datos de imagen
    private final Long imagenId;
    private final Long imagenIdTipoArchivo;
    private final String imagenHash;
    private final String imagenNombre;
    private final String imagenExtension;
    private final Long imagenUbicacion;
    // Datos de División Administrativa
    private final Long idAdministrativeDivision;
    private final String country;
    private final String descripcionDepartamento;
    private final String descripcionMunicipio;
    private byte[] imagenBase64;

}