package com.campuslms.dto.auth;

public class CurrentUserResponse {

    private Long userId;
    private String email;
    private String role;
    private Boolean isActive;

    public CurrentUserResponse() {}

    public CurrentUserResponse(Long userId, String email, String role, Boolean isActive) {
        this.userId = userId;
        this.email = email;
        this.role = role;
        this.isActive = isActive;
    }

    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
}
