package com.campuslms.controller;

import com.campuslms.dto.admin.AdminOverviewResponse;
import com.campuslms.service.AdminStudentService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/overview")
@PreAuthorize("hasRole('ADMIN')")
public class AdminOverviewController {

    private final AdminStudentService adminStudentService;

    public AdminOverviewController(AdminStudentService adminStudentService) {
        this.adminStudentService = adminStudentService;
    }

    @GetMapping
    public ResponseEntity<AdminOverviewResponse> getOverview() {
        return ResponseEntity.ok(adminStudentService.getAdminOverview());
    }
}
