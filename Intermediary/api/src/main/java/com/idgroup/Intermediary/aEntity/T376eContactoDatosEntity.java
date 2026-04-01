package com.idgroup.Intermediary.aEntity;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.validation.annotation.Validated;

import java.time.LocalDateTime;

@Entity
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Getter
@Setter
@Validated
@Table(name = T376eContactoDatosEntity.TABLE_NAME)
public class T376eContactoDatosEntity {

    public static final String TABLE_NAME = "t376e_contacto_datos";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "id_municipio", nullable = false)
    private Long idMunicipio;

    @Column(name = "direccion", nullable = false)
    private String direccion;

    @Column(name = "telefono", nullable = false)
    private String telefono;

    @Column(name = "celular", nullable = false)
    private String celular;

    @Column(name = "id_cargo", nullable = false)
    private Long idCargo;

    @Column(name = "id_contacto", nullable = false)
    private Long idContacto;

    @Column(name = "id_estado_registro", nullable = false)
    private Long idEstadoRegistro;

    @Column(name = "id_usuario_creacion", nullable = false)
    private Long idUsuarioCreacion;

    @Column(name = "fecha_creacion", nullable = false)
    private LocalDateTime fechaCreacion;

    @Column(name = "id_usuario_modificacion", nullable = false)
    private Long idUsuarioModificacion;

    @Column(name = "fecha_modificacion", nullable = false)
    private LocalDateTime fechaModificacion;
}


