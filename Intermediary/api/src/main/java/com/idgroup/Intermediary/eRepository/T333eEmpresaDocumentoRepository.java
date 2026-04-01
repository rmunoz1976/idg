
package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aDto.T333eEmpresaDocumentoFullProjection;
import com.idgroup.Intermediary.aEntity.T333eEmpresaDocumentoEntity;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface T333eEmpresaDocumentoRepository extends JpaRepository<T333eEmpresaDocumentoEntity, Long> {

    String SQLTABLA = "t333e_empresa_documento";

    boolean existsByHashAndIdEmpresaAndIdNot(
            String hash,
            Long idEmpresa,
            Long id
    );

    @Query(value = "SELECT t.id FROM t190t_tipo_archivo t WHERE UPPER(t.extension) = UPPER(?1)",
            nativeQuery = true)
    Long findByExtension(String extension);

    @Query(value = "SELECT t.id, t.id_tipo_archivo, t.base64, " +
            " t.hash, t.nombre, t.extension, t.id_ubicacion, t.id_empresa, t.id_estado_registro, " +
            " t.id_usuario_creacion, t.fecha_creacion," +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t " +
            " ORDER BY t.nombre, t.extension", nativeQuery = true)
    List<T333eEmpresaDocumentoEntity> findAllWithFile();

    @Query(value = "SELECT pd.id as id, p.identificacion as identificacion, " +
            " p.nombre_completo as nombreCompleto, p.sigla as sigla, " +
            " pd.id_tipo_archivo as idTipoArchivo, " +
            " pd.base64 as base64, pd.hash as hash, pd.nombre as nombre, " +
            " pd.extension as extension, pd.id_ubicacion idUbicacion, " +
            " pd.id_empresa as idEmpresa, pd.id_estado_registro as idEstadoRegistro, " +
            " pd.id_usuario_creacion as idUsuarioCreacion, pd.fecha_creacion as fechaCreacion, " +
            " pd.id_usuario_modificacion as idUsuarioModificacion, " +
            " pd.fecha_modificacion as fechaModificacion " +
            " FROM t333e_empresa_documento pd, t330e_empresa p " +
            " WHERE pd.id_empresa = ?1 " +
            " AND pd.id_empresa = p.id " +
            " ORDER BY p.nombre_completo", nativeQuery = true)
    List<T333eEmpresaDocumentoFullProjection> findDocumentoByEmpresaProjection(
            Long idEmpresa);

    @Transactional
    @Modifying
    @Query("UPDATE T333eEmpresaDocumentoEntity p SET " +
            "p.idUbicacion = :idUbicacion, " +
            "p.idEstadoRegistro = :idEstadoRegistro, " +
            "p.idUsuarioModificacion = :idUsuarioModificacion, " +
            "p.fechaModificacion = :fechaModificacion " +
            "WHERE p.id = :id")
    void updatePartialFieldsEmpresaDocumento(
            @Param("id") Long id,
            @Param("idUbicacion") Long idUbicacion,
            @Param("idEstadoRegistro") Long idEstadoRegistro,
            @Param("idUsuarioModificacion") Long idUsuarioModificacion,
            @Param("fechaModificacion") LocalDateTime fechaModificacion
    );
}
