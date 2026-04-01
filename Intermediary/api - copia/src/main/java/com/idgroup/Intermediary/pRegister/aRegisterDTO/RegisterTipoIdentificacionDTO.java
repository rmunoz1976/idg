package com.idgroup.Intermediary.pRegister.aRegisterDTO;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class RegisterTipoIdentificacionDTO {

    private Long id;
    private String codigo;
    private String descripcion;
    private int idTipoPersona;

    public RegisterTipoIdentificacionDTO(Long id, String codigo, String descripcion, int idTipoPersona) {
        this.id = id;
        this.codigo = codigo;
        this.descripcion = descripcion;
        this.idTipoPersona = idTipoPersona;
    }
}
