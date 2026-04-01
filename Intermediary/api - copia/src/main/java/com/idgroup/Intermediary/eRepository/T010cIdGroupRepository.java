package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T010cIdGroupEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface T010cIdGroupRepository extends JpaRepository<T010cIdGroupEntity, Long> {

    String SQLTABLA = "t010c_idgroup";

    boolean existsByIdNotAndCodigo(Long id, String codigo);

    boolean existsByIdNotAndNit(Long id, Long nit);

    boolean existsByIdNotAndNombreCorto(Long id, String nombreCorto);

    boolean existsByIdNotAndNombreLargo(Long id, String nombreLargo);

    boolean existsByIdNotAndSigla(Long id, String sigla);
}
