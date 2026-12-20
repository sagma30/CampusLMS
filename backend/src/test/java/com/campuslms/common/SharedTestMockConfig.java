package com.campuslms.common;

import com.campuslms.repository.*;
import org.mockito.Mockito;
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

/**
 * Shared test configuration providing default mock repository beans when JPA auto-configuration
 * is excluded in slice integration tests.
 *
 * Restricted to @Profile("!test") to ensure it NEVER introduces duplicate mock beans
 * into real PostgreSQL database integration tests (which run under the "test" profile).
 */
@Configuration
@Profile("!test")
public class SharedTestMockConfig {

    @Bean
    @ConditionalOnMissingBean
    public CourseOfferingRepository defaultMockCourseOfferingRepository() {
        return Mockito.mock(CourseOfferingRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public CourseTeacherRepository defaultMockCourseTeacherRepository() {
        return Mockito.mock(CourseTeacherRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public CurriculumUnitRepository defaultMockCurriculumUnitRepository() {
        return Mockito.mock(CurriculumUnitRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public AssignmentRepository defaultMockAssignmentRepository() {
        return Mockito.mock(AssignmentRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public AssignmentSubmissionHistoryRepository defaultMockAssignmentSubmissionHistoryRepository() {
        return Mockito.mock(AssignmentSubmissionHistoryRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public AssignmentSubmissionRepository defaultMockAssignmentSubmissionRepository() {
        return Mockito.mock(AssignmentSubmissionRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public EnrollmentRepository defaultMockEnrollmentRepository() {
        return Mockito.mock(EnrollmentRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public AttendanceDeadlineExtensionRepository defaultMockAttendanceDeadlineExtensionRepository() {
        return Mockito.mock(AttendanceDeadlineExtensionRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public LectureSessionRepository defaultMockLectureSessionRepository() {
        return Mockito.mock(LectureSessionRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public AttendanceRecordRepository defaultMockAttendanceRecordRepository() {
        return Mockito.mock(AttendanceRecordRepository.class);
    }

    @Bean
    @ConditionalOnMissingBean
    public AttendanceAuditLogRepository defaultMockAttendanceAuditLogRepository() {
        return Mockito.mock(AttendanceAuditLogRepository.class);
    }
}
