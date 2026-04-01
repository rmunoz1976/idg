package com.idgroup.Intermediary.pRegister.aRegisterDTO;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class SearchAdministrativeDivisionsDTO {

    private Long id;
    private Long geoidp;
    private String descripcionGeo;
    private Long idPais;
    private String codigo;
    private String country;
    private String descripcionEs;
    private String descripcionEn;
    private String descripcionIso;
    private String codigoDane;
    private String codigoDian;
    private String codigoIsoAlfanumerico;
    private String codigoIso31661Alfa2;
    private String codigoIso31661Alfa3;
    private String indicativoTelefono;
    private String codigoDominioTdl;
    private Long idContinent;
    private Long idCurrencyCode;
    private Long geoidd;
    private String codigoDepartamento;
    private String descripcionDepartamento;
    private String tipoDepartamento;
    private Long geoidm;
    private String codigoMunicipio;
    private String descripcionMunicipio;
    private String tipoMunicipio;

    public SearchAdministrativeDivisionsDTO(
            Long id, Long geoidp, String descripcionGeo, Long idPais, String codigo,
            String country, String descripcionEs, String descripcionEn, String descripcionIso,
            String codigoDane, String codigoDian, String codigoIsoAlfanumerico,
            String codigoIso31661Alfa2, String codigoIso31661Alfa3, String indicativoTelefono,
            String codigoDominioTdl, Long idContinent, Long idCurrencyCode, Long geoidd,
            String codigoDepartamento, String descripcionDepartamento, String tipoDepartamento,
            Long geoidm, String codigoMunicipio, String descripcionMunicipio, String tipoMunicipio
    ) {
        this.id = id;
        this.geoidp = geoidp;
        this.descripcionGeo = descripcionGeo;
        this.idPais = idPais;
        this.codigo = codigo;
        this.country = country;
        this.descripcionEs = descripcionEs;
        this.descripcionEn = descripcionEn;
        this.descripcionIso = descripcionIso;
        this.codigoDane = codigoDane;
        this.codigoDian = codigoDian;
        this.codigoIsoAlfanumerico = codigoIsoAlfanumerico;
        this.codigoIso31661Alfa2 = codigoIso31661Alfa2;
        this.codigoIso31661Alfa3 = codigoIso31661Alfa3;
        this.indicativoTelefono = indicativoTelefono;
        this.codigoDominioTdl = codigoDominioTdl;
        this.idContinent = idContinent;
        this.idCurrencyCode = idCurrencyCode;
        this.geoidd = geoidd;
        this.codigoDepartamento = codigoDepartamento;
        this.descripcionDepartamento = descripcionDepartamento;
        this.tipoDepartamento = tipoDepartamento;
        this.geoidm = geoidm;
        this.codigoMunicipio = codigoMunicipio;
        this.descripcionMunicipio = descripcionMunicipio;
        this.tipoMunicipio = tipoMunicipio;
    }
}