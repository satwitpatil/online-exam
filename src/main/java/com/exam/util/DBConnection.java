package com.exam.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * JDBC Connection factory reading MySQL settings from environment variables
 * (EXAM_DB_URL, EXAM_DB_USER, EXAM_DB_PASSWORD) with fallback to db.properties.
 */
public final class DBConnection {

    private static final String DEFAULT_DRIVER = "com.mysql.cj.jdbc.Driver";
    private static final String DB_URL;
    private static final String DB_USERNAME;
    private static final String DB_PASSWORD;

    static {
        Properties props = new Properties();
        try (InputStream is = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (is != null) {
                props.load(is);
            }
        } catch (IOException ex) {
            throw new ExceptionInInitializerError("Failed to load db.properties: " + ex.getMessage());
        }

        String driver = props.getProperty("db.driver", DEFAULT_DRIVER);
        DB_URL = firstNonBlank(System.getenv("EXAM_DB_URL"), props.getProperty("db.url"));
        DB_USERNAME = firstNonBlank(System.getenv("EXAM_DB_USER"), props.getProperty("db.username"));
        DB_PASSWORD = firstNonNull(System.getenv("EXAM_DB_PASSWORD"), props.getProperty("db.password", ""));

        if (DB_URL == null || DB_USERNAME == null) {
            throw new ExceptionInInitializerError("Database URL and username must be configured in db.properties or environment variables.");
        }

        try {
            Class.forName(driver);
        } catch (ClassNotFoundException ex) {
            throw new ExceptionInInitializerError("MySQL JDBC driver not found on classpath: " + driver);
        }
    }

    private DBConnection() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD);
    }

    private static String firstNonBlank(String primary, String fallback) {
        if (primary != null && !primary.isBlank()) {
            return primary.trim();
        }
        return fallback != null && !fallback.isBlank() ? fallback.trim() : null;
    }

    private static String firstNonNull(String primary, String fallback) {
        return primary != null ? primary : fallback;
    }
}
