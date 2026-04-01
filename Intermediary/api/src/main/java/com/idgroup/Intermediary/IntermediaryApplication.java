package com.idgroup.Intermediary;

import com.idgroup.Intermediary.zValidation.Log;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

import static com.idgroup.Intermediary.zConstants.Constants.*;

@SpringBootApplication
public class IntermediaryApplication {

    public static void main(String[] args) {
        SpringApplication.run(IntermediaryApplication.class, args);
        Log.debug(K_0000,"==================================================");
        Log.debug(K_0000,"=========               RUN              =========");
        Log.debug(K_0000,"==================================================");
    }
}