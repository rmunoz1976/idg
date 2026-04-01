package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T132tMagnitudMedidaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface T132tMagnitudMedidaRepository extends JpaRepository<T132tMagnitudMedidaEntity, Long> {

    String SQLTABLA = "t132t_magnitud_medida";

    boolean existsByIdNotAndCodigo(Long id, String codigo);

    boolean existsByIdNotAndDescripcionEs(Long id, String descripcionEs);

    boolean existsByIdNotAndDescripcionEn(Long id, String descripcionEn);
}
