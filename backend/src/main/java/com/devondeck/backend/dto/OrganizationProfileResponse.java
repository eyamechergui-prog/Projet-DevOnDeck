package com.devondeck.backend.dto;

public class OrganizationProfileResponse {

    private final Long id;
    private final String email;
    private final String contactFullName;
    private final String contactRole;
    private final String organizationName;
    private final String website;
    private final String phone;
    private final String address;
    private final String country;
    private final String city;
    private final String logoUrl;
    private final String description;
    private final String uniqueIdentifier;
    private final String sector;
    private final String companySize;

    public OrganizationProfileResponse(
            Long id,
            String email,
            String contactFullName,
            String contactRole,
            String organizationName,
            String website,
            String phone,
            String address,
            String country,
            String city,
            String logoUrl,
            String description,
            String uniqueIdentifier,
            String sector,
            String companySize) {
        this.id = id;
        this.email = email;
        this.contactFullName = contactFullName;
        this.contactRole = contactRole;
        this.organizationName = organizationName;
        this.website = website;
        this.phone = phone;
        this.address = address;
        this.country = country;
        this.city = city;
        this.logoUrl = logoUrl;
        this.description = description;
        this.uniqueIdentifier = uniqueIdentifier;
        this.sector = sector;
        this.companySize = companySize;
    }

    public Long getId() {
        return id;
    }

    public String getEmail() {
        return email;
    }

    public String getContactFullName() {
        return contactFullName;
    }

    public String getContactRole() {
        return contactRole;
    }

    public String getOrganizationName() {
        return organizationName;
    }

    public String getWebsite() {
        return website;
    }

    public String getPhone() {
        return phone;
    }

    public String getAddress() {
        return address;
    }

    public String getCountry() {
        return country;
    }

    public String getCity() {
        return city;
    }

    public String getLogoUrl() {
        return logoUrl;
    }

    public String getDescription() {
        return description;
    }

    public String getUniqueIdentifier() {
        return uniqueIdentifier;
    }

    public String getSector() {
        return sector;
    }

    public String getCompanySize() {
        return companySize;
    }
}
