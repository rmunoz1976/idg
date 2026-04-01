package com.idgroup.Intermediary.geonames;

import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/geonames")
public class ImportController {

    private final PlacesService placesService;
    private final HierarchyService hierarchyService;

    public ImportController(PlacesService geonamesImportService, HierarchyService hierarchyService) {
        this.placesService = geonamesImportService;
        this.hierarchyService = hierarchyService;
    }

    @PostMapping("/importPlaces")
    public String importPlaces() {
        placesService.importPlacesInBatches();
        return "Importación iniciada. Verifique los logs para el progreso.";
    }

    @PostMapping("/importHierarchy")
    public String importHierarchies() {
        hierarchyService.importHierarchies();
        return "Importación iniciada. Verifique los logs para el progreso.";
    }
}