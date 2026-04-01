package com.idgroup.Intermediary.geoDivisiones.adminCode5;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/geonames/divisions")
public class AdminCode5Controller {

    private final AdminCode5Service adminCode5Service;

    public AdminCode5Controller(AdminCode5Service adminCode5Service) {
        this.adminCode5Service = adminCode5Service;
    }

    @PostMapping("/importAdminCode5")
    public ResponseEntity<String> importAdminCode5() {
        try {
            adminCode5Service.importAdminCode5();
            return ResponseEntity.ok("Importación de códigos admin5 completada con éxito");
        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                    .body("Error durante la importación: " + e.getMessage());
        }
    }
}