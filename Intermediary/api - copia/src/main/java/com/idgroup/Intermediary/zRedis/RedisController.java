package com.idgroup.Intermediary.zRedis;

import com.idgroup.Intermediary.zValidation.GeneralValidation;
import com.idgroup.Intermediary.zValidation.LogUtils;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@CrossOrigin(origins = "*", maxAge = 3600)
@RestController
@RequestMapping("/api/redis")
public class RedisController {

    //private static final Logger logger = LoggerFactory.getLogger(AuthEntryPointJwt.class);

    @GetMapping("/buscarRedis")
    public String buscarRedis() {
        LogUtils.logDebug("3305A", LogUtils.logTag(getClass().getName()) + Thread.currentThread().getStackTrace()[1].getMethodName());
        return "Implementar REDIS.";
    }

}

