package com.exam.util;

/**
 * Shared application constants for session keys, roles, and CSRF protection.
 */
public final class AppConstants {

    private AppConstants() {
    }

    public static final String ROLE_ADMIN = "ADMIN";
    public static final String ROLE_STUDENT = "STUDENT";

    public static final String SESSION_ROLE = "userRole";
    public static final String SESSION_ADMIN = "loggedAdmin";
    public static final String SESSION_STUDENT = "loggedStudent";
    public static final String SESSION_CSRF_TOKEN = "csrfToken";

    public static final String SESSION_ACTIVE_EXAM_ID = "activeExamId";
    public static final String SESSION_EXAM_START_MILLIS = "activeExamStartMillis";
    public static final String SESSION_EXAM_DURATION_SECONDS = "activeExamDurationSeconds";
    public static final String SESSION_EXAM_QUESTION_IDS = "activeExamQuestionIds";

    public static final String FLASH_SUCCESS = "flashSuccess";
    public static final String FLASH_ERROR = "flashError";

    public static final int MIN_PASSWORD_LENGTH = 8;
    public static final int TIMER_GRACE_SECONDS = 10;
}
