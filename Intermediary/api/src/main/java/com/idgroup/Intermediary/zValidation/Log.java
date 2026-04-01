package com.idgroup.Intermediary.zValidation;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;

public final class Log {
    private static final String CODE_KEY = "logCode";
    private static final Logger LOG = LoggerFactory.getLogger("APPLOG");

    public static void show(String code, String message) {
        String cleanMessage = cleanMessage(message);
        logToFile(code, cleanMessage);
    }

    public static void debug(String code, String message) {
        show(code, message);
    }

    public static void debug(String code, Object caller) {
        String className = getCleanClassName(caller);
        String methodName = getCallerMethodName();
        show(code, className + " - " + methodName);
    }

    public static void debug(String code, Object caller, Exception e) {
        String className = getCleanClassName(caller);
        String methodName = getCallerMethodName();
        show(code, className + " - " + methodName + " - " + e);
    }

    public static void debug(String code, Object caller, String message) {
        String className = getCleanClassName(caller);
        String methodName = getCallerMethodName();
        show(code, className + " - " + methodName + " - " + message);
    }

    private static void logToConsole(String code, String message) {

            MDC.put(CODE_KEY, code != null ? code : "");
            try {
                LOG.debug(message);
            } finally {
                MDC.remove(CODE_KEY);
            }

    }

    private static void logToFile(String code, String message) {
        try {
            MDC.put(CODE_KEY, code != null ? code : "");
            LOG.debug(message);
        } finally {
            MDC.remove(CODE_KEY);
        }
    }

    private static String cleanMessage(String message) {
        return message.replaceAll("\\$\\$SpringCGLIB\\$\\$\\d+", "");
    }

    private static String getCallerMethodName() {
        return Thread.currentThread().getStackTrace()[3].getMethodName();
    }

    private static String getCleanClassName(Object caller) {
        Class<?> clazz = caller.getClass();
        if (clazz.getName().contains("$$")) {
            return clazz.getSuperclass().getSimpleName();
        }
        return clazz.getSimpleName();
    }
}
