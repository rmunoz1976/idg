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
@Table(name = T330eEmpresaEntity.TABLE_NAME)
public class T330eEmpresaEntity {

    public static final String TABLE_NAME = "t330e_empresa";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "id_tipo_identificacion", nullable = false)
    private Long idTipoIdentificacion;

    @Column(name = "identificacion", nullable = false)
    private String identificacion;

    @Column(name = "dv", nullable = false)
    private String dv;

    @Column(name = "sigla")
    private String sigla;

    @Column(name = "nombre_completo", nullable = false)
    private String nombreCompleto;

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
