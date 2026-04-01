package com.idgroup.Intermediary.geoDivisiones.hierarchyNew;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/geonames/divisions")
public class HierarchyNewController {

    private final HierarchyNewService hierarchyService;

    public HierarchyNewController(HierarchyNewService hierarchyService) {
        this.hierarchyService = hierarchyService;
    }

    @PostMapping("/importHierarchy")
    public ResponseEntity<String> importHierarchy() {
        try {
            hierarchyService.importHierarchy();
            return ResponseEntity.ok("Importación de jerarquías completada con éxito");
        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                    .body("Error durante la importación: " + e.getMessage());
        }
    }
}