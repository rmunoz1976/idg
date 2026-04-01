package com.idgroup.Intermediary.pRegister.bRegisterEntity;

import jakarta.persistence.*;

@Entity
@Table(name = "t152t_administrative_divisions")
public class SearchAdministrativeDivisionsEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "geoidp", nullable = false)
    private Long geoidp;

    @Column(name = "descripcion_geo", nullable = false, length = 128)
    private String descripcionGeo;

    @Column(name = "id_pais", nullable = false)
    private Long idPais;

    @Column(name = "codigo", nullable = false, length = 16)
    private String codigo;

    @Column(name = "country", nullable = false, length = 128)
    private String country;

    @Column(name = "descripcion_es", nullable = false, length = 128)
    private String descripcionEs;

    @Column(name = "descripcion_en", nullable = false, length = 128)
    private String descripcionEn;

    @Column(name = "descripcion_iso", nullable = false, length = 128)
    private String descripcionIso;

    @Column(name = "codigo_dane", nullable = false, length = 16)
    private String codigoDane;

    @Column(name = "codigo_dian", nullable = false, length = 16)
    private String codigoDian;

    @Column(name = "codigo_iso_alfanumerico", nullable = false, length = 16)
    private String codigoIsoAlfanumerico;

    @Column(name = "codigo_iso_3166_1_alfa_2", nullable = false, length = 16)
    private String codigoIso31661Alfa2;

    @Column(name = "codigo_iso_3166_1_alfa_3", nullable = false, length = 16)
    private String codigoIso31661Alfa3;

    @Column(name = "indicativo_telefono", nullable = false, length = 16)
    private String indicativoTelefono;

    @Column(name = "codigo_dominio_tdl", nullable = false, length = 16)
    private String codigoDominioTdl;

    @Column(name = "id_continent", nullable = false)
    private Long idContinent;

    @Column(name = "id_currency_code", nullable = false)
    private Long idCurrencyCode;

    @Column(name = "geoidd", nullable = false)
    private Long geoidd;

    @Column(name = "codigo_departamento", nullable = false, length = 128)
    private String codigoDepartamento;

    @Column(name = "descripcion_departamento", nullable = false, length = 128)
    private String descripcionDepartamento;

    @Column(name = "tipo_departamento", nullable = false, length = 16)
    private String tipoDepartamento;

    @Column(name = "geoidm")
    private Long geoidm;

    @Column(name = "codigo_municipio", length = 128)
    private String codigoMunicipio;

    @Column(name = "descripcion_municipio", length = 128)
    private String descripcionMunicipio;

    @Column(name = "tipo_municipio", length = 16)
    private String tipoMunicipio;
}