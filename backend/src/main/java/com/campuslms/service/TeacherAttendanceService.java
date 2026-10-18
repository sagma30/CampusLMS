package com.campuslms.service;

import com.campuslms.dto.attendance.*;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class TeacherAttendanceService {

    private final TeacherProfileRepository teacherProfileRepository;
    private final LectureSessionRepository lectureSessionRepository;
    private final CourseTeacherRepository courseTeacherRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final StudentProfileRepository studentProfileRepository;
    private final AttendanceRecordRepository attendanceRecordRepository;
    private final AttendanceAuditLogRepository attendanceAuditLogRepository;

    public TeacherAttendanceService(
            TeacherProfileRepository teacherProfileRepository,
            LectureSessionRepository lectureSessionRepository,
            CourseTeacherRepository courseTeacherRepository,
            EnrollmentRepository enrollmentRepository,
            StudentProfileRepository studentProfileRepository,
            AttendanceRecordRepository attendanceRecordRepository,
            AttendanceAuditLogRepository attendanceAuditLogRepository
    ) {
        this.teacherProfileRepository = teacherProfileRepository;
        this.lectureSessionRepository = lectureSessionRepository;
        this.courseTeacherRepository = courseTeacherRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.studentProfileRepository = studentProfileRepository;
        this.attendanceRecordRepository = attendanceRecordRepository;
        this.attendanceAuditLogRepository = attendanceAuditLogRepository;
    }

    @Transactional(readOnly = true)
    public List<TeacherLectureItemResponse> getAuthorizedLectures(Long userId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        List<LectureSession> sessions = lectureSessionRepository.findAuthorizedSessionsForTeacher(teacher.getId());

        return sessions.stream().map(session -> {
            Long offeringId = session.getCourseOffering().getId();
            int enrolledCount = enrollmentRepository.findByCourseOfferingIdAndStatus(offeringId, "ACTIVE").size();
            int markedCount = attendanceRecordRepository.findByLectureSessionId(session.getId()).size();
            String room = (session.getTimetableEntry() != null && session.getTimetableEntry().getRoom() != null)
                    ? session.getTimetableEntry().getRoom() : null;
            String courseCode = session.getCourseOffering().getCourse() != null
                    ? session.getCourseOffering().getCourse().getCode() : "";
            String courseTitle = session.getCourseOffering().getCourse() != null
                    ? session.getCourseOffering().getCourse().getName() : "";

            return new TeacherLectureItemResponse(
                    session.getId(),
                    offeringId,
                    courseCode,
                    courseTitle,
                    session.getSessionDate(),
                    session.getStartTime(),
                    session.getEndTime(),
                    session.getStatus(),
                    room,
                    enrolledCount,
                    markedCount
            );
        }).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public LectureRosterResponse getLectureRoster(Long userId, Long lectureSessionId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        LectureSession lectureSession = getAuthorizedLectureSession(teacher, lectureSessionId);

        Long courseOfferingId = lectureSession.getCourseOffering().getId();
        List<Enrollment> enrollments = enrollmentRepository.findByCourseOfferingIdAndStatus(courseOfferingId, "ACTIVE");

        Map<Long, String> existingStatuses = attendanceRecordRepository.findByLectureSessionId(lectureSessionId)
                .stream()
                .collect(Collectors.toMap(
                        ar -> ar.getStudentProfile().getId(),
                        AttendanceRecord::getStatus,
                        (s1, s2) -> s1
                ));

        List<RosterStudentItem> studentItems = enrollments.stream()
                .map(e -> {
                    StudentProfile sp = e.getStudentProfile();
                    String status = existingStatuses.get(sp.getId());
                    return new RosterStudentItem(
                            sp.getId(),
                            sp.getStudentId(),
                            sp.getFirstName(),
                            sp.getLastName(),
                            status
                    );
                })
                .sorted(Comparator.comparing(RosterStudentItem::getLastName)
                        .thenComparing(RosterStudentItem::getFirstName))
                .collect(Collectors.toList());

        String courseCode = lectureSession.getCourseOffering().getCourse() != null
                ? lectureSession.getCourseOffering().getCourse().getCode() : "";
        String courseTitle = lectureSession.getCourseOffering().getCourse() != null
                ? lectureSession.getCourseOffering().getCourse().getName() : "";

        return new LectureRosterResponse(
                lectureSession.getId(),
                courseOfferingId,
                courseCode,
                courseTitle,
                lectureSession.getSessionDate(),
                lectureSession.getStartTime(),
                lectureSession.getEndTime(),
                lectureSession.getStatus(),
                studentItems
        );
    }

    @Transactional
    public AttendanceRecordResponse recordAttendance(Long userId, Long lectureSessionId, RecordAttendanceRequest request) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        LectureSession lectureSession = getAuthorizedLectureSession(teacher, lectureSessionId);

        Long courseOfferingId = lectureSession.getCourseOffering().getId();

        ZoneId zone = ZoneId.of("Asia/Kolkata");
        ZonedDateTime lectureStart = ZonedDateTime.of(
                lectureSession.getSessionDate(),
                lectureSession.getStartTime(),
                zone
        );
        boolean correctionWindowExpired = ZonedDateTime.now(zone).isAfter(lectureStart.plusDays(7));

        int presentCount = 0;
        int absentCount = 0;

        for (AttendanceItem item : request.getRecords()) {
            Long studentProfileId = item.getStudentProfileId();
            StudentProfile student = studentProfileRepository.findById(studentProfileId)
                    .orElseThrow(() -> new IllegalArgumentException("Student not found with ID: " + studentProfileId));

            boolean isEnrolled = enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(
                    studentProfileId, courseOfferingId, "ACTIVE"
            );
            if (!isEnrolled) {
                throw new IllegalArgumentException("Student " + student.getStudentId() + " is not actively enrolled in this course offering");
            }

            Optional<AttendanceRecord> existingOpt = attendanceRecordRepository
                    .findByLectureSessionIdAndStudentProfileId(lectureSessionId, studentProfileId);

            if (existingOpt.isPresent()) {
                if (correctionWindowExpired) {
                    throw new IllegalStateException("Attendance correction rejected: 7-day correction window has expired.");
                }

                AttendanceRecord existing = existingOpt.get();
                if (!existing.getStatus().equalsIgnoreCase(item.getStatus())) {
                    AttendanceAuditLog auditLog = new AttendanceAuditLog();
                    auditLog.setAttendanceRecord(existing);
                    auditLog.setActorTeacher(teacher);
                    auditLog.setPreviousStatus(existing.getStatus());
                    auditLog.setNewStatus(item.getStatus());
                    auditLog.setReason(request.getCorrectionReason() != null && !request.getCorrectionReason().isBlank()
                            ? request.getCorrectionReason()
                            : "Attendance correction by teacher");
                    auditLog.setChangedAt(Instant.now());
                    attendanceAuditLogRepository.save(auditLog);

                    existing.setStatus(item.getStatus());
                    existing.setCorrectionReason(request.getCorrectionReason());
                    existing.setUpdatedAt(Instant.now());
                    attendanceRecordRepository.save(existing);
                }
            } else {
                AttendanceRecord record = new AttendanceRecord();
                record.setLectureSession(lectureSession);
                record.setStudentProfile(student);
                record.setStatus(item.getStatus());
                record.setMarkedByTeacher(teacher);
                record.setMarkedAt(Instant.now());
                record.setUpdatedAt(Instant.now());
                record.setCorrectionReason(request.getCorrectionReason());
                attendanceRecordRepository.save(record);
            }

            if ("PRESENT".equalsIgnoreCase(item.getStatus())) {
                presentCount++;
            } else {
                absentCount++;
            }
        }

        return new AttendanceRecordResponse(
                lectureSession.getId(),
                lectureSession.getSessionDate(),
                request.getRecords().size(),
                presentCount,
                absentCount,
                "Attendance successfully recorded"
        );
    }

    private TeacherProfile getAuthorizedTeacher(Long userId) {
        return teacherProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new AccessDeniedException("Authenticated user is not registered as a teacher"));
    }

    private LectureSession getAuthorizedLectureSession(TeacherProfile teacher, Long lectureSessionId) {
        LectureSession lectureSession = lectureSessionRepository.findById(lectureSessionId)
                .orElseThrow(() -> new IllegalArgumentException("Lecture session not found with ID: " + lectureSessionId));

        boolean isAssignedToSession = lectureSession.getTeacherProfile() != null
                && lectureSession.getTeacherProfile().getId().equals(teacher.getId());

        boolean isCourseTeacher = courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(
                lectureSession.getCourseOffering().getId(), teacher.getId()
        );

        if (!isAssignedToSession && !isCourseTeacher) {
            throw new AccessDeniedException("Teacher is not authorized to manage attendance for this lecture session");
        }

        return lectureSession;
    }
}
