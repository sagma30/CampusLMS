package com.campuslms.websocket;

import com.campuslms.dto.attendance.AttendanceUpdatedEvent;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.security.JwtService;
import com.campuslms.security.UserPrincipal;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.messaging.Message;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.MessageBuilder;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.AuthenticationCredentialsNotFoundException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.test.context.transaction.TestTransaction;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.AbstractPlatformTransactionManager;
import org.springframework.transaction.support.DefaultTransactionStatus;

import java.time.Instant;
import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@SpringBootTest
@Import(WebSocketAttendanceIntegrationTest.TestTxConfig.class)
class WebSocketAttendanceIntegrationTest {

    @TestConfiguration
    static class TestTxConfig {
        @Bean
        public PlatformTransactionManager transactionManager() {
            return new AbstractPlatformTransactionManager() {
                @Override
                protected Object doGetTransaction() {
                    return new Object();
                }

                @Override
                protected void doBegin(Object transaction, TransactionDefinition definition) {}

                @Override
                protected void doCommit(DefaultTransactionStatus status) {}

                @Override
                protected void doRollback(DefaultTransactionStatus status) {}
            };
        }
    }

    @Autowired
    private JwtService jwtService;

    @Autowired
    private WebSocketAuthChannelInterceptor authChannelInterceptor;

    @Autowired
    private WebSocketSubscriptionAuthorizer subscriptionAuthorizer;

    @Autowired
    private AttendanceWebSocketPublisher attendanceWebSocketPublisher;

    @Autowired
    private ApplicationEventPublisher eventPublisher;

    @MockBean
    private SimpMessagingTemplate messagingTemplate;

    @MockBean
    private UserRepository userRepository;

    @MockBean
    private RoleRepository roleRepository;

    @MockBean
    private LoginIdentifierRepository loginIdentifierRepository;

    @MockBean
    private StudentProfileRepository studentProfileRepository;

    @MockBean
    private TeacherProfileRepository teacherProfileRepository;

    @MockBean
    private CourseOfferingRepository courseOfferingRepository;

    @MockBean
    private CourseTeacherRepository courseTeacherRepository;

    @MockBean
    private EnrollmentRepository enrollmentRepository;

    @MockBean
    private LectureSessionRepository lectureSessionRepository;

    @MockBean
    private AttendanceRecordRepository attendanceRecordRepository;

    @MockBean
    private AttendanceAuditLogRepository attendanceAuditLogRepository;

    @MockBean
    private ProgramRepository programRepository;

    @MockBean
    private AcademicYearRepository academicYearRepository;

    @MockBean
    private SemesterRepository semesterRepository;

    @MockBean
    private AcademicTermRepository academicTermRepository;

    @MockBean
    private com.campuslms.service.AdminTeacherService adminTeacherService;

    @MockBean
    private com.campuslms.service.AdminAcademicStructureService adminAcademicStructureService;

    @MockBean
    private com.campuslms.service.AdminStudentService adminStudentService;

    private User studentUser;
    private User otherStudentUser;
    private User teacherUser;
    private User otherTeacherUser;
    private User adminUser;

    private String validStudentToken;
    private String validTeacherToken;
    private String validAdminToken;

    private StudentProfile studentProfile;
    private StudentProfile otherStudentProfile;
    private TeacherProfile teacherProfile;
    private TeacherProfile otherTeacherProfile;

    @BeforeEach
    void setUp() {
        Role studentRole = new Role("STUDENT", "Student", "Student role");
        Role teacherRole = new Role("TEACHER", "Teacher", "Teacher role");
        Role adminRole = new Role("ADMIN", "Admin", "Admin role");

        studentUser = new User();
        studentUser.setId(101L);
        studentUser.setEmail("student@campus.edu");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);

        otherStudentUser = new User();
        otherStudentUser.setId(102L);
        otherStudentUser.setEmail("other.student@campus.edu");
        otherStudentUser.setRole(studentRole);
        otherStudentUser.setIsActive(true);

        teacherUser = new User();
        teacherUser.setId(201L);
        teacherUser.setEmail("teacher@campus.edu");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        otherTeacherUser = new User();
        otherTeacherUser.setId(202L);
        otherTeacherUser.setEmail("other.teacher@campus.edu");
        otherTeacherUser.setRole(teacherRole);
        otherTeacherUser.setIsActive(true);

