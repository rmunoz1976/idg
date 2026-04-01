package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T214tTipoPersonaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface T214tTipoPersonaRepository extends JpaRepository<T214tTipoPersonaEntity, Long> {

    String SQLTABLA = "t214t_tipo_persona";

    boolean existsByIdNotAndCodigo(Long id, String codigo);

    boolean existsByIdNotAndDescripcion(Long id, String descripcion);
}
