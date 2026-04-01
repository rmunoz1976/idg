package com.idgroup.Intermediary.geoDivisiones.featurecodes_en;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface FeatureCodesEnRepository extends JpaRepository<FeatureCodesEnEntity, Long> {
    // Puedes añadir métodos personalizados de consulta aquí si los necesitas
}