package com.campuslms.service;

import com.campuslms.dto.attendance.*;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.springframework.context.ApplicationEventPublisher;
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
    private final CourseOfferingRepository courseOfferingRepository;
    private final AttendanceDeadlineExtensionRepository attendanceDeadlineExtensionRepository;
    private final ApplicationEventPublisher eventPublisher;

    public TeacherAttendanceService(
            TeacherProfileRepository teacherProfileRepository,
            LectureSessionRepository lectureSessionRepository,
            CourseTeacherRepository courseTeacherRepository,
            EnrollmentRepository enrollmentRepository,
            StudentProfileRepository studentProfileRepository,
            AttendanceRecordRepository attendanceRecordRepository,
            AttendanceAuditLogRepository attendanceAuditLogRepository,
            CourseOfferingRepository courseOfferingRepository,
            AttendanceDeadlineExtensionRepository attendanceDeadlineExtensionRepository,
            ApplicationEventPublisher eventPublisher
    ) {
        this.teacherProfileRepository = teacherProfileRepository;
        this.lectureSessionRepository = lectureSessionRepository;
        this.courseTeacherRepository = courseTeacherRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.studentProfileRepository = studentProfileRepository;
        this.attendanceRecordRepository = attendanceRecordRepository;
        this.attendanceAuditLogRepository = attendanceAuditLogRepository;
        this.courseOfferingRepository = courseOfferingRepository;
        this.attendanceDeadlineExtensionRepository = attendanceDeadlineExtensionRepository;
        this.eventPublisher = eventPublisher;
    }

    @Transactional(readOnly = true)
    public List<TeacherLectureItemResponse> getAuthorizedLectures(Long userId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        List<LectureSession> sessions = lectureSessionRepository.findAuthorizedSessionsForTeacher(teacher.getId());

        Instant now = Instant.now();
        ZoneId zone = ZoneId.of("Asia/Kolkata");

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

            ZonedDateTime lectureStart = ZonedDateTime.of(
                    session.getSessionDate(),
                    session.getStartTime(),
                    zone
            );
            Instant standardDeadline = lectureStart.plusDays(7).toInstant();
            List<AttendanceDeadlineExtension> activeExtensions = attendanceDeadlineExtensionRepository
                    .findActiveExtensions(session.getId(), now);
            boolean extensionActive = !activeExtensions.isEmpty();
            Instant effectiveDeadline = extensionActive
                    ? activeExtensions.get(0).getExtendedDeadline()
                    : standardDeadline;
            boolean canSubmit = now.isBefore(effectiveDeadline);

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
                    markedCount,
                    extensionActive,
                    effectiveDeadline,
                    canSubmit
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

        ZoneId zone = ZoneId.of("Asia/Kolkata");
        Instant now = Instant.now();
        ZonedDateTime lectureStart = ZonedDateTime.of(
                lectureSession.getSessionDate(),
                lectureSession.getStartTime(),
                zone
        );
        Instant standardDeadline = lectureStart.plusDays(7).toInstant();
        List<AttendanceDeadlineExtension> activeExtensions = attendanceDeadlineExtensionRepository
                .findActiveExtensions(lectureSessionId, now);
        boolean extensionActive = !activeExtensions.isEmpty();
        Instant effectiveDeadline = extensionActive
                ? activeExtensions.get(0).getExtendedDeadline()
                : standardDeadline;
        boolean canSubmit = now.isBefore(effectiveDeadline);
        String extensionReason = extensionActive
                ? activeExtensions.get(0).getReason()
                : null;

        return new LectureRosterResponse(
                lectureSession.getId(),
                courseOfferingId,
                courseCode,
                courseTitle,
                lectureSession.getSessionDate(),
                lectureSession.getStartTime(),
                lectureSession.getEndTime(),
                lectureSession.getStatus(),
                studentItems,
                extensionActive,
                effectiveDeadline,
                canSubmit,
                extensionReason
        );
    }

    @Transactional(readOnly = true)
    public List<TeacherCourseOptionResponse> getAssignedCourseOfferings(Long userId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        List<CourseTeacher> assignments = courseTeacherRepository.findWithDetailsByTeacherProfileId(teacher.getId());

        return assignments.stream().map(ct -> {
            CourseOffering offering = ct.getCourseOffering();
            String courseCode = (offering != null && offering.getCourse() != null)
                    ? offering.getCourse().getCode() : "";
            String courseTitle = (offering != null && offering.getCourse() != null)
                    ? offering.getCourse().getName() : "";
            AcademicTerm term = offering != null ? offering.getAcademicTerm() : null;
            String year = (term != null && term.getAcademicYear() != null) ? term.getAcademicYear().getName() : "";
            String sem = (term != null && term.getSemester() != null) ? "Sem " + term.getSemester().getSemesterNumber() : "";
            String termName = (year + " " + sem).trim();

            int enrolledCount = offering != null
                    ? (int) enrollmentRepository.countByCourseOfferingIdAndStatus(offering.getId(), "ACTIVE")
                    : 0;

            return new TeacherCourseOptionResponse(
                    offering != null ? offering.getId() : null,
                    courseCode,
                    courseTitle,
                    termName,
                    enrolledCount
            );
        }).collect(Collectors.toList());
    }

    @Transactional
    public TeacherLectureItemResponse createLectureSession(Long userId, CreateLectureSessionRequest request) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        Long offeringId = request.getCourseOfferingId();

        boolean isAssigned = courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(
                offeringId, teacher.getId()
        );
        if (!isAssigned) {
            throw new AccessDeniedException("Teacher is not authorized to create lecture sessions for this course offering");
        }

        if (request.getStartTime() == null || request.getEndTime() == null || !request.getStartTime().isBefore(request.getEndTime())) {
            throw new IllegalArgumentException("Start time must be before end time");
        }

        if (request.getSessionDate() == null) {
            throw new IllegalArgumentException("Session date cannot be null");
        }

        CourseOffering offering = courseOfferingRepository.findById(offeringId)
                .orElseThrow(() -> new IllegalArgumentException("Course offering not found with ID: " + offeringId));

        // Concurrency / Duplicate check on same course offering, teacher, and date
        List<LectureSession> existingOnDate = lectureSessionRepository.findByCourseOfferingIdAndTeacherProfileIdAndSessionDate(
                offeringId, teacher.getId(), request.getSessionDate()
        );
        boolean hasOverlap = existingOnDate.stream().anyMatch(s ->
                !"CANCELLED".equalsIgnoreCase(s.getStatus()) &&
                (request.getStartTime().equals(s.getStartTime()) ||
                 (request.getStartTime().isBefore(s.getEndTime()) && request.getEndTime().isAfter(s.getStartTime())))
        );
        if (hasOverlap) {
            throw new IllegalStateException("A lecture session already exists for this course offering overlapping with the specified time slot.");
        }

        LectureSession session = new LectureSession();
        session.setCourseOffering(offering);
        session.setTeacherProfile(teacher);
        session.setSessionDate(request.getSessionDate());
        session.setStartTime(request.getStartTime());
        session.setEndTime(request.getEndTime());
        session.setStatus("SCHEDULED");

        LectureSession saved = lectureSessionRepository.save(session);

        int enrolledCount = (int) enrollmentRepository.countByCourseOfferingIdAndStatus(offeringId, "ACTIVE");
        String courseCode = offering.getCourse() != null ? offering.getCourse().getCode() : "";
        String courseTitle = offering.getCourse() != null ? offering.getCourse().getName() : "";

        return new TeacherLectureItemResponse(
                saved.getId(),
                offeringId,
                courseCode,
                courseTitle,
                saved.getSessionDate(),
                saved.getStartTime(),
                saved.getEndTime(),
                saved.getStatus(),
                null,
                enrolledCount,
                0
        );
    }

    @Transactional
    public AttendanceRecordResponse recordAttendance(Long userId, Long lectureSessionId, RecordAttendanceRequest request) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        LectureSession lectureSession = getAuthorizedLectureSession(teacher, lectureSessionId);

        Long courseOfferingId = lectureSession.getCourseOffering().getId();

        // Enforce complete roster submission for actively enrolled students
        List<Enrollment> activeEnrollments = enrollmentRepository.findByCourseOfferingIdAndStatus(courseOfferingId, "ACTIVE");
        if (!activeEnrollments.isEmpty()) {
            Set<Long> activeStudentIds = activeEnrollments.stream()
                    .map(e -> e.getStudentProfile().getId())
                    .collect(Collectors.toSet());
            Set<Long> submittedStudentIds = (request.getRecords() != null)
                    ? request.getRecords().stream().map(AttendanceItem::getStudentProfileId).collect(Collectors.toSet())
                    : Collections.emptySet();
            if (!submittedStudentIds.containsAll(activeStudentIds)) {
                throw new IllegalArgumentException("Incomplete roster submission. Attendance must be marked for all actively enrolled students.");
            }
        }

        ZoneId zone = ZoneId.of("Asia/Kolkata");
        ZonedDateTime lectureStart = ZonedDateTime.of(
                lectureSession.getSessionDate(),
                lectureSession.getStartTime(),
                zone
        );
        Instant standardDeadline = lectureStart.plusDays(7).toInstant();
        Instant now = Instant.now();

        if (now.isAfter(standardDeadline)) {
            List<AttendanceDeadlineExtension> activeExtensions = attendanceDeadlineExtensionRepository
                    .findActiveExtensions(lectureSessionId, now);
            boolean hasValidExtension = activeExtensions.stream()
                    .anyMatch(ext -> ext.getExtendedDeadline().isAfter(now));

            if (!hasValidExtension) {
                throw new IllegalStateException("Attendance submission rejected: 7-day correction window has expired and no active administrative extension exists.");
            }
        }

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

        // Atomically transition SCHEDULED session to CONDUCTED upon recording attendance
        if (!"CONDUCTED".equalsIgnoreCase(lectureSession.getStatus())) {
            lectureSession.setStatus("CONDUCTED");
            if (lectureSession.getConductedAt() == null) {
                lectureSession.setConductedAt(Instant.now());
            }
            lectureSessionRepository.save(lectureSession);
        }

        // Publish real-time attendance update event to Spring event bus
        // (Handled by @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT))
        AttendanceUpdatedEvent event = new AttendanceUpdatedEvent(
                courseOfferingId,
                lectureSession.getId(),
                lectureSession.getSessionDate(),
                Instant.now(),
                "ATTENDANCE_RECORDED"
        );
        eventPublisher.publishEvent(event);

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
