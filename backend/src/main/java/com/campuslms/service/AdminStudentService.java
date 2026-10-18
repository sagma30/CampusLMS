package com.campuslms.service;

import com.campuslms.dto.admin.AdminOverviewResponse;
import com.campuslms.dto.admin.CreateStudentRequest;
import com.campuslms.dto.admin.StudentResponse;
import com.campuslms.dto.admin.UpdateStudentStatusRequest;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class AdminStudentService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final LoginIdentifierRepository loginIdentifierRepository;
    private final StudentProfileRepository studentProfileRepository;
    private final TeacherProfileRepository teacherProfileRepository;
    private final ProgramRepository programRepository;
    private final AcademicYearRepository academicYearRepository;
    private final SemesterRepository semesterRepository;
    private final AcademicTermRepository academicTermRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final AttendanceRecordRepository attendanceRecordRepository;
    private final AssignmentSubmissionRepository assignmentSubmissionRepository;
    private final AssignmentSubmissionHistoryRepository assignmentSubmissionHistoryRepository;
    private final PasswordEncoder passwordEncoder;

    public AdminStudentService(
            UserRepository userRepository,
            RoleRepository roleRepository,
            LoginIdentifierRepository loginIdentifierRepository,
            StudentProfileRepository studentProfileRepository,
            TeacherProfileRepository teacherProfileRepository,
            ProgramRepository programRepository,
            AcademicYearRepository academicYearRepository,
            SemesterRepository semesterRepository,
            AcademicTermRepository academicTermRepository,
            EnrollmentRepository enrollmentRepository,
            AttendanceRecordRepository attendanceRecordRepository,
            AssignmentSubmissionRepository assignmentSubmissionRepository,
            AssignmentSubmissionHistoryRepository assignmentSubmissionHistoryRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.loginIdentifierRepository = loginIdentifierRepository;
        this.studentProfileRepository = studentProfileRepository;
        this.teacherProfileRepository = teacherProfileRepository;
        this.programRepository = programRepository;
        this.academicYearRepository = academicYearRepository;
        this.semesterRepository = semesterRepository;
        this.academicTermRepository = academicTermRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.attendanceRecordRepository = attendanceRecordRepository;
        this.assignmentSubmissionRepository = assignmentSubmissionRepository;
        this.assignmentSubmissionHistoryRepository = assignmentSubmissionHistoryRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public StudentResponse createStudent(CreateStudentRequest request) {
        String studentId = request.getStudentId().trim();
        String email = request.getEmail().trim().toLowerCase();

        // 1. Uniqueness check for email
        if (userRepository.existsByEmailIgnoreCase(email)) {
            throw new IllegalArgumentException("Email is already registered: " + email);
        }

        // 2. Uniqueness check for student ID
        if (studentProfileRepository.existsByStudentIdIgnoreCase(studentId)
                || loginIdentifierRepository.existsByIdentifierValueIgnoreCase(studentId)) {
            throw new IllegalArgumentException("Student ID is already registered: " + studentId);
        }

        // 3. Resolve STUDENT role
        Role studentRole = roleRepository.findByCode("STUDENT")
                .orElseThrow(() -> new IllegalStateException("Core role 'STUDENT' is not defined in system"));

        // 4. Resolve Program authoritatively
        Program program = programRepository.findByCodeIgnoreCase(request.getProgramCode().trim())
                .orElseThrow(() -> new IllegalArgumentException("Program not found with code: " + request.getProgramCode()));

        // Validate semester count does not exceed program limit
        if (program.getTotalSemesters() != null && request.getSemesterNumber() > program.getTotalSemesters()) {
            throw new IllegalArgumentException(String.format("Semester number %d exceeds total semesters (%d) for program '%s'",
                    request.getSemesterNumber(), program.getTotalSemesters(), program.getCode()));
        }

        // 5. Resolve Academic Year authoritatively
        String yearName = request.getAcademicYear().trim();
        AcademicYear academicYear = academicYearRepository.findByNameIgnoreCase(yearName)
                .orElseThrow(() -> new IllegalArgumentException("Academic year not found: " + yearName));

        // 6. Resolve Semester authoritatively
        Integer semNum = request.getSemesterNumber();
        Semester semester = semesterRepository.findBySemesterNumber(semNum)
                .orElseThrow(() -> new IllegalArgumentException("Semester number not found: " + semNum));

        // 7. Resolve Academic Term authoritatively
        AcademicTerm term;
        if (request.getAcademicTermId() != null) {
            term = academicTermRepository.findById(request.getAcademicTermId())
                    .orElseThrow(() -> new IllegalArgumentException("Academic term not found with ID: " + request.getAcademicTermId()));
            if (!term.getProgram().getId().equals(program.getId())) {
                throw new IllegalArgumentException(String.format("Academic term does not belong to program '%s'", program.getCode()));
            }
            if (!term.getAcademicYear().getId().equals(academicYear.getId())) {
                throw new IllegalArgumentException(String.format("Academic term does not belong to academic year '%s'", academicYear.getName()));
            }
            if (!term.getSemester().getId().equals(semester.getId())) {
                throw new IllegalArgumentException(String.format("Academic term does not match semester %d", semester.getSemesterNumber()));
            }
        } else {
            term = academicTermRepository.findByProgramAndAcademicYearAndSemester(program, academicYear, semester)
                    .orElseThrow(() -> new IllegalArgumentException(
                            String.format("Academic term not found for program '%s', academic year '%s', and semester %d",
                                    program.getCode(), academicYear.getName(), semester.getSemesterNumber())));
        }

        if (Boolean.FALSE.equals(term.getIsActive())) {
            throw new IllegalArgumentException(
                    String.format("Cannot enroll student in inactive academic term for program '%s', academic year '%s', semester %d",
                            program.getCode(), academicYear.getName(), semester.getSemesterNumber()));
        }

        // 8. Create and persist User with BCrypt password hash
        User user = new User();
        user.setEmail(email);
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setRole(studentRole);
        user.setIsActive(true);
        User savedUser = userRepository.save(user);

        // 9. Create LoginIdentifier for STUDENT_ID
        LoginIdentifier studentIdIdentifier = new LoginIdentifier();
        studentIdIdentifier.setUser(savedUser);
        studentIdIdentifier.setIdentifierValue(studentId);
        studentIdIdentifier.setIdentifierType("STUDENT_ID");
        loginIdentifierRepository.save(studentIdIdentifier);

        // Ensure COLLEGE_EMAIL identifier exists (for environments without active DB triggers)
        if (!loginIdentifierRepository.existsByIdentifierValueIgnoreCase(email)) {
            LoginIdentifier emailIdentifier = new LoginIdentifier();
            emailIdentifier.setUser(savedUser);
            emailIdentifier.setIdentifierValue(email);
            emailIdentifier.setIdentifierType("COLLEGE_EMAIL");
            loginIdentifierRepository.save(emailIdentifier);
        }

        // 10. Create and persist StudentProfile
        StudentProfile profile = new StudentProfile();
        profile.setUser(savedUser);
        profile.setStudentId(studentId);
        profile.setFirstName(request.getFirstName().trim());
        profile.setLastName(request.getLastName().trim());
        profile.setProgram(program);
        profile.setCurrentTerm(term);
        profile.setDivision(request.getDivision() != null ? request.getDivision().trim() : null);
        StudentProfile savedProfile = studentProfileRepository.save(profile);

        // 11. Return safe non-sensitive response DTO
        return new StudentResponse(
                savedProfile.getId(),
                savedUser.getId(),
                savedProfile.getStudentId(),
                savedProfile.getFirstName(),
                savedProfile.getLastName(),
                savedUser.getEmail(),
                program.getCode(),
                program.getName(),
                academicYear.getName(),
                semester.getSemesterNumber(),
                savedProfile.getDivision(),
                savedUser.getIsActive(),
                savedProfile.getCreatedAt()
        );
    }

    @Transactional(readOnly = true)
    public AdminOverviewResponse getAdminOverview() {
        long totalStudents = studentProfileRepository.count();
        long totalTeachers = teacherProfileRepository.count();
        long activeStudents = studentProfileRepository.countActiveStudents();
        return new AdminOverviewResponse(totalStudents, totalTeachers, activeStudents);
    }

    @Transactional(readOnly = true)
    public List<StudentResponse> getAllStudents() {
        return studentProfileRepository.findAllWithDetails().stream()
                .map(this::mapToStudentResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public StudentResponse updateStudentStatus(Long studentProfileId, UpdateStudentStatusRequest request) {
        if (request == null || request.getIsActive() == null) {
            throw new IllegalArgumentException("Account status must be specified");
        }

        StudentProfile profile = studentProfileRepository.findById(studentProfileId)
                .orElseThrow(() -> new IllegalArgumentException("Student not found with ID: " + studentProfileId));

        User user = profile.getUser();
        if (user == null) {
            throw new IllegalStateException("Student profile is not linked to a user account");
        }

        user.setIsActive(request.getIsActive());
        User savedUser = userRepository.save(user);
        profile.setUser(savedUser);

        return mapToStudentResponse(profile);
    }

    private StudentResponse mapToStudentResponse(StudentProfile profile) {
        User user = profile.getUser();
        Program program = profile.getProgram();
        AcademicTerm term = profile.getCurrentTerm();
        AcademicYear academicYear = term != null ? term.getAcademicYear() : null;
        Semester semester = term != null ? term.getSemester() : null;

        return new StudentResponse(
                profile.getId(),
                user != null ? user.getId() : null,
                profile.getStudentId(),
                profile.getFirstName(),
                profile.getLastName(),
                user != null ? user.getEmail() : null,
                program != null ? program.getCode() : null,
                program != null ? program.getName() : null,
                academicYear != null ? academicYear.getName() : null,
                semester != null ? semester.getSemesterNumber() : null,
                profile.getDivision(),
                user != null ? user.getIsActive() : null,
                profile.getCreatedAt()
        );
    }

    @Transactional
    public void deleteStudent(Long studentProfileId) {
        StudentProfile profile = studentProfileRepository.findById(studentProfileId)
                .orElseThrow(() -> new IllegalArgumentException("Student not found with ID: " + studentProfileId));

        String studentId = profile.getStudentId();

        // 1. Verify Course Enrollments (Protected Academic History)
        if (enrollmentRepository.existsByStudentProfileId(studentProfileId)) {
            throw new IllegalArgumentException("Cannot delete student '" + studentId + "' because academic course enrollments exist. Use account deactivation instead.");
        }

        // 2. Verify Attendance Records (Protected Academic History)
        if (attendanceRecordRepository.existsByStudentProfileId(studentProfileId)) {
            throw new IllegalArgumentException("Cannot delete student '" + studentId + "' because attendance records exist. Use account deactivation instead.");
        }

        // 3. Verify Assignment Submissions (Protected Academic History)
        if (assignmentSubmissionRepository.existsByStudentProfileId(studentProfileId)) {
            throw new IllegalArgumentException("Cannot delete student '" + studentId + "' because assignment submissions exist. Use account deactivation instead.");
        }

        // 4. Verify Assignment Submission History (Protected Academic History)
        if (assignmentSubmissionHistoryRepository.existsByStudentProfileId(studentProfileId)) {
            throw new IllegalArgumentException("Cannot delete student '" + studentId + "' because assignment submission history exists. Use account deactivation instead.");
        }

        // 5. Safe Permanent Deletion of Eligible Unreferenced Account & Profile
        User user = profile.getUser();
        try {
            studentProfileRepository.delete(profile);
            studentProfileRepository.flush();

            if (user != null) {
                loginIdentifierRepository.deleteByUserId(user.getId());
                userRepository.delete(user);
                userRepository.flush();
            }
        } catch (DataIntegrityViolationException ex) {
            throw new IllegalArgumentException("Cannot delete student '" + studentId + "' due to existing academic references. Use account deactivation instead.");
        }
    }
}
