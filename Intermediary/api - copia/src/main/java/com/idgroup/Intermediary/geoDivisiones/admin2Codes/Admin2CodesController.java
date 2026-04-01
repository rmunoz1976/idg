package com.idgroup.Intermediary.geoDivisiones.admin2Codes;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/geonames/divisions")
public class Admin2CodesController {

    private final Admin2CodesService admin2CodesService;

    public Admin2CodesController(Admin2CodesService admin2CodesService) {
        this.admin2CodesService = admin2CodesService;
    }

    @PostMapping("/importAdmin2Codes")
    public ResponseEntity<String> importAdmin2Codes() {
        try {
            admin2CodesService.importAdmin2Codes();
            return ResponseEntity.ok("Importación de códigos admin2 completada con éxito");
        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                    .body("Error durante la importación: " + e.getMessage());
        }
    }
}

