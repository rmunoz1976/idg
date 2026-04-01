package com.idgroup.Intermediary.pSearchProducts;

public interface SearchProductsInterface {

    // Datos de la empresa
    Long getEmpresaId();

    String getEmpresaIdentificacion();

    String getEmpresaNombre();

    // Tipo de identificación de la empresa
    String getTipoIdentificacionCodigo();

    String getTipoIdentificacionDescripcion();

    // Datos del producto
    Long getProductoId();

    String getProductoCodigo();

    String getProductoNombreCorto();

    String getProductoNombreLargo();

    // Datos del subgrupo
    Long getSubgrupoId();

    String getSubgrupoCodigo();

    String getSubgrupoDescripcion();

    // Datos del grupo
    Long getGrupoId();

    String getGrupoCodigo();

    String getGrupoDescripcion();

    // Datos de la ficha del producto
    Long getFichaId();

    String getFichaDescripcion();

    // Datos de marca
    String getMarcaCodigo();

    String getMarcaDescripcion();

    // Datos de tipo de empaque
    String getTipoEmpaqueCodigo();

    String getTipoEmpaqueDescripcion();

    // Datos de tipo de material
    String getTipoMaterialCodigo();

    String getTipoMaterialDescripcion();

    // Unidad de medida para dimensiones
    String getUmDimensionCodigo();

    String getUmDimensionDescripcion();

    String getUmDimensionSimbolo();

    Double getValorLargo();

    Double getValorAncho();

    Double getValorAlto();

    // Unidad de medida para masa
    String getUmMasaCodigo();

    String getUmMasaDescripcion();

    String getUmMasaSimbolo();

    Double getValorMasa();

    // Datos de precio y moneda
    Double getValorPrecio();

    String getMonedaCodigo();

    String getMonedaDescripcion();

    String getMonedaSimbolo();

    String getMonedaCodigoIso4217();

    String getSeparadorMiles();

    String getSeparadorDecimales();

    Long getCantidadDecimales();

    String getPosicion();

    // Datos de color
    String getColorCodigo();

    String getColorDescripcion();

    Long getRojo();

    Long getVerde();

    Long getAzul();

    // Datos de Imagen
    Long getImagenId();

    Long getImagenIdTipoArchivo();

    byte[] getImagenBase64();

    String getImagenHash();

    String getImagenNombre();

    String getImagenExtension();

    Long getImagenUbicacion();

    // Datos de División Administrativa
    Long getIdAdministrativeDivision();

    String getCountry();

    String getDescripcionDepartamento();

    String getDescripcionMunicipio();

}
