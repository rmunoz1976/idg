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
@Table(name = T536eProductoDocumentoEntity.TABLE_NAME)
public class T536eProductoDocumentoEntity {

    public static final String TABLE_NAME = "t536e_producto_documento";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "id_producto_ficha", nullable = false)
    private Long idProductoFicha;

    @Column(name = "id_tipo_archivo")
    private Long idTipoArchivo;

    @Lob
    //@JsonIgnore
    private byte[] base64;  // El contenido será un arreglo de bytes

    @Column(name = "hash")
    private String hash;

    @Column(name = "nombre")
    private String nombre;

    @Column(name = "extension")
    private String extension;

    @Column(name = "id_ubicacion", nullable = false)
    private Long idUbicacion;

    @Column(name = "id_empresa", nullable = false)
    private Long idEmpresa;

    @Column(name = "id_estado_registro")
    private Long idEstadoRegistro;

    @Column(name = "id_usuario_creacion")
    private Long idUsuarioCreacion;

    @Column(name = "fecha_creacion")
    private LocalDateTime fechaCreacion;

    @Column(name = "id_usuario_modificacion")
    private Long idUsuarioModificacion;

    @Column(name = "fecha_modificacion")
    private LocalDateTime fechaModificacion;
}


