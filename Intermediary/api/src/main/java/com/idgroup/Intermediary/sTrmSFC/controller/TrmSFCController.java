package com.idgroup.Intermediary.sTrmSFC.controller;

import com.idgroup.Intermediary.sTrmSFC.dto.TrmSFCResponseDto;
import com.idgroup.Intermediary.sTrmSFC.service.TrmSFCService;
import com.idgroup.Intermediary.sTrmSFC.utils.TrmSFCDateValidator;
import com.idgroup.Intermediary.zValidation.Log;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import static com.idgroup.Intermediary.zConstants.Constants.K_4003;

@Slf4j
@RestController
@RequestMapping("/api/trmVercelConfig")
public class TrmSFCController {

    private final TrmSFCService trmService;

    public TrmSFCController(TrmSFCService trmService) {

        this.trmService = trmService;
    }

    @GetMapping("/List/{date}")
    public Object getTrm(@PathVariable("date") String date)  {

        Log.debug(K_4003, this);
        try {
            if (date == null) {
                return ResponseEntity.badRequest().body("Parameter date undefined");
            }
            if (!TrmSFCDateValidator.isValidDate(date)) {
                return ResponseEntity.badRequest().body("Date format invalid. Use YYYY-MM-DD");
            }
            TrmSFCResponseDto response = trmService.getTrmData(date);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Log.debug(K_4003, this, e);
            return ResponseEntity.internalServerError().body("Error processing request: " + e.getMessage());
        }
    }
}
