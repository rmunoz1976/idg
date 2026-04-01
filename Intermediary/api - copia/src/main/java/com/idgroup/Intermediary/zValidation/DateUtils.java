package com.idgroup.Intermediary.zValidation;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

public class DateUtils {

    public static String getCurrentDateTimeByType(Integer dateTimeType)  {

        return switch (dateTimeType) {
            case 1 -> LocalDate.now().toString();       // ej: "2023-07-13"
            case 2 -> LocalDateTime.now().toString();   // ej: "2023-07-13T15:58:42.896530400"
            case 3 -> LocalTime.now().toString();       // ej: "15:58:43.751878900"
            default -> null;
        };
    }
}
