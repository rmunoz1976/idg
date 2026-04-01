package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aDto.T533eProductoImagenFullProjection;
import com.idgroup.Intermediary.aEntity.T533eProductoImagenEntity;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface T533eProductoImagenRepository extends JpaRepository<T533eProductoImagenEntity, Long> {

    String SQLTABLA = "t533e_producto_imagen";

    boolean existsByHashAndIdEmpresaAndIdProductoFichaAndIdNot(
            String hash,
            Long idEmpresa,
            Long idProductoFicha,
            Long id
    );

    @Query(value = "SELECT t.id FROM t190t_tipo_archivo t WHERE UPPER(t.extension) = UPPER(?1)",
            nativeQuery = true)
    Long findByExtension(String extension);

    @Query(value = "SELECT t.id, t.id_producto_ficha, t.id_tipo_archivo, t.base64, " +
            " t.hash, t.nombre, t.extension, t.id_ubicacion, t.id_empresa, t.id_estado_registro, " +
            " t.id_usuario_creacion, t.fecha_creacion," +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t " +
            " ORDER BY t.nombre, t.extension", nativeQuery = true)
    List<T533eProductoImagenEntity> findAllWithFile();

    @Query(value = "SELECT pf.id_producto as idProducto, p.codigo as codigo, " +
            " p.nombre_corto as nombreCorto, " +
            " pi.id_producto_ficha as idProductoFicha, pf.descripcion as descripcion, " +
            " pi.id as id, pi.id_tipo_archivo as idTipoArchivo, " +
            " pi.base64 as base64, pi.hash as hash, pi.nombre as nombre, " +
            " pi.extension as extension, pi.id_ubicacion idUbicacion, " +
            " pi.id_empresa as idEmpresa, pi.id_estado_registro as idEstadoRegistro, " +
            " pi.id_usuario_creacion as idUsuarioCreacion, pi.fecha_creacion as fechaCreacion, " +
            " pi.id_usuario_modificacion as idUsuarioModificacion, " +
            " pi.fecha_modificacion as fechaModificacion " +
            " FROM t533e_producto_imagen pi, t532e_producto_ficha pf, t528e_producto p " +
            " WHERE pi.id_empresa = ?1 " +
            " AND pi.id_producto_ficha = pf.id " +
            " AND pf.id_producto = p.id " +
            " AND (?2 = 0 OR pf.id = ?2) " +
            " ORDER BY p.nombre_corto, pf.descripcion", nativeQuery = true)
    List<T533eProductoImagenFullProjection> findImagenByEmpresaProductoFichaProjection(
            Long idEmpresa, Long idProductoFicha);

    @Transactional
    @Modifying
    @Query("UPDATE T533eProductoImagenEntity p SET " +
            "p.idUbicacion = :idUbicacion, " +
            "p.idEstadoRegistro = :idEstadoRegistro, " +
            "p.idUsuarioModificacion = :idUsuarioModificacion, " +
            "p.fechaModificacion = :fechaModificacion " +
            "WHERE p.id = :id")
    void updatePartialFieldsProductoImagen(
            @Param("id") Long id,
            @Param("idUbicacion") Long idUbicacion,
            @Param("idEstadoRegistro") Long idEstadoRegistro,
            @Param("idUsuarioModificacion") Long idUsuarioModificacion,
            @Param("fechaModificacion") LocalDateTime fechaModificacion
    );
}

