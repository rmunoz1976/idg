package com.idgroup.Intermediary.geoDivisiones.shapes_all_low;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/geonames/divisions")
public class ShapesAllLowController {

    private final ShapesAllLowService shapesAllLowService;

    public ShapesAllLowController(ShapesAllLowService shapesAllLowService) {
        this.shapesAllLowService = shapesAllLowService;
    }

    @PostMapping("/importShapesAllLow")
    public ResponseEntity<String> importShapesAllLow() {
        try {
            shapesAllLowService.importShapesAllLow();
            return ResponseEntity.ok("Importación de shapes completada con éxito");
        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                    .body("Error durante la importación: " + e.getMessage());
        }
    }
}