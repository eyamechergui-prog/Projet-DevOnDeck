package com.devondeck.backend.repository;

import com.devondeck.backend.entity.OrganizationProfile;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface OrganizationProfileRepository
        extends JpaRepository<OrganizationProfile, Long> {

    Optional<OrganizationProfile> findByUserId(Long userId);
}
