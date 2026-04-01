package com.idgroup.Intermediary.pRegister.aRegisterDTO;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter

public class RegisterMunicipioDTO {

    private Long t146tId;
    private String t146tCodigo;
    private String t146tDescripcion1;
    private String t146tDescripcion2;
    private String t146tDescripcionIngles;
    private String t146tDescripcionIso;
    private String t146tCodigoDane;
    private String t146tCodigoDian;
    private String t146tCodigoIsoAlfanumerico;
    private String t146tCodigoIso31661Alfa2;
    private String t146tCodigoIso31661Alfa3;
    private String t146tIndicativoTelefono;
    private String t146tCodigoDominioTdl;

    private Long t148tId;
    private String t148tCodigo;
    private String t148tDescripcion;
    private String t148tDescripcion2;
    private String t148tCodigoDane;
    private String t148tCodigoDian;
    private String t148tCodigoIso31662;
    private String t148tIndicativoTelefono;

    private Long t150tId;
    private String t150tCodigo;
    private String t150tDescripcion;
    private String t150tCodigoDane;
    private String t150tCodigoDian;
    private String t150tIndicativoTelefono;

    // Constructor que acepta todos los campos de la consulta
    public RegisterMunicipioDTO(
            Long t146tId, String t146tCodigo, String t146tDescripcion1, String t146tDescripcion2,
            String t146tDescripcionIngles, String t146tDescripcionIso, String t146tCodigoDane,
            String t146tCodigoDian, String t146tCodigoIsoAlfanumerico, String t146tCodigoIso31661Alfa2,
            String t146tCodigoIso31661Alfa3, String t146tIndicativoTelefono, String t146tCodigoDominioTdl,
            Long t148tId, String t148tCodigo, String t148tDescripcion, String t148tDescripcion2,
            String t148tCodigoDane, String t148tCodigoDian, String t148tCodigoIso31662,
            String t148tIndicativoTelefono, Long t150tId, String t150tCodigo, String t150tDescripcion,
            String t150tCodigoDane, String t150tCodigoDian, String t150tIndicativoTelefono
    ) {
        this.t146tId = t146tId;
        this.t146tCodigo = t146tCodigo;
        this.t146tDescripcion1 = t146tDescripcion1;
        this.t146tDescripcion2 = t146tDescripcion2;
        this.t146tDescripcionIngles = t146tDescripcionIngles;
        this.t146tDescripcionIso = t146tDescripcionIso;
        this.t146tCodigoDane = t146tCodigoDane;
        this.t146tCodigoDian = t146tCodigoDian;
        this.t146tCodigoIsoAlfanumerico = t146tCodigoIsoAlfanumerico;
        this.t146tCodigoIso31661Alfa2 = t146tCodigoIso31661Alfa2;
        this.t146tCodigoIso31661Alfa3 = t146tCodigoIso31661Alfa3;
        this.t146tIndicativoTelefono = t146tIndicativoTelefono;
        this.t146tCodigoDominioTdl = t146tCodigoDominioTdl;
        this.t148tId = t148tId;
        this.t148tCodigo = t148tCodigo;
        this.t148tDescripcion = t148tDescripcion;
        this.t148tDescripcion2 = t148tDescripcion2;
        this.t148tCodigoDane = t148tCodigoDane;
        this.t148tCodigoDian = t148tCodigoDian;
        this.t148tCodigoIso31662 = t148tCodigoIso31662;
        this.t148tIndicativoTelefono = t148tIndicativoTelefono;
        this.t150tId = t150tId;
        this.t150tCodigo = t150tCodigo;
        this.t150tDescripcion = t150tDescripcion;
        this.t150tCodigoDane = t150tCodigoDane;
        this.t150tCodigoDian = t150tCodigoDian;
        this.t150tIndicativoTelefono = t150tIndicativoTelefono;
    }
}
