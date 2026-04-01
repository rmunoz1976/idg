package com.idgroup.Intermediary.geoDivisiones.admin2Codes;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface Admin2CodesRepository extends JpaRepository<Admin2CodesEntity, Long> {
    // Puedes añadir métodos personalizados de consulta aquí si los necesitas
}
