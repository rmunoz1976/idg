package com.idgroup.Intermediary.zSeguridadJwt.aSeguridadEntities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter
@Setter
@Table(name = ApplicationVersionEntity.TABLE_NAME)
public class ApplicationVersionEntity {

    public static final String TABLE_NAME = "t025c_aplicacion";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String version;
}
