package com.idgroup.Intermediary.geoDivisiones.allcountries;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/geonames/divisions")
public class AllCountriesController {

    private final AllCountriesService allCountriesService;

    public AllCountriesController(AllCountriesService allCountriesService) {
        this.allCountriesService = allCountriesService;
    }

    @PostMapping("/importAllCountries")
    public ResponseEntity<String> importAllCountries() {
        try {
            allCountriesService.importAllCountriesInBatches();
            return ResponseEntity.ok("Importación de allCountries completada con éxito");
        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                    .body("Error durante la importación: " + e.getMessage());
        }
    }
}