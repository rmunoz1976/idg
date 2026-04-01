package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T330eEmpresaEntity;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T330eEmpresaRepository extends JpaRepository<T330eEmpresaEntity, Long> {

    String SQLTABLA = "t330e_empresa";

    boolean existsByIdNotAndIdTipoIdentificacionAndIdentificacion(
            Long id, Long idTipoIdentificacion, String identificacion);

    boolean existsByIdTipoIdentificacionAndIdentificacion(
            Long idTipoIdentificacion, String identificacion);

    @Query(value = "SELECT ti.id, ti.codigo, ti.descripcion, ti.id_tipo_persona " +
            "FROM t214t_tipo_persona tp, t216t_tipo_identificacion ti " +
            "WHERE tp.codigo = ?1 " +
            "AND tp.id = ti.id_tipo_persona " +
            "ORDER BY ti.descripcion", nativeQuery = true)
    List<Long> findByTipoIdentificacionEmpresa(String codigo);

    @Query(value = "SELECT tp.codigo FROM t216t_tipo_identificacion ti, t214t_tipo_persona tp " +
            "WHERE ti.id = ?1 " +
            "AND ti.id_tipo_persona = tp.id", nativeQuery = true)
    String findByIdCodigo(Long id);

    @Modifying
    @Transactional
    @Query(value = "INSERT INTO t374e_empresa_contacto ( id, id_contacto, id_empresa ) " +
            "VALUES ( 0, ?1, ?2 ) ", nativeQuery = true)
    int insertT374eEmpresaContacto(Long idContacto, Long idEmpresa);

}


