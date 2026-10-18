package com.campuslms.service;

import com.campuslms.dto.attendance.SessionRecordResponse;
import com.campuslms.dto.attendance.StudentAttendanceOverviewResponse;
import com.campuslms.dto.attendance.SubjectAttendanceSummaryResponse;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class StudentAttendanceService {

    private final StudentProfileRepository studentProfileRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final LectureSessionRepository lectureSessionRepository;
    private final AttendanceRecordRepository attendanceRecordRepository;
    private final CourseTeacherRepository courseTeacherRepository;

    public StudentAttendanceService(
            StudentProfileRepository studentProfileRepository,
            EnrollmentRepository enrollmentRepository,
            LectureSessionRepository lectureSessionRepository,
            AttendanceRecordRepository attendanceRecordRepository,
            CourseTeacherRepository courseTeacherRepository
    ) {
        this.studentProfileRepository = studentProfileRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.lectureSessionRepository = lectureSessionRepository;
        this.attendanceRecordRepository = attendanceRecordRepository;
        this.courseTeacherRepository = courseTeacherRepository;
    }

    @Transactional(readOnly = true)
    public StudentAttendanceOverviewResponse getStudentAttendanceOverview(Long userId) {
        StudentProfile student = studentProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new AccessDeniedException("Authenticated user is not registered as a student"));

        List<Enrollment> activeEnrollments = enrollmentRepository.findByStudentProfileIdAndStatus(student.getId(), "ACTIVE");

        List<SubjectAttendanceSummaryResponse> subjectSummaries = new ArrayList<>();
        int overallAttended = 0;
        int overallTotal = 0;

        for (Enrollment enrollment : activeEnrollments) {
            CourseOffering offering = enrollment.getCourseOffering();
            Long offeringId = offering.getId();

            int totalSessions = (int) lectureSessionRepository.countByCourseOfferingIdAndStatus(offeringId, "CONDUCTED");
            int attendedSessions = (int) attendanceRecordRepository.countByStudentAndCourseOfferingAndStatus(student.getId(), offeringId, "PRESENT");

            double percentage = totalSessions > 0
                    ? Math.round((attendedSessions * 100.0 / totalSessions) * 10.0) / 10.0
                    : 0.0;

            String standing = evaluateStanding(percentage);
            boolean isBelowCutoff = percentage < 75.0;

            overallAttended += attendedSessions;
            overallTotal += totalSessions;

            // Fetch recent conducted records for this subject
            List<AttendanceRecord> recentRecords = attendanceRecordRepository.findByStudentAndCourseOfferingConducted(student.getId(), offeringId);
            List<SessionRecordResponse> sessionResponses = recentRecords.stream()
                    .limit(5)
                    .map(this::mapToSessionResponse)
                    .collect(Collectors.toList());

            String courseCode = offering.getCourse() != null ? offering.getCourse().getCode() : "";
            String courseTitle = offering.getCourse() != null ? offering.getCourse().getName() : "";
            String teacherName = resolveTeacherName(offeringId);

            subjectSummaries.add(new SubjectAttendanceSummaryResponse(
                    offeringId,
                    courseCode,
                    courseTitle,
                    teacherName,
                    attendedSessions,
                    totalSessions,
                    percentage,
                    standing,
                    isBelowCutoff,
                    sessionResponses
            ));
        }

        double overallPercentage = overallTotal > 0
                ? Math.round((overallAttended * 100.0 / overallTotal) * 10.0) / 10.0
                : 0.0;
        String overallStanding = evaluateStanding(overallPercentage);

        String academicTerm = "BCA Semester V";
        String academicYear = "Academic Year 2026–27";
        if (student.getCurrentTerm() != null) {
            if (student.getCurrentTerm().getSemester() != null) {
                academicTerm = "Semester " + student.getCurrentTerm().getSemester().getSemesterNumber();
            }
            if (student.getCurrentTerm().getAcademicYear() != null) {
                academicYear = student.getCurrentTerm().getAcademicYear().getName();
            }
        }

        return new StudentAttendanceOverviewResponse(
                student.getStudentId(),
                academicTerm,
                academicYear,
                overallAttended,
                overallTotal,
                overallPercentage,
                overallStanding,
                subjectSummaries
        );
    }

    @Transactional(readOnly = true)
    public List<SessionRecordResponse> getSubjectAttendanceHistory(Long userId, Long courseOfferingId, String filter) {
        StudentProfile student = studentProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new AccessDeniedException("Authenticated user is not registered as a student"));

        boolean isEnrolled = enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(
                student.getId(), courseOfferingId, "ACTIVE"
        );
        if (!isEnrolled) {
            throw new AccessDeniedException("Student is not actively enrolled in this course offering");
        }

        List<AttendanceRecord> records = attendanceRecordRepository.findByStudentAndCourseOfferingConducted(
                student.getId(), courseOfferingId
        );

        String normalizedFilter = (filter != null ? filter.trim().toUpperCase() : "ALL");

        return records.stream()
                .filter(r -> {
                    if ("PRESENT".equals(normalizedFilter)) {
                        return "PRESENT".equalsIgnoreCase(r.getStatus());
                    } else if ("ABSENT".equals(normalizedFilter)) {
                        return "ABSENT".equalsIgnoreCase(r.getStatus());
                    }
                    return true;
                })
                .map(this::mapToSessionResponse)
                .collect(Collectors.toList());
    }

    private SessionRecordResponse mapToSessionResponse(AttendanceRecord record) {
        LectureSession session = record.getLectureSession();
        String teacherName = session.getTeacherProfile() != null
                ? "Prof. " + session.getTeacherProfile().getFirstName() + " " + session.getTeacherProfile().getLastName()
                : "Faculty";
        String room = (session.getTimetableEntry() != null && session.getTimetableEntry().getRoom() != null)
                ? session.getTimetableEntry().getRoom()
                : "Room 402";

        return new SessionRecordResponse(
                record.getId(),
                session.getCourseOffering().getId(),
                session.getId().intValue(),
                "Conducted Lecture",
                session.getSessionDate(),
                session.getStartTime(),
                session.getEndTime(),
                record.getStatus(),
                "Theory",
                room,
                teacherName
        );
    }

    private String resolveTeacherName(Long courseOfferingId) {
        return courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(courseOfferingId)
                .map(ct -> {
                    TeacherProfile tp = ct.getTeacherProfile();
                    return "Prof. " + tp.getFirstName() + " " + tp.getLastName();
                })
                .orElseGet(() -> {
                    List<CourseTeacher> list = courseTeacherRepository.findByCourseOfferingId(courseOfferingId);
                    if (!list.isEmpty() && list.get(0).getTeacherProfile() != null) {
                        TeacherProfile tp = list.get(0).getTeacherProfile();
                        return "Prof. " + tp.getFirstName() + " " + tp.getLastName();
                    }
                    return "Faculty";
                });
    }

    private String evaluateStanding(double percentage) {
        if (percentage >= 80.0) return "GOOD";
        if (percentage >= 75.0) return "NEAR_CUTOFF";
        return "ATTENTION";
    }
}
