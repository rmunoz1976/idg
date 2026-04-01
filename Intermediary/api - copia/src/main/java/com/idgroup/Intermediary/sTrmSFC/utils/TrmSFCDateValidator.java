package com.idgroup.Intermediary.sTrmSFC.utils;

import java.util.regex.Pattern;

public class TrmSFCDateValidator {

    private static final Pattern DATE_PATTERN = Pattern.compile("^\\d{4}-\\d{2}-\\d{2}$");

    public static boolean isValidDate(String dateString) {

        return dateString != null && DATE_PATTERN.matcher(dateString).matches();
    }
}