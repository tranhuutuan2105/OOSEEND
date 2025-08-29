package com.example.qrcode.listener;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@WebListener
public class ApplicationContextListener implements ServletContextListener {

    private static final Logger logger = LoggerFactory.getLogger(ApplicationContextListener.class);

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        logger.info("QR Attendance Application started");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        logger.info("QR Attendance Application shutting down...");

        // Cleanup MySQL connections
        cleanupMySQLConnections();

        logger.info("QR Attendance Application shutdown completed");
    }

        private void cleanupMySQLConnections() {
        try {
            // Shutdown MySQL AbandonedConnectionCleanupThread
            try {
                Class.forName("com.mysql.cj.jdbc.AbandonedConnectionCleanupThread");
                com.mysql.cj.jdbc.AbandonedConnectionCleanupThread.checkedShutdown();
                logger.info("MySQL AbandonedConnectionCleanupThread shutdown completed");
            } catch (ClassNotFoundException e) {
                logger.debug("MySQL AbandonedConnectionCleanupThread not found");
            }

            // Cleanup any remaining connections
            try {
                // Force garbage collection to cleanup any remaining connections
                System.gc();
                logger.info("Garbage collection completed for connection cleanup");
            } catch (Exception e) {
                logger.debug("Error during garbage collection: {}", e.getMessage());
            }

        } catch (Exception e) {
            logger.error("Error during MySQL connection cleanup: {}", e.getMessage(), e);
        }
    }
}