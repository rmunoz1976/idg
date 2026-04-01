package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T338eCargoEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T338eCargoRepository extends JpaRepository<T338eCargoEntity, Long> {

    String SQLTABLA = "t338e_cargo";

    boolean existsByIdNotAndIdEmpresaAndCodigo(Long id, Long idEmpresa, String descripcion);

    boolean existsByIdNotAndIdEmpresaAndDescripcion(Long id, Long idEmpresa, String descripcion);

    @Query(value = "SELECT COALESCE(MAX(t.id), 0) FROM " + SQLTABLA + " t", nativeQuery = true)
    Long findMaxId();

    @Query(value = "SELECT t.id FROM " + SQLTABLA + " t " +
            "WHERE t.id_empresa = ?1 " +
            "AND t.descripcion = ?2 ", nativeQuery = true)
    Long findByDescripcion(Long idEmpresa, String Param02);

    @Query(value = "SELECT t.id, t.codigo, t.descripcion, " +
            " t.id_empresa, t.id_estado_registro,  " +
            " t.id_usuario_creacion, t.fecha_creacion, " +
            " t.id_usuario_modificacion,t.fecha_modificacion " +
            " FROM " + SQLTABLA + " t " + " WHERE t.id_empresa = ?1 " +
            " ORDER BY t.descripcion, t.codigo", nativeQuery = true)
    List<T338eCargoEntity> findByIdEmpresa(Long idEmpresa);
}