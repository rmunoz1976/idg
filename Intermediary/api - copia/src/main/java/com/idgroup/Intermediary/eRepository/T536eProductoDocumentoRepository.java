package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aDto.T536eProductoDocumentoFullProjection;
import com.idgroup.Intermediary.aEntity.T536eProductoDocumentoEntity;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface T536eProductoDocumentoRepository extends JpaRepository<T536eProductoDocumentoEntity, Long> {

    String SQLTABLA = "t536e_producto_documento";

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
    List<T536eProductoDocumentoEntity> findAllWithFile();

    @Query(value = "SELECT pf.id_producto as idProducto, p.codigo as codigo, " +
            " p.nombre_corto as nombreCorto, " +
            " pd.id_producto_ficha as idProductoFicha, pf.descripcion as descripcion, " +
            " pd.id as id, pd.id_tipo_archivo as idTipoArchivo, " +
            " pd.base64 as base64, pd.hash as hash, pd.nombre as nombre, " +
            " pd.extension as extension, pd.id_ubicacion idUbicacion, " +
            " pd.id_empresa as idEmpresa, pd.id_estado_registro as idEstadoRegistro, " +
            " pd.id_usuario_creacion as idUsuarioCreacion, pd.fecha_creacion as fechaCreacion, " +
            " pd.id_usuario_modificacion as idUsuarioModificacion, " +
            " pd.fecha_modificacion as fechaModificacion " +
            " FROM t536e_producto_documento pd, t532e_producto_ficha pf, t528e_producto p " +
            " WHERE pd.id_empresa = ?1 " +
            " AND pd.id_producto_ficha = pf.id " +
            " AND pf.id_producto = p.id " +
            " AND (?2 = 0 OR pf.id = ?2) " +
            " ORDER BY p.nombre_corto, pf.descripcion", nativeQuery = true)
    List<T536eProductoDocumentoFullProjection> findDocumentoByEmpresaProductoFichaProjection(
            Long idEmpresa, Long idProductoFicha);

    @Transactional
    @Modifying
    @Query("UPDATE T536eProductoDocumentoEntity p SET " +
            "p.idUbicacion = :idUbicacion, " +
            "p.idEstadoRegistro = :idEstadoRegistro, " +
            "p.idUsuarioModificacion = :idUsuarioModificacion, " +
            "p.fechaModificacion = :fechaModificacion " +
            "WHERE p.id = :id")
    void updatePartialFieldsProductoDocumento(
            @Param("id") Long id,
            @Param("idUbicacion") Long idUbicacion,
            @Param("idEstadoRegistro") Long idEstadoRegistro,
            @Param("idUsuarioModificacion") Long idUsuarioModificacion,
            @Param("fechaModificacion") LocalDateTime fechaModificacion
    );
}

