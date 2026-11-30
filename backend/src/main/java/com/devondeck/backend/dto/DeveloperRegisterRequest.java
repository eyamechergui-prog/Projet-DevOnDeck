package com.devondeck.backend.dto;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.web.multipart.MultipartFile;

public class DeveloperRegisterRequest {

    @NotBlank(message = "L'adresse email est obligatoire")
    @Email(message = "Format d'email invalide")
    private String email;

    @NotBlank(message = "Le prénom est obligatoire")
    @Size(max = 50, message = "Le prénom ne doit pas dépasser 50 caractères")
    private String firstName;

    @NotBlank(message = "Le nom est obligatoire")
    @Size(max = 50, message = "Le nom ne doit pas dépasser 50 caractères")
    private String lastName;

    @NotBlank(message = "Le mot de passe est obligatoire")
    @Size(min = 8, message = "Le mot de passe doit contenir au moins 8 caractères")
    private String password;

    @NotBlank(message = "La confirmation du mot de passe est obligatoire")
    private String confirmPassword;

    @NotBlank(message = "Le numéro de téléphone est obligatoire")
    @Size(max = 30, message = "Le numéro de téléphone ne doit pas dépasser 30 caractères")
    private String phone;

    @NotBlank(message = "Le pays est obligatoire")
    @Size(max = 80, message = "Le pays ne doit pas dépasser 80 caractères")
    private String country;

    @NotBlank(message = "La ville ou l'adresse est obligatoire")
    @Size(max = 100, message = "La localisation ne doit pas dépasser 100 caractères")
    private String location;

    private MultipartFile avatar;

    @NotBlank(message = "Le titre du profil est obligatoire")
    @Size(max = 100, message = "Le titre ne doit pas dépasser 100 caractères")
    private String headline;

    @NotBlank(message = "Le niveau d'expérience est obligatoire")
    @Size(max = 50, message = "Le niveau d'expérience ne doit pas dépasser 50 caractères")
    private String experienceLevel;

    @Min(value = 0, message = "Les années d'expérience doivent être positives")
    @Max(value = 70, message = "Les années d'expérience ne peuvent pas dépasser 70")
    private Integer yearsOfExperience;

    @NotBlank(message = "Les compétences techniques sont obligatoires")
    private String skills;

    @Size(max = 255, message = "Le lien GitHub ne doit pas dépasser 255 caractères")
    private String githubUrl;

    @Size(max = 255, message = "Le lien LinkedIn ne doit pas dépasser 255 caractères")
    private String linkedinUrl;

    @Size(max = 255, message = "Le lien Portfolio ne doit pas dépasser 255 caractères")
    private String portfolioUrl;

    private MultipartFile resumeFile;

    @Size(max = 60, message = "La disponibilité ne doit pas dépasser 60 caractères")
    private String availability;

    @Size(max = 2000, message = "La bio ne doit pas dépasser 2000 caractères")
    private String bio;

    @AssertTrue(message = "Vous devez accepter les conditions d'utilisation")
    private boolean acceptTerms;

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getConfirmPassword() {
        return confirmPassword;
    }

    public void setConfirmPassword(String confirmPassword) {
        this.confirmPassword = confirmPassword;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public MultipartFile getAvatar() {
        return avatar;
    }

    public void setAvatar(MultipartFile avatar) {
        this.avatar = avatar;
    }

    public String getHeadline() {
        return headline;
    }

    public void setHeadline(String headline) {
        this.headline = headline;
    }

    public String getExperienceLevel() {
        return experienceLevel;
    }

    public void setExperienceLevel(String experienceLevel) {
        this.experienceLevel = experienceLevel;
    }

    public Integer getYearsOfExperience() {
        return yearsOfExperience;
    }

    public void setYearsOfExperience(Integer yearsOfExperience) {
        this.yearsOfExperience = yearsOfExperience;
    }

    public String getSkills() {
        return skills;
    }

    public void setSkills(String skills) {
        this.skills = skills;
    }

    public String getGithubUrl() {
        return githubUrl;
    }

    public void setGithubUrl(String githubUrl) {
        this.githubUrl = githubUrl;
    }

    public String getLinkedinUrl() {
        return linkedinUrl;
    }

    public void setLinkedinUrl(String linkedinUrl) {
        this.linkedinUrl = linkedinUrl;
    }

    public String getPortfolioUrl() {
        return portfolioUrl;
    }

    public void setPortfolioUrl(String portfolioUrl) {
        this.portfolioUrl = portfolioUrl;
    }

    public MultipartFile getResumeFile() {
        return resumeFile;
    }

    public void setResumeFile(MultipartFile resumeFile) {
        this.resumeFile = resumeFile;
    }

    public String getAvailability() {
        return availability;
    }

    public void setAvailability(String availability) {
        this.availability = availability;
    }

    public String getBio() {
        return bio;
    }

    public void setBio(String bio) {
        this.bio = bio;
    }

    public boolean isAcceptTerms() {
        return acceptTerms;
    }

    public void setAcceptTerms(boolean acceptTerms) {
        this.acceptTerms = acceptTerms;
    }
}
