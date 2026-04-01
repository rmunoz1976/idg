package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T382eParametroTipoEntity;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T382eParametroTipoRepository extends JpaRepository<T382eParametroTipoEntity, Long> {

    String SQLTABLA = "t382e_parametro_tipo";

    @Query(value = "SELECT COUNT(*) FROM " + SQLTABLA + " t WHERE t.id <> ?1 " +
            "AND t.id_empresa = ?2 AND t.codigo = ?2", nativeQuery = true)
    Long countByCodigo(Long param01, Long idEmpresa, String codigo);

    @Query(value = "SELECT COUNT(*) FROM " + SQLTABLA + " t WHERE t.id <> ?1 " +
            "AND t.id_empresa = ?2 AND t.codigo = ?2", nativeQuery = true)
    Long countByDescripcion(Long id, Long idEmpresa, String codigo);

    @Modifying
    @Transactional
    @Query(value = "UPDATE " + SQLTABLA + " t SET t.id_empresa = ?1, t.id_usuario_creacion = ?2 " +
            " WHERE t.id_empresa IS NULL AND t.id_usuario_creacion IS NULL ", nativeQuery = true)
    int updateIdEmpresaIdUsuarioCreacion(Long idEmpresa, Long idUsuarioCreacion);

    @Query(value = "SELECT t.id FROM " + SQLTABLA + " t WHERE t.codigo = ?1 "
            + " AND t.id_empresa IS NULL AND t.id_usuario_creacion IS NULL ", nativeQuery = true)
    Long findByCodigo(String codigo);

    @Query(value = "SELECT COUNT(*) FROM " + SQLTABLA + " t WHERE t.codigo IN( ?1, ?2 ) " +
            " AND t.id_empresa IS NULL AND t.id_usuario_creacion IS NULL ", nativeQuery = true)
    Long countByParametroTipo(String codigo01, String codigo02);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, t.tipo, t.id_empresa, " +
            " t.id_estado_registro, t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T382eParametroTipoEntity> findByIdEmpresa(Long idEmpresa);
}
