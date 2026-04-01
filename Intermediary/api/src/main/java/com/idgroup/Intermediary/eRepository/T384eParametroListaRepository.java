package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T384eParametroListaEntity;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T384eParametroListaRepository extends JpaRepository<T384eParametroListaEntity, Long> {

    String SQLTABLA = "t384e_parametro_lista";

    @Query(value = "SELECT COUNT(*) FROM " + SQLTABLA + " t WHERE t.id <> ?1 " +
            "AND t.id_empresa = ?2 AND t.id_parametro_tipo = ?3 AND t.orden = ?4", nativeQuery = true)
    Long countByOrden(Long id, Long idEmpresa, Long idParametroTipo, Long orden);

    @Query(value = "SELECT COUNT(*) FROM " + SQLTABLA + " t WHERE t.id <> ?1 " +
            "AND t.id_empresa = ?2 AND t.id_parametro_tipo = ?3 AND t.codigo = ?4", nativeQuery = true)
    Long countByCodigo(Long id, Long idEmpresa, Long idParametroTipo, String codigo);

    @Query(value = "SELECT COUNT(*) FROM " + SQLTABLA + " t WHERE t.id <> ?1 " +
            "AND t.id_empresa = ?2 AND t.id_parametro_tipo = ?3 AND t.descripcion = ?4", nativeQuery = true)
    Long countByDescripcion(Long id, Long idEmpresa, Long idParametroTipo, String descripcion);

    @Query(value = "SELECT COUNT(*) FROM " + SQLTABLA + " t WHERE t.id <> ?1 " +
            "AND t.id_empresa = ?2 AND t.id_parametro_tipo = ?3 AND t.referencia = ?4", nativeQuery = true)
    Long countByReferencia(Long id, Long idEmpresa, Long idParametroTipo, String referencia);

    @Modifying
    @Transactional
    @Query(value = "UPDATE " + SQLTABLA + " t SET t.id_empresa = ?1, t.id_usuario_creacion = ?2 " +
            " WHERE t.id_empresa IS NULL AND t.id_usuario_creacion IS NULL ", nativeQuery = true)
    int updateIdEmpresaIdUsuarioCreacion(Long idEmpresa, Long idUsuarioCreacion);

    @Query(value = "SELECT COUNT(DISTINCT id_parametro_tipo) FROM " + SQLTABLA + " t1 "
            + " WHERE t1.id_parametro_tipo IN ( "
            + " SELECT t2.id FROM t382e_parametro_tipo t2 "
            + " WHERE t2.codigo IN ( ?1, ?2 ) )", nativeQuery = true)
    Long countByParametroLista(String codigo01, String codigo02);

    @Query(value = "SELECT t.id, t.id_parametro_tipo, t.fecha_inicio, t.fecha_final, " +
            " t.orden, t.codigo, t.descripcion, t.referencia, " +
            " t.valor_numerico, t.valor_alfanumerico, t.valor_booleano, " +
            " t.valor, t.id_empresa, t.id_estado_registro, " +
            " t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion, t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T384eParametroListaEntity> findByIdEmpresa(Long idEmpresa);
}