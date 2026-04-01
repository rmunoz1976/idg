package com.idgroup.Intermediary.geoDivisiones.admin1CodesAscii;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface Admin1CodesAsciiRepository extends JpaRepository<Admin1CodesAsciiEntity, Long> {
    // Puedes añadir métodos personalizados de consulta aquí si los necesitas
}