        adminUser = new User();
        adminUser.setId(301L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        validStudentToken = jwtService.generateToken(studentUser, "STU-2026-001");
        validTeacherToken = jwtService.generateToken(teacherUser, "TCH-2026-001");
        validAdminToken = jwtService.generateToken(adminUser, "admin@campus.edu");

        studentProfile = new StudentProfile();
        studentProfile.setId(501L);
        studentProfile.setUser(studentUser);

        otherStudentProfile = new StudentProfile();
        otherStudentProfile.setId(502L);
        otherStudentProfile.setUser(otherStudentUser);

        teacherProfile = new TeacherProfile();
        teacherProfile.setId(601L);
        teacherProfile.setUser(teacherUser);

        otherTeacherProfile = new TeacherProfile();
        otherTeacherProfile.setId(602L);
        otherTeacherProfile.setUser(otherTeacherUser);

        when(studentProfileRepository.findByUserId(101L)).thenReturn(Optional.of(studentProfile));
        when(studentProfileRepository.findByUserId(102L)).thenReturn(Optional.of(otherStudentProfile));
        when(teacherProfileRepository.findByUserId(201L)).thenReturn(Optional.of(teacherProfile));
        when(teacherProfileRepository.findByUserId(202L)).thenReturn(Optional.of(otherTeacherProfile));
    }

    @Test
    @DisplayName("STOMP CONNECT with valid JWT token populates authenticated UserPrincipal")
    void stompConnect_ValidToken_AuthenticatesUser() {
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.CONNECT);
        accessor.addNativeHeader("Authorization", "Bearer " + validStudentToken);
        accessor.setLeaveMutable(true);
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        Message<?> result = authChannelInterceptor.preSend(message, null);
        assertNotNull(result);

        StompHeaderAccessor resultAccessor = MessageHeaderAccessor.getAccessor(result, StompHeaderAccessor.class);
        if (resultAccessor == null) {
            resultAccessor = StompHeaderAccessor.wrap(result);
        }
        assertNotNull(resultAccessor.getUser());
        assertTrue(resultAccessor.getUser() instanceof UsernamePasswordAuthenticationToken);

        UserPrincipal principal = (UserPrincipal) ((UsernamePasswordAuthenticationToken) resultAccessor.getUser()).getPrincipal();
        assertEquals(101L, principal.getUserId());
        assertEquals("STUDENT", principal.getRole());
    }

    @Test
    @DisplayName("STOMP CONNECT without Authorization or passcode header throws AuthenticationCredentialsNotFoundException")
    void stompConnect_MissingToken_ThrowsException() {
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.CONNECT);
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertThrows(AuthenticationCredentialsNotFoundException.class, () ->
                authChannelInterceptor.preSend(message, null)
        );
    }

    @Test
    @DisplayName("STOMP CONNECT with invalid/tampered token throws AccessDeniedException")
    void stompConnect_InvalidToken_ThrowsAccessDenied() {
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.CONNECT);
        accessor.addNativeHeader("Authorization", "Bearer invalid.jwt.token.string");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertThrows(AccessDeniedException.class, () ->
                authChannelInterceptor.preSend(message, null)
        );
    }

    @Test
    @DisplayName("STOMP SUBSCRIBE without authentication throws AccessDeniedException")
    void stompSubscribe_Unauthenticated_ThrowsAccessDenied() {
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setDestination("/topic/courses/10/attendance");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertThrows(AccessDeniedException.class, () ->
                authChannelInterceptor.preSend(message, null)
        );
    }

    @Test
    @DisplayName("Student SUBSCRIBE to actively enrolled course offering is accepted")
    void studentSubscribe_EnrolledCourse_Allowed() {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(501L, 10L, "ACTIVE"))
                .thenReturn(true);

        UserPrincipal principal = new UserPrincipal(101L, "student@campus.edu", "STUDENT");
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setUser(new UsernamePasswordAuthenticationToken(principal, null, principal.getAuthorities()));
        accessor.setDestination("/topic/courses/10/attendance");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertDoesNotThrow(() -> authChannelInterceptor.preSend(message, null));
    }

    @Test
    @DisplayName("Student SUBSCRIBE to non-enrolled course offering throws AccessDeniedException")
    void studentSubscribe_NonEnrolledCourse_Rejected() {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(501L, 99L, "ACTIVE"))
                .thenReturn(false);

        UserPrincipal principal = new UserPrincipal(101L, "student@campus.edu", "STUDENT");
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setUser(new UsernamePasswordAuthenticationToken(principal, null, principal.getAuthorities()));
        accessor.setDestination("/topic/courses/99/attendance");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertThrows(AccessDeniedException.class, () ->
                authChannelInterceptor.preSend(message, null)
        );
    }

    @Test
    @DisplayName("Student SUBSCRIBE to own student topic is accepted")
    void studentSubscribe_OwnStudentTopic_Allowed() {
        UserPrincipal principal = new UserPrincipal(101L, "student@campus.edu", "STUDENT");
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setUser(new UsernamePasswordAuthenticationToken(principal, null, principal.getAuthorities()));
        accessor.setDestination("/topic/students/501/attendance");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertDoesNotThrow(() -> authChannelInterceptor.preSend(message, null));
    }

    @Test
    @DisplayName("Student SUBSCRIBE to another student's topic throws AccessDeniedException")
    void studentSubscribe_OtherStudentTopic_Rejected() {
        UserPrincipal principal = new UserPrincipal(101L, "student@campus.edu", "STUDENT");
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setUser(new UsernamePasswordAuthenticationToken(principal, null, principal.getAuthorities()));
        // Attempting to subscribe to other student's ID 502
        accessor.setDestination("/topic/students/502/attendance");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertThrows(AccessDeniedException.class, () ->
                authChannelInterceptor.preSend(message, null)
        );
    }

    @Test
    @DisplayName("Teacher SUBSCRIBE to assigned course offering is accepted")
    void teacherSubscribe_AssignedCourse_Allowed() {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(10L, 601L))
                .thenReturn(true);

        UserPrincipal principal = new UserPrincipal(201L, "teacher@campus.edu", "TEACHER");
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setUser(new UsernamePasswordAuthenticationToken(principal, null, principal.getAuthorities()));
        accessor.setDestination("/topic/courses/10/attendance");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertDoesNotThrow(() -> authChannelInterceptor.preSend(message, null));
    }

    @Test
    @DisplayName("Teacher SUBSCRIBE to unassigned course offering throws AccessDeniedException")
    void teacherSubscribe_UnassignedCourse_Rejected() {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(99L, 601L))
                .thenReturn(false);

        UserPrincipal principal = new UserPrincipal(201L, "teacher@campus.edu", "TEACHER");
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.SUBSCRIBE);
        accessor.setUser(new UsernamePasswordAuthenticationToken(principal, null, principal.getAuthorities()));
        accessor.setDestination("/topic/courses/99/attendance");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertThrows(AccessDeniedException.class, () ->
                authChannelInterceptor.preSend(message, null)
        );
    }

    @Test
    @DisplayName("Client STOMP SEND is rejected with AccessDeniedException (publishing prohibited)")
    void stompSend_ClientPublishingProhibited() {
        UserPrincipal principal = new UserPrincipal(101L, "student@campus.edu", "STUDENT");
        StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.SEND);
        accessor.setUser(new UsernamePasswordAuthenticationToken(principal, null, principal.getAuthorities()));
        accessor.setDestination("/topic/courses/10/attendance");
        Message<byte[]> message = MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());

        assertThrows(AccessDeniedException.class, () ->
                authChannelInterceptor.preSend(message, null)
        );
    }

    @Test
    @DisplayName("Event publication sends lightweight notification without sensitive data to topic destinations")
    void eventPublication_PublishesLightweightEvent() {
        AttendanceUpdatedEvent event = new AttendanceUpdatedEvent(
                10L,
                400L,
                LocalDate.of(2026, 11, 2),
                Instant.now(),
                "ATTENDANCE_RECORDED"
        );

        attendanceWebSocketPublisher.onAttendanceRecorded(event);

        verify(messagingTemplate, times(1))
                .convertAndSend(eq("/topic/courses/10/attendance"), eq(event));
        verify(messagingTemplate, times(1))
                .convertAndSend(eq("/topic/attendance/courses/10"), eq(event));
    }

    @Test
    @Transactional
    @DisplayName("Transaction rollback test: Event is NOT published when transaction rolls back")
    void transactionRollback_NoEventPublished() {
        clearInvocations(messagingTemplate);

        AttendanceUpdatedEvent event = new AttendanceUpdatedEvent(
                999L,
                888L,
                LocalDate.of(2026, 11, 2),
                Instant.now(),
                "ATTENDANCE_RECORDED"
        );

        eventPublisher.publishEvent(event);

        TestTransaction.flagForRollback();
        TestTransaction.end();

        verify(messagingTemplate, never()).convertAndSend(anyString(), any(Object.class));
    }

    @Test
    @Transactional
    @DisplayName("Transaction commit test: Event IS published when transaction commits successfully")
    void transactionCommit_EventPublishedAfterCommit() {
        clearInvocations(messagingTemplate);

        AttendanceUpdatedEvent event = new AttendanceUpdatedEvent(
                999L,
                888L,
                LocalDate.of(2026, 11, 2),
                Instant.now(),
                "ATTENDANCE_RECORDED"
        );

        eventPublisher.publishEvent(event);

        TestTransaction.flagForCommit();
        TestTransaction.end();

        verify(messagingTemplate, times(1))
                .convertAndSend(eq("/topic/courses/999/attendance"), eq(event));
        verify(messagingTemplate, times(1))
                .convertAndSend(eq("/topic/attendance/courses/999"), eq(event));
    }
}
