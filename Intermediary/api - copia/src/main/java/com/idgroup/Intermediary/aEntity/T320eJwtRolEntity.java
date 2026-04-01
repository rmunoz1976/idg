package com.idgroup.Intermediary.aEntity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

@Setter
@Getter
@Entity
@Table(name = "t320e_jwt_rol")
public class T320eJwtRolEntity {

    // Getters y Setters
    @Id
    @Column(name = "id")
    private Long id;

    @Column(name = "codigo", nullable = false, unique = true)
    private String codigo;
}