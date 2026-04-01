package com.idgroup.Intermediary.geoDivisiones.featurecodes_en;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/geonames/divisions")
public class FeatureCodesEnController {

    private final FeatureCodesEnService featureCodesEnService;

    public FeatureCodesEnController(FeatureCodesEnService featureCodesEnService) {
        this.featureCodesEnService = featureCodesEnService;
    }

    @PostMapping("/importFeatureCodesEn")
    public ResponseEntity<String> importFeatureCodesEn() {
        try {
            featureCodesEnService.importFeatureCodesEn();
            return ResponseEntity.ok("Importación de feature codes completada con éxito");
        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                    .body("Error durante la importación: " + e.getMessage());
        }
    }
}