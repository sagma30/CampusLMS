package com.campuslms.service;

import com.campuslms.dto.admin.*;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class AdminTeacherService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final LoginIdentifierRepository loginIdentifierRepository;
    private final TeacherProfileRepository teacherProfileRepository;
    private final DepartmentRepository departmentRepository;
    private final PasswordEncoder passwordEncoder;

    public AdminTeacherService(
            UserRepository userRepository,
            RoleRepository roleRepository,
            LoginIdentifierRepository loginIdentifierRepository,
            TeacherProfileRepository teacherProfileRepository,
            DepartmentRepository departmentRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.loginIdentifierRepository = loginIdentifierRepository;
        this.teacherProfileRepository = teacherProfileRepository;
        this.departmentRepository = departmentRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional(readOnly = true)
    public List<TeacherResponse> getAllTeachers() {
        return teacherProfileRepository.findAllWithDetails().stream()
                .map(this::mapToTeacherResponse)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public TeacherResponse getTeacherById(Long id) {
        return teacherProfileRepository.findByIdWithDetails(id)
                .map(this::mapToTeacherResponse)
                .orElseThrow(() -> new IllegalArgumentException("Teacher not found with ID: " + id));
    }

    @Transactional
    public TeacherResponse createTeacher(CreateTeacherRequest request) {
        String employeeId = request.getEmployeeId().trim();
        String email = request.getEmail().trim().toLowerCase();

        // 1. Uniqueness check for email
        if (userRepository.existsByEmailIgnoreCase(email)) {
            throw new IllegalArgumentException("Email is already registered: " + email);
        }

        // 2. Uniqueness check for employee ID
        if (teacherProfileRepository.existsByEmployeeIdIgnoreCase(employeeId)
                || loginIdentifierRepository.existsByIdentifierValueIgnoreCase(employeeId)) {
            throw new IllegalArgumentException("Employee ID is already registered: " + employeeId);
        }

        // 3. Resolve TEACHER role
        Role teacherRole = roleRepository.findByCode("TEACHER")
                .orElseThrow(() -> new IllegalStateException("Core role 'TEACHER' is not defined in system"));

        // 4. Resolve Department
        Department department = departmentRepository.findByCodeIgnoreCase(request.getDepartmentCode().trim())
                .orElseThrow(() -> new IllegalArgumentException("Department not found with code: " + request.getDepartmentCode()));

        // 5. Create and persist User with BCrypt password hash
        User user = new User();
        user.setEmail(email);
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setRole(teacherRole);
        user.setIsActive(true);
        User savedUser = userRepository.save(user);

        // 6. Create LoginIdentifier for EMPLOYEE_ID
        LoginIdentifier employeeIdIdentifier = new LoginIdentifier();
        employeeIdIdentifier.setUser(savedUser);
        employeeIdIdentifier.setIdentifierValue(employeeId);
        employeeIdIdentifier.setIdentifierType("EMPLOYEE_ID");
        loginIdentifierRepository.save(employeeIdIdentifier);

        // Ensure COLLEGE_EMAIL identifier exists
        if (!loginIdentifierRepository.existsByIdentifierValueIgnoreCase(email)) {
            LoginIdentifier emailIdentifier = new LoginIdentifier();
            emailIdentifier.setUser(savedUser);
            emailIdentifier.setIdentifierValue(email);
            emailIdentifier.setIdentifierType("COLLEGE_EMAIL");
            loginIdentifierRepository.save(emailIdentifier);
        }

        // 7. Create and persist TeacherProfile
        TeacherProfile profile = new TeacherProfile();
        profile.setUser(savedUser);
        profile.setEmployeeId(employeeId);
        profile.setFirstName(request.getFirstName().trim());
        profile.setLastName(request.getLastName().trim());
        profile.setDepartment(department);
        profile.setQualification(request.getQualification() != null && !request.getQualification().trim().isEmpty()
                ? request.getQualification().trim()
                : null);
        profile.setCreatedAt(Instant.now());
        profile.setUpdatedAt(Instant.now());
        TeacherProfile savedProfile = teacherProfileRepository.save(profile);

        // 8. Return safe response DTO
        return mapToTeacherResponse(savedProfile);
    }

    @Transactional
    public TeacherResponse updateTeacher(Long id, UpdateTeacherRequest request) {
        TeacherProfile profile = teacherProfileRepository.findByIdWithDetails(id)
                .orElseThrow(() -> new IllegalArgumentException("Teacher not found with ID: " + id));

        Department department = departmentRepository.findByCodeIgnoreCase(request.getDepartmentCode().trim())
                .orElseThrow(() -> new IllegalArgumentException("Department not found with code: " + request.getDepartmentCode()));

        profile.setFirstName(request.getFirstName().trim());
        profile.setLastName(request.getLastName().trim());
        profile.setDepartment(department);
        profile.setQualification(request.getQualification() != null && !request.getQualification().trim().isEmpty()
                ? request.getQualification().trim()
                : null);
        profile.setUpdatedAt(Instant.now());

        TeacherProfile savedProfile = teacherProfileRepository.save(profile);
        return mapToTeacherResponse(savedProfile);
    }

    @Transactional
    public TeacherResponse updateTeacherStatus(Long id, UpdateStudentStatusRequest request) {
        if (request == null || request.getIsActive() == null) {
            throw new IllegalArgumentException("Account status must be specified");
        }

        TeacherProfile profile = teacherProfileRepository.findByIdWithDetails(id)
                .orElseThrow(() -> new IllegalArgumentException("Teacher not found with ID: " + id));

        User user = profile.getUser();
        if (user == null) {
            throw new IllegalStateException("Teacher profile is not linked to a user account");
        }

        user.setIsActive(request.getIsActive());
        User savedUser = userRepository.save(user);
        profile.setUser(savedUser);

        return mapToTeacherResponse(profile);
    }

    @Transactional(readOnly = true)
    public List<DepartmentResponse> getDepartments() {
        return departmentRepository.findAll().stream()
                .map(d -> new DepartmentResponse(d.getId(), d.getCode(), d.getName()))
                .sorted(Comparator.comparing(DepartmentResponse::getCode))
                .collect(Collectors.toList());
    }

    private TeacherResponse mapToTeacherResponse(TeacherProfile profile) {
        User user = profile.getUser();
        Department department = profile.getDepartment();

        return new TeacherResponse(
                profile.getId(),
                user != null ? user.getId() : null,
                profile.getEmployeeId(),
                profile.getFirstName(),
                profile.getLastName(),
                user != null ? user.getEmail() : null,
                department != null ? department.getCode() : null,
                department != null ? department.getName() : null,
                profile.getQualification(),
                user != null ? user.getIsActive() : null,
                profile.getCreatedAt()
        );
    }
}
