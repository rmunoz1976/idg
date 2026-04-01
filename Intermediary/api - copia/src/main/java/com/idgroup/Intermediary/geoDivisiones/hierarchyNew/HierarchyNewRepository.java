package com.idgroup.Intermediary.geoDivisiones.hierarchyNew;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface HierarchyNewRepository extends JpaRepository<HierarchyNewEntity, Long> {
    // Puedes añadir métodos personalizados de consulta aquí si los necesitas
}