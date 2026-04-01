package com.idgroup.Intermediary.pRegister.bRegisterEntity;

import jakarta.persistence.*;

@Entity
@Table(name = RegisterJwtRolEntity.TABLE_NAME)
public class RegisterJwtRolEntity {

    public static final String TABLE_NAME = "t320e_jwt_rol";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String codigo;
}
