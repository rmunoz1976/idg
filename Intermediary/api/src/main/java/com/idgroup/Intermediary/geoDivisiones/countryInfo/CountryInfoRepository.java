package com.idgroup.Intermediary.geoDivisiones.countryInfo;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface CountryInfoRepository extends JpaRepository<CountryInfoEntity, Long> {
    // Puedes añadir métodos personalizados de consulta aquí si los necesitas
    CountryInfoEntity findByIso(String iso);

    CountryInfoEntity findByIso3(String iso3);

    CountryInfoEntity findByCountry(String country);
}