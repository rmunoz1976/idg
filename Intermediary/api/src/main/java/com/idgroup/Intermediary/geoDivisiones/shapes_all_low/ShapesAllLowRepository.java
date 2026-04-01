package com.idgroup.Intermediary.geoDivisiones.shapes_all_low;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ShapesAllLowRepository extends JpaRepository<ShapesAllLowEntity, Long> {
    // Puedes añadir métodos personalizados de consulta aquí si los necesitas
}