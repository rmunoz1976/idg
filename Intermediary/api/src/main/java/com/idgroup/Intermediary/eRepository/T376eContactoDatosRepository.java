package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T376eContactoDatosEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface T376eContactoDatosRepository extends JpaRepository<T376eContactoDatosEntity, Long> {

    String SQLTABLA = "t376e_contacto_datos";

    boolean existsByIdNotAndCelular(Long id, String celular);

    boolean existsByIdNotAndIdContactoAndIdCargo(Long id, Long idContacto, Long idCargo);
}
