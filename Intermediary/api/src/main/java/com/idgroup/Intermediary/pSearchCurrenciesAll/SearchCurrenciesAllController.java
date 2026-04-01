package com.idgroup.Intermediary.pSearchCurrenciesAll;

import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/SearchCurrencies")
public class SearchCurrenciesAllController {

    @Autowired
    private SearchCurrenciesAllService searchCurrenciesAllService;

    @GetMapping("/All")
    public ResponseEntity<List<SearchCurrenciesAllDTO>> searchCurrenciesAll(HttpServletRequest httpRequest) {

        LogsHttp.logRequest(httpRequest, null, this, true);
        List<SearchCurrenciesAllDTO> results = searchCurrenciesAllService.searchCurrenciesAll();

        return ResponseEntity.ok(results);
    }
}
