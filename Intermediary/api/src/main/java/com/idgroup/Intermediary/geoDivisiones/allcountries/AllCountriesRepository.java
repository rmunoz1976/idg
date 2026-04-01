package com.idgroup.Intermediary.geoDivisiones.allcountries;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface AllCountriesRepository extends JpaRepository<AllCountriesEntity, Long> {
}