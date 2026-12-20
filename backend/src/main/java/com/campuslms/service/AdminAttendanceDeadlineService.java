package com.campuslms.service;

import com.campuslms.dto.attendance.AttendanceExtensionResponse;
import com.campuslms.dto.attendance.GrantAttendanceExtensionRequest;
import com.campuslms.dto.attendance.LectureSessionExtensionStatusResponse;
import com.campuslms.entity.AttendanceDeadlineExtension;
import com.campuslms.entity.LectureSession;
import com.campuslms.entity.User;
import com.campuslms.repository.AttendanceDeadlineExtensionRepository;
import com.campuslms.repository.AttendanceRecordRepository;
import com.campuslms.repository.LectureSessionRepository;
import com.campuslms.repository.UserRepository;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class AdminAttendanceDeadlineService {

    private static final ZoneId COLLEGE_ZONE = ZoneId.of("Asia/Kolkata");
    private static final int STANDARD_CORRECTION_WINDOW_DAYS = 7;

    private final AttendanceDeadlineExtensionRepository extensionRepository;
    private final LectureSessionRepository lectureSessionRepository;
    private final AttendanceRecordRepository attendanceRecordRepository;
    private final UserRepository userRepository;

    public AdminAttendanceDeadlineService(
            AttendanceDeadlineExtensionRepository extensionRepository,
            LectureSessionRepository lectureSessionRepository,
            AttendanceRecordRepository attendanceRecordRepository,
            UserRepository userRepository
    ) {
        this.extensionRepository = extensionRepository;
        this.lectureSessionRepository = lectureSessionRepository;
        this.attendanceRecordRepository = attendanceRecordRepository;
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public List<LectureSessionExtensionStatusResponse> getAllSessionsWithStatus() {
        List<LectureSession> sessions = lectureSessionRepository.findAll(
                Sort.by(Sort.Direction.DESC, "sessionDate", "startTime")
        );

        Instant now = Instant.now();
        return sessions.stream()
                .map(session -> mapToSessionStatusResponse(session, now))
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public LectureSessionExtensionStatusResponse getSessionStatus(Long sessionId) {
        LectureSession session = lectureSessionRepository.findById(sessionId)
                .orElseThrow(() -> new IllegalArgumentException("Lecture session not found with ID: " + sessionId));
        return mapToSessionStatusResponse(session, Instant.now());
    }

    @Transactional
    public AttendanceExtensionResponse grantExtension(Long adminUserId, Long sessionId, GrantAttendanceExtensionRequest request) {
        // 1. Verify admin identity and role
        User adminUser = userRepository.findById(adminUserId)
                .orElseThrow(() -> new IllegalArgumentException("Admin user not found with ID: " + adminUserId));
        if (adminUser.getRole() == null || !"ADMIN".equalsIgnoreCase(adminUser.getRole().getCode())) {
            throw new AccessDeniedException("Only institutional administrators may grant attendance deadline extensions");
        }

        // 2. Verify lecture session existence
        LectureSession session = lectureSessionRepository.findById(sessionId)
                .orElseThrow(() -> new IllegalArgumentException("Lecture session not found with ID: " + sessionId));

        // 3. Validate mandatory meaningful reason
        if (request.getReason() == null || request.getReason().trim().length() < 10) {
            throw new IllegalArgumentException("A meaningful extension reason is mandatory (minimum 10 characters required)");
        }

        // 4. Validate requested deadline is provided and strictly in the future
        Instant requestedDeadline = request.getExtendedDeadline();
        if (requestedDeadline == null) {
            throw new IllegalArgumentException("Extended deadline timestamp must not be null");
        }
        Instant now = Instant.now();
        if (!requestedDeadline.isAfter(now)) {
            throw new IllegalArgumentException("Extended deadline must be in the future");
        }

        // 5. Compute standard 7-day deadline from scheduled lecture start
        Instant standardDeadline = computeStandardDeadline(session);

        // 6. Exceptional check: extension must extend strictly beyond the standard 7-day deadline
        if (!requestedDeadline.isAfter(standardDeadline)) {
            throw new IllegalArgumentException(
                    "Exceptional deadline extensions must extend strictly beyond the standard 7-day deadline (" + standardDeadline + ")"
            );
        }

        // 7. Deterministic check on existing extensions: new deadline must extend strictly beyond any active extension
        Optional<AttendanceDeadlineExtension> latestExtensionOpt = extensionRepository
                .findTopByLectureSessionIdOrderByExtendedDeadlineDesc(sessionId);
        if (latestExtensionOpt.isPresent()) {
            Instant currentMaxDeadline = latestExtensionOpt.get().getExtendedDeadline();
            if (!requestedDeadline.isAfter(currentMaxDeadline)) {
                throw new IllegalArgumentException(
                        "New extended deadline must be later than the existing extended deadline (" + currentMaxDeadline + ")"
                );
            }
        }

        // 8. Persist extension audit record (Never touches attendance_records)
        AttendanceDeadlineExtension extension = new AttendanceDeadlineExtension(
                session,
                adminUser,
                standardDeadline,
                requestedDeadline,
                request.getReason().trim()
        );

        AttendanceDeadlineExtension saved = extensionRepository.save(extension);

        return mapToExtensionResponse(saved, now);
    }

    public Instant computeStandardDeadline(LectureSession session) {
        ZonedDateTime lectureStart = ZonedDateTime.of(
                session.getSessionDate(),
                session.getStartTime(),
                COLLEGE_ZONE
        );
        return lectureStart.plusDays(STANDARD_CORRECTION_WINDOW_DAYS).toInstant();
    }

    private LectureSessionExtensionStatusResponse mapToSessionStatusResponse(LectureSession session, Instant now) {
        LectureSessionExtensionStatusResponse response = new LectureSessionExtensionStatusResponse();
        response.setLectureSessionId(session.getId());

        if (session.getCourseOffering() != null) {
            response.setCourseOfferingId(session.getCourseOffering().getId());
            if (session.getCourseOffering().getCourse() != null) {
                response.setCourseCode(session.getCourseOffering().getCourse().getCode());
                response.setCourseTitle(session.getCourseOffering().getCourse().getName());
            }
        }

        if (session.getTeacherProfile() != null) {
            response.setTeacherProfileId(session.getTeacherProfile().getId());
            response.setTeacherName(
                    (session.getTeacherProfile().getFirstName() + " " + session.getTeacherProfile().getLastName()).trim()
            );
        }

        response.setSessionDate(session.getSessionDate());
        response.setStartTime(session.getStartTime());
        response.setEndTime(session.getEndTime());
        response.setStatus(session.getStatus());

        boolean hasAttendance = !attendanceRecordRepository.findByLectureSessionId(session.getId()).isEmpty();
        response.setAttendanceMarked(hasAttendance);

        Instant standardDeadline = computeStandardDeadline(session);
        response.setStandardDeadline(standardDeadline);

        List<AttendanceDeadlineExtension> extensions = extensionRepository
                .findByLectureSessionIdOrderByCreatedAtDesc(session.getId());

        List<AttendanceExtensionResponse> extensionResponses = extensions.stream()
                .map(ext -> mapToExtensionResponse(ext, now))
                .collect(Collectors.toList());
        response.setExtensions(extensionResponses);

        Optional<AttendanceDeadlineExtension> latestActiveOpt = extensions.stream()
                .filter(ext -> ext.getExtendedDeadline().isAfter(now))
                .findFirst();

        if (latestActiveOpt.isPresent()) {
            response.setEffectiveDeadline(latestActiveOpt.get().getExtendedDeadline());
            response.setHasActiveExtension(true);
            response.setOverdue(false);
        } else {
            response.setEffectiveDeadline(standardDeadline);
            response.setHasActiveExtension(false);
            response.setOverdue(now.isAfter(standardDeadline));
        }

        return response;
    }

    private AttendanceExtensionResponse mapToExtensionResponse(AttendanceDeadlineExtension ext, Instant now) {
        String adminName = ext.getGrantedByUser() != null
                ? ext.getGrantedByUser().getEmail()
                : "System Administrator";

        LectureSession session = ext.getLectureSession();
        String courseCode = (session != null && session.getCourseOffering() != null && session.getCourseOffering().getCourse() != null)
                ? session.getCourseOffering().getCourse().getCode() : "";
        String courseTitle = (session != null && session.getCourseOffering() != null && session.getCourseOffering().getCourse() != null)
                ? session.getCourseOffering().getCourse().getName() : "";

        return new AttendanceExtensionResponse(
                ext.getId(),
                session != null ? session.getId() : null,
                courseCode,
                courseTitle,
                session != null ? session.getSessionDate() : null,
                ext.getGrantedByUser() != null ? ext.getGrantedByUser().getId() : null,
                adminName,
                ext.getOriginalDeadline(),
                ext.getExtendedDeadline(),
                ext.getReason(),
                ext.getCreatedAt(),
                ext.getExtendedDeadline().isAfter(now)
        );
    }
}

