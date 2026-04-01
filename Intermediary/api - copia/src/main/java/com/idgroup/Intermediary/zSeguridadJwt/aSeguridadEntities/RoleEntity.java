package com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter
@Setter
@Table(name = RoleEntity.TABLE_NAME)
public class RoleEntity {

    public static final String TABLE_NAME = "t003c_roles";

    @Id
    @Column(name = "id", nullable = false)
    private Long id;

    @Column(name = "name", length = 32)
    private String name;
}