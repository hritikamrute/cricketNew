package com.cricket.app.controller;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class JavaVersion {

    private static final Logger logger = LoggerFactory.getLogger(JavaVersion.class);

    public static void main(String[] args) {
        // Prints the Java version
        logger.info("Java Version: {}", System.getProperty("java.version"));

        // You can also print more details if needed
        logger.info("Java Runtime Version: {}", System.getProperty("java.runtime.version"));
        logger.info("Java Vendor: {}", System.getProperty("java.vendor"));
        logger.info("Java Vendor URL: {}", System.getProperty("java.vendor.url"));
        logger.info("Java Home: {}", System.getProperty("java.home"));
    }

}
