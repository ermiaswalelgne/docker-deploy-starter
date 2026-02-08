package com.example.api.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.sql.Connection;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class HealthController {

    private final DataSource dataSource;

    public HealthController(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        String dbStatus = "up";
        try (Connection conn = dataSource.getConnection()) {
            conn.isValid(2);
        } catch (Exception e) {
            dbStatus = "down";
        }

        return ResponseEntity.ok(Map.of(
                "status", "up",
                "database", dbStatus
        ));
    }
}
