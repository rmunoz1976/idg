package com.idgroup.Intermediary.pUserProfile;

import com.idgroup.Intermediary.zValidation.LogsHttp;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/UserProfile")
public class UserProfileController {

    @Autowired
    private UserProfileService userProfileService;

    @GetMapping("/getUserProfile/Param")
    public ResponseEntity<List<UserProfileDTO>> getUserProfile(
            @RequestParam(name = "id", defaultValue = "0") Long userId,
            HttpServletRequest httpRequest) {

        LogsHttp.logRequest(httpRequest, null, this, true);
        List<UserProfileDTO> profiles = userProfileService.findUserProfileById(userId);

        return ResponseEntity.ok(profiles);
    }
}
