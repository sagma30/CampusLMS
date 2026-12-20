package com.campuslms.websocket;

import com.campuslms.entity.StudentProfile;
import com.campuslms.entity.TeacherProfile;
import com.campuslms.repository.CourseTeacherRepository;
import com.campuslms.repository.EnrollmentRepository;
import com.campuslms.repository.StudentProfileRepository;
import com.campuslms.repository.TeacherProfileRepository;
import com.campuslms.security.UserPrincipal;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Component;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
public class WebSocketSubscriptionAuthorizer {

    private static final Pattern COURSE_ATTENDANCE_PATTERN =
            Pattern.compile("^/topic/(?:courses/(\\d+)/attendance|attendance/courses/(\\d+))$");

    private static final Pattern STUDENT_ATTENDANCE_PATTERN =
            Pattern.compile("^/topic/(?:students/(\\d+)/attendance|attendance/students/(\\d+))$");

    private final StudentProfileRepository studentProfileRepository;
    private final TeacherProfileRepository teacherProfileRepository;
    private final CourseTeacherRepository courseTeacherRepository;
    private final EnrollmentRepository enrollmentRepository;

    public WebSocketSubscriptionAuthorizer(
            StudentProfileRepository studentProfileRepository,
            TeacherProfileRepository teacherProfileRepository,
            CourseTeacherRepository courseTeacherRepository,
            EnrollmentRepository enrollmentRepository
    ) {
        this.studentProfileRepository = studentProfileRepository;
        this.teacherProfileRepository = teacherProfileRepository;
        this.courseTeacherRepository = courseTeacherRepository;
        this.enrollmentRepository = enrollmentRepository;
    }

    public void authorizeSubscription(UserPrincipal user, String destination) {
        if (user == null) {
            throw new AccessDeniedException("Unauthenticated subscription: user principal is missing");
        }

        if (destination == null || destination.isBlank()) {
            throw new AccessDeniedException("Subscription destination cannot be blank");
        }

        String role = normalizeRole(user.getRole());

        Matcher courseMatcher = COURSE_ATTENDANCE_PATTERN.matcher(destination);
        if (courseMatcher.matches()) {
            Long courseOfferingId = Long.parseLong(
                    courseMatcher.group(1) != null ? courseMatcher.group(1) : courseMatcher.group(2)
            );
            authorizeCourseAttendanceSubscription(user, role, courseOfferingId);
            return;
        }

        Matcher studentMatcher = STUDENT_ATTENDANCE_PATTERN.matcher(destination);
        if (studentMatcher.matches()) {
            Long studentProfileId = Long.parseLong(
                    studentMatcher.group(1) != null ? studentMatcher.group(1) : studentMatcher.group(2)
            );
            authorizeStudentAttendanceSubscription(user, role, studentProfileId);
            return;
        }

        throw new AccessDeniedException("Unauthorized subscription destination: " + destination);
    }

    private void authorizeCourseAttendanceSubscription(UserPrincipal user, String role, Long courseOfferingId) {
        if ("ADMIN".equals(role)) {
            return;
        }

        if ("STUDENT".equals(role)) {
            StudentProfile student = studentProfileRepository.findByUserId(user.getUserId())
                    .orElseThrow(() -> new AccessDeniedException("Student profile not found for user ID: " + user.getUserId()));

            boolean isEnrolled = enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(
                    student.getId(), courseOfferingId, "ACTIVE"
            );
            if (!isEnrolled) {
                throw new AccessDeniedException(
                        "Access Denied: Student is not actively enrolled in course offering: " + courseOfferingId
                );
            }
            return;
        }

        if ("TEACHER".equals(role)) {
            TeacherProfile teacher = teacherProfileRepository.findByUserId(user.getUserId())
                    .orElseThrow(() -> new AccessDeniedException("Teacher profile not found for user ID: " + user.getUserId()));

            boolean isAssigned = courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(
                    courseOfferingId, teacher.getId()
            );
            if (!isAssigned) {
                throw new AccessDeniedException(
                        "Access Denied: Teacher is not assigned to course offering: " + courseOfferingId
                );
            }
            return;
        }

        throw new AccessDeniedException("Access Denied: Role " + role + " is not permitted to subscribe to course attendance");
    }

    private void authorizeStudentAttendanceSubscription(UserPrincipal user, String role, Long studentProfileId) {
        if ("ADMIN".equals(role)) {
            return;
        }

        if ("STUDENT".equals(role)) {
            StudentProfile student = studentProfileRepository.findByUserId(user.getUserId())
                    .orElseThrow(() -> new AccessDeniedException("Student profile not found for user ID: " + user.getUserId()));

            if (!student.getId().equals(studentProfileId)) {
                throw new AccessDeniedException(
                        "Access Denied: Students are not permitted to subscribe to another student's attendance events"
                );
            }
            return;
        }

        if ("TEACHER".equals(role)) {
            TeacherProfile teacher = teacherProfileRepository.findByUserId(user.getUserId())
                    .orElseThrow(() -> new AccessDeniedException("Teacher profile not found for user ID: " + user.getUserId()));

            // A teacher may only observe attendance for students enrolled in one of their assigned course offerings
            boolean teachesStudent = courseTeacherRepository.findByTeacherProfileId(teacher.getId()).stream()
                    .anyMatch(ct -> enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(
                            studentProfileId, ct.getCourseOffering().getId(), "ACTIVE"
                    ));

            if (!teachesStudent) {
                throw new AccessDeniedException(
                        "Access Denied: Teacher does not teach student with profile ID: " + studentProfileId
                );
            }
            return;
        }

        throw new AccessDeniedException("Access Denied: Role " + role + " is not permitted to subscribe to student attendance");
    }

    private String normalizeRole(String role) {
        if (role == null) return "";
        return role.startsWith("ROLE_") ? role.substring(5) : role;
    }
}

