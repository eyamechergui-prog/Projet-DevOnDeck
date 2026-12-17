package com.devondeck.backend.dto;

import java.util.List;

public class AvailableDeveloperResponse {

    private final Long developerId;
    private final String firstName;
    private final String lastName;
    private final String email;
    private final String title;
    private final String location;
    private final String country;
    private final String experienceLevel;
    private final Integer yearsOfExperience;
    private final String availability;
    private final String bio;
    private final String githubUrl;
    private final String linkedinUrl;
    private final String portfolioUrl;
    private final List<String> languages;
    private final List<String> skills;
    private final List<String> allCompetences;

    public AvailableDeveloperResponse(
            Long developerId,
            String firstName,
            String lastName,
            String email,
            String title,
            String location,
            String country,
            String experienceLevel,
            Integer yearsOfExperience,
            String availability,
            String bio,
            String githubUrl,
            String linkedinUrl,
            String portfolioUrl,
            List<String> languages,
            List<String> skills,
            List<String> allCompetences) {
        this.developerId = developerId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.title = title;
        this.location = location;
        this.country = country;
        this.experienceLevel = experienceLevel;
        this.yearsOfExperience = yearsOfExperience;
        this.availability = availability;
        this.bio = bio;
        this.githubUrl = githubUrl;
        this.linkedinUrl = linkedinUrl;
        this.portfolioUrl = portfolioUrl;
        this.languages = languages;
        this.skills = skills;
        this.allCompetences = allCompetences;
    }

    public Long getDeveloperId() {
        return developerId;
    }

    public String getFirstName() {
        return firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public String getEmail() {
        return email;
    }

    public String getTitle() {
        return title;
    }

    public String getLocation() {
        return location;
    }

    public String getCountry() {
        return country;
    }

    public String getExperienceLevel() {
        return experienceLevel;
    }

    public Integer getYearsOfExperience() {
        return yearsOfExperience;
    }

    public String getAvailability() {
        return availability;
    }

    public String getBio() {
        return bio;
    }

    public String getGithubUrl() {
        return githubUrl;
    }

    public String getLinkedinUrl() {
        return linkedinUrl;
    }

    public String getPortfolioUrl() {
        return portfolioUrl;
    }

    public List<String> getLanguages() {
        return languages;
    }

    public List<String> getSkills() {
        return skills;
    }

    public List<String> getAllCompetences() {
        return allCompetences;
    }
}
