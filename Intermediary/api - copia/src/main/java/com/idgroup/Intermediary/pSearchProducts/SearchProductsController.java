package com.idgroup.Intermediary.pSearchProducts;

import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/SearchProducts")
public class SearchProductsController {

    @Autowired
    private SearchProductsService searchProductsService;

    @GetMapping("/Home/{opcion}")
    public ResponseEntity<List<SearchProductsDTO>> searchProducts(
            @PathVariable("opcion") String opcion,
            @RequestParam(name = "searchTerm", required = false, defaultValue = "") String searchTerm,
            HttpServletRequest httpRequest) {

        LogsHttp.logRequest(httpRequest, null, this, true);
        List<SearchProductsDTO> results = searchProductsService.searchProductOption(opcion, searchTerm.trim());

        return ResponseEntity.ok(results);
    }
}
