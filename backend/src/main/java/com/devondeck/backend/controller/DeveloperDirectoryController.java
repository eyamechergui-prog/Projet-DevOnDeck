package com.devondeck.backend.controller;

import com.devondeck.backend.dto.AvailableDeveloperResponse;
import com.devondeck.backend.service.DeveloperDirectoryService;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/organisation/developpeurs")
public class DeveloperDirectoryController {

    private final DeveloperDirectoryService developerDirectoryService;

    public DeveloperDirectoryController(DeveloperDirectoryService developerDirectoryService) {
        this.developerDirectoryService = developerDirectoryService;
    }

    @GetMapping
    public List<AvailableDeveloperResponse> getAvailableDevelopers(Authentication authentication) {
        return developerDirectoryService.getAvailableDevelopers(authentication.getName());
    }
}
