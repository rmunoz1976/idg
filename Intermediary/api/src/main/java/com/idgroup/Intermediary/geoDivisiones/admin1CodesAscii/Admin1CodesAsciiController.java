package com.idgroup.Intermediary.geoDivisiones.admin1CodesAscii;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/geonames/divisions")
public class Admin1CodesAsciiController {

    private final Admin1CodesAsciiService admin1CodesAsciiService;

    public Admin1CodesAsciiController(Admin1CodesAsciiService admin1CodesAsciiService) {
        this.admin1CodesAsciiService = admin1CodesAsciiService;
    }

    @PostMapping("/importAdmin1Codes")
    public ResponseEntity<String> importAdmin1Codes() {
        try {
            admin1CodesAsciiService.importAdmin1CodesAscii();
            return ResponseEntity.ok("Importación de códigos admin1 completada con éxito");
        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                    .body("Error durante la importación: " + e.getMessage());
        }
    }
}