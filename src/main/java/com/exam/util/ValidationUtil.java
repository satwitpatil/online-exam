package com.exam.util;

import java.security.SecureRandom;
import java.util.Base64;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * Input validation and token helpers shared across servlets.
 */
public final class ValidationUtil {

    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE_PATTERN =
            Pattern.compile("^[0-9+\\-\\s]{7,20}$");
    private static final Pattern ROLL_PATTERN =
            Pattern.compile("^[A-Za-z0-9\\-_/]{2,30}$");
    private static final Set<String> VALID_OPTIONS = Set.of("A", "B", "C", "D");
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private ValidationUtil() {
    }

    public static String trimOrEmpty(String value) {
        return value == null ? "" : value.trim();
    }

    public static boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    public static boolean isValidEmail(String email) {
        return email != null && email.length() <= 120 && EMAIL_PATTERN.matcher(email.trim()).matches();
    }

    public static boolean isValidPassword(String password) {
        return password != null && password.length() >= AppConstants.MIN_PASSWORD_LENGTH && password.length() <= 100;
    }

    public static boolean isValidPhone(String phone) {
        if (isBlank(phone)) {
            return true; // optional field
        }
        return PHONE_PATTERN.matcher(phone.trim()).matches();
    }

    public static boolean isValidRollNumber(String rollNumber) {
        return rollNumber != null && ROLL_PATTERN.matcher(rollNumber.trim()).matches();
    }

    public static boolean isValidOption(String option) {
        return option != null && VALID_OPTIONS.contains(option.trim().toUpperCase());
    }

    public static String normalizeOption(String option) {
        if (option == null) {
            return null;
        }
        String normalized = option.trim().toUpperCase();
        return VALID_OPTIONS.contains(normalized) ? normalized : null;
    }

    public static Integer parsePositiveInt(String raw) {
        if (isBlank(raw)) {
            return null;
        }
        try {
            int val = Integer.parseInt(raw.trim());
            return val > 0 ? val : null;
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    public static Double parsePercentage(String raw) {
        if (isBlank(raw)) {
            return null;
        }
        try {
            double val = Double.parseDouble(raw.trim());
            return (val >= 0.0 && val <= 100.0) ? val : null;
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    public static String generateCsrfToken() {
        byte[] bytes = new byte[32];
        SECURE_RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    public static boolean exceedsLength(String value, int maxLen) {
        return value != null && value.length() > maxLen;
    }
}
