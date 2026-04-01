package com.idgroup.Intermediary.geoDivisiones.adminCode5;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface AdminCode5Repository extends JpaRepository<AdminCode5Entity, Long> {
    // Puedes añadir métodos personalizados de consulta aquí si los necesitas
}