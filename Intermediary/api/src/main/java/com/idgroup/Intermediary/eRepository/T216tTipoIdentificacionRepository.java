package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T216tTipoIdentificacionEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T216tTipoIdentificacionRepository extends JpaRepository<T216tTipoIdentificacionEntity, Long> {

    String SQLTABLA = "t216t_tipo_identificacion";

    boolean existsByIdNotAndCodigo(Long id, String codigo);

    boolean existsByIdNotAndDescripcion(Long id, String descripcion);

    @Query(value = """
              SELECT ti.id, ti.codigo, ti.descripcion, ti.id_tipo_persona
                FROM t216t_tipo_identificacion ti
               WHERE ti.id = :searchTerm
               ORDER BY ti.descripcion
            """, nativeQuery = true)
    List<Object[]> findAllTipoIdentificacionRegisterByIdParam(@Param("searchTerm") int searchTerm);

    @Query(value = """
              SELECT ti.id, ti.codigo, ti.descripcion, ti.id_tipo_persona
                FROM ti ti
               WHERE ti.id_tipo_persona = :searchTerm
               ORDER BY ti.descripcion
            """, nativeQuery = true)
    List<Object[]> findAllTipoIdentificacionByIdTipoPersonaParam(@Param("searchTerm") int searchTerm);
}
