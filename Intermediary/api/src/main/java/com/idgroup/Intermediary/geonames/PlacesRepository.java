package com.idgroup.Intermediary.geonames;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PlacesRepository extends JpaRepository<PlacesEntity, Long> {
}