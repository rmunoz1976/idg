package com.idgroup.Intermediary.zValidation;

import lombok.Getter;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
public class LanguageConfig {

    @Getter
    private static String language;

    public LanguageConfig(@Value("${type.language:EN}") String lang) {

        LanguageConfig.language = lang;
    }
}