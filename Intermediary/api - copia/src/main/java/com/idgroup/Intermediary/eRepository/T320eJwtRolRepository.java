package com.idgroup.Intermediary.eRepository;

import com.idgroup.Intermediary.aEntity.T320eJwtRolEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface T320eJwtRolRepository extends JpaRepository<T320eJwtRolEntity, Long> {

    String SQLTABLA = "t320e_jwt_rol";

    List<T320eJwtRolEntity> findByCodigoIn(List<String> codigos);
}