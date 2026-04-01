package com.idgroup.Intermediary.pRegister.aRegisterDTO;

import lombok.Getter;
import lombok.Setter;

@Setter
@Getter
public class RegisterJwtRolDTO {
    private Long id;
    private String codigo;
    private String alias;

    public RegisterJwtRolDTO() {
    }

    public RegisterJwtRolDTO(Long id, String codigo, String alias) {
        this.id = id;
        this.codigo = codigo;
        this.alias = alias;
    }
}
