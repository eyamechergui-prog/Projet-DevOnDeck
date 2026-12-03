package com.devondeck.backend.dto;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.web.multipart.MultipartFile;

public class OrganizationRegisterRequest {

    @NotBlank(message = "L'email professionnel est obligatoire")
    @Email(message = "Format d'email invalide")
    private String email;

    @NotBlank(message = "Le nom et prénom du responsable sont obligatoires")
    @Size(max = 120, message = "Le nom du responsable ne doit pas dépasser 120 caractères")
    private String contactFullName;

    @Size(max = 100, message = "La fonction du contact ne doit pas dépasser 100 caractères")
    private String contactRole;

    @NotBlank(message = "Le mot de passe est obligatoire")
    @Size(min = 8, message = "Le mot de passe doit contenir au moins 8 caractères")
    private String password;

    @NotBlank(message = "La confirmation du mot de passe est obligatoire")
    private String confirmPassword;

    @NotBlank(message = "Le nom de l'organisation est obligatoire")
    @Size(max = 150, message = "Le nom de l'organisation ne doit pas dépasser 150 caractères")
    private String organizationName;

    @Size(max = 255, message = "Le site web ne doit pas dépasser 255 caractères")
    private String website;

    @NotBlank(message = "Le numéro de téléphone est obligatoire")
    @Size(max = 30, message = "Le téléphone ne doit pas dépasser 30 caractères")
    private String phone;

    @NotBlank(message = "L'adresse est obligatoire")
    @Size(max = 255, message = "L'adresse ne doit pas dépasser 255 caractères")
    private String address;

    @NotBlank(message = "Le pays est obligatoire")
    @Size(max = 80, message = "Le pays ne doit pas dépasser 80 caractères")
    private String country;

    @NotBlank(message = "La ville ou le gouvernorat est obligatoire")
    @Size(max = 100, message = "La ville ne doit pas dépasser 100 caractères")
    private String city;

    private MultipartFile logo;

    @NotBlank(message = "La description de l'organisation est obligatoire")
    @Size(max = 3000, message = "La description ne doit pas dépasser 3000 caractères")
    private String description;

    @NotBlank(message = "L'identifiant unique (RC / RNE / MF) est obligatoire")
    @Size(max = 80, message = "L'identifiant unique ne doit pas dépasser 80 caractères")
    private String uniqueIdentifier;

    @NotBlank(message = "Le secteur d'activité est obligatoire")
    @Size(max = 100, message = "Le secteur d'activité ne doit pas dépasser 100 caractères")
    private String sector;

    @Size(max = 60, message = "La taille de l'organisation ne doit pas dépasser 60 caractères")
    private String companySize;

    @AssertTrue(message = "Vous devez accepter les conditions d'utilisation")
    private boolean acceptTerms;

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getContactFullName() {
        return contactFullName;
    }

    public void setContactFullName(String contactFullName) {
        this.contactFullName = contactFullName;
    }

    public String getContactRole() {
        return contactRole;
    }

    public void setContactRole(String contactRole) {
        this.contactRole = contactRole;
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

    public String getOrganizationName() {
        return organizationName;
    }

    public void setOrganizationName(String organizationName) {
        this.organizationName = organizationName;
    }

    public String getWebsite() {
        return website;
    }

    public void setWebsite(String website) {
        this.website = website;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public MultipartFile getLogo() {
        return logo;
    }

    public void setLogo(MultipartFile logo) {
        this.logo = logo;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getUniqueIdentifier() {
        return uniqueIdentifier;
    }

    public void setUniqueIdentifier(String uniqueIdentifier) {
        this.uniqueIdentifier = uniqueIdentifier;
    }

    public String getSector() {
        return sector;
    }

    public void setSector(String sector) {
        this.sector = sector;
    }

    public String getCompanySize() {
        return companySize;
    }

    public void setCompanySize(String companySize) {
        this.companySize = companySize;
    }

    public boolean isAcceptTerms() {
        return acceptTerms;
    }

    public void setAcceptTerms(boolean acceptTerms) {
        this.acceptTerms = acceptTerms;
    }
}
