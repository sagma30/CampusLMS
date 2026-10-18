package com.campuslms.service;

import com.campuslms.dto.student.CourseTopicResponse;
import com.campuslms.dto.student.CourseUnitResponse;
import com.campuslms.dto.student.StudentCourseDetailResponse;
import com.campuslms.dto.student.StudentCourseResponse;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.NoSuchElementException;

@Service
public class StudentCourseService {

    private final StudentProfileRepository studentProfileRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final CourseOfferingRepository courseOfferingRepository;
    private final CourseTeacherRepository courseTeacherRepository;
    private final LectureSessionRepository lectureSessionRepository;

    public StudentCourseService(
            StudentProfileRepository studentProfileRepository,
            EnrollmentRepository enrollmentRepository,
            CourseOfferingRepository courseOfferingRepository,
            CourseTeacherRepository courseTeacherRepository,
            LectureSessionRepository lectureSessionRepository
    ) {
        this.studentProfileRepository = studentProfileRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.courseOfferingRepository = courseOfferingRepository;
        this.courseTeacherRepository = courseTeacherRepository;
        this.lectureSessionRepository = lectureSessionRepository;
    }

    @Transactional(readOnly = true)
    public List<StudentCourseResponse> getEnrolledCourses(Long userId) {
        StudentProfile student = resolveStudent(userId);

        List<Enrollment> enrollments = enrollmentRepository.findWithDetailsByStudentProfileIdAndStatus(
                student.getId(), "ACTIVE"
        );

        List<StudentCourseResponse> responses = new ArrayList<>();
        for (Enrollment enrollment : enrollments) {
            CourseOffering offering = enrollment.getCourseOffering();
            if (offering == null || offering.getCourse() == null) continue;

            Course course = offering.getCourse();
            Long offeringId = offering.getId();
            String termName = resolveTermName(offering.getAcademicTerm());
            String teacherName = resolveTeacherName(offeringId);
            String department = course.getDepartment() != null ? course.getDepartment().getName() : null;
            int conducted = (int) lectureSessionRepository.countByCourseOfferingIdAndStatus(offeringId, "CONDUCTED");

            Integer totalPlanned = null;
            if (offering.getCurriculum() != null && "PUBLISHED".equalsIgnoreCase(offering.getCurriculum().getStatus())) {
                CourseCurriculum cur = offering.getCurriculum();
                if (cur.getUnits() != null) {
                    int sum = 0;
                    boolean hasVal = false;
                    for (CurriculumUnit u : cur.getUnits()) {
                        if (u.getPlannedLectures() != null) {
                            sum += u.getPlannedLectures();
                            hasVal = true;
                        }
                    }
                    if (hasVal) {
                        totalPlanned = sum;
                    }
                }
            }

            responses.add(new StudentCourseResponse(
                    offeringId,
                    course.getCode(),
                    course.getName(),
                    termName,
                    teacherName,
                    department,
                    course.getCredits(),
                    conducted,
                    totalPlanned
            ));
        }

        return responses;
    }

    @Transactional(readOnly = true)
    public StudentCourseDetailResponse getCourseDetail(Long userId, Long courseOfferingId) {
        StudentProfile student = resolveStudent(userId);

        boolean isEnrolled = enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(
                student.getId(), courseOfferingId, "ACTIVE"
        );
        if (!isEnrolled) {
            throw new AccessDeniedException("Student is not actively enrolled in this course offering");
        }

        CourseOffering offering = courseOfferingRepository.findWithDetailsById(courseOfferingId)
                .orElseThrow(() -> new NoSuchElementException("Course offering not found"));

        Course course = offering.getCourse();
        if (course == null) {
            throw new NoSuchElementException("Course information missing for this offering");
        }

        String termName = resolveTermName(offering.getAcademicTerm());
        String teacherName = resolveTeacherName(courseOfferingId);
        String department = course.getDepartment() != null ? course.getDepartment().getName() : null;
        int conducted = (int) lectureSessionRepository.countByCourseOfferingIdAndStatus(courseOfferingId, "CONDUCTED");

        CourseCurriculum curriculum = offering.getCurriculum();
        String syllabusOverview;
        List<CourseUnitResponse> unitResponses = new ArrayList<>();
        Integer totalLecturesPlanned = null;

        if (curriculum != null && "PUBLISHED".equalsIgnoreCase(curriculum.getStatus())) {
            syllabusOverview = (curriculum.getSyllabusOverview() != null && !curriculum.getSyllabusOverview().isBlank())
                    ? curriculum.getSyllabusOverview()
                    : ("Curriculum overview and academic syllabus for " + course.getName() + " (" + course.getCode() + ").");

            int plannedSum = 0;
            boolean hasPlanned = false;

            if (curriculum.getUnits() != null) {
                for (CurriculumUnit unit : curriculum.getUnits()) {
                    List<CourseTopicResponse> topicResponses = new ArrayList<>();
                    if (unit.getTopics() != null) {
                        for (CurriculumTopic topic : unit.getTopics()) {
                            topicResponses.add(new CourseTopicResponse(
                                    topic.getTopicCode(),
                                    topic.getTitle(),
                                    topic.getSubtopics(),
                                    topic.getSequenceOrder()
                            ));
                        }
                    }

                    unitResponses.add(new CourseUnitResponse(
                            unit.getUnitNumber(),
                            unit.getTitle(),
                            unit.getDescription(),
                            unit.getPlannedLectures(),
                            topicResponses
                    ));

                    if (unit.getPlannedLectures() != null) {
                        plannedSum += unit.getPlannedLectures();
                        hasPlanned = true;
                    }
                }
            }
            if (hasPlanned) {
                totalLecturesPlanned = plannedSum;
            }
        } else {
            syllabusOverview = "Curriculum units and syllabus outlines have not been published for this course offering yet.";
        }

        return new StudentCourseDetailResponse(
                courseOfferingId,
                course.getCode(),
                course.getName(),
                termName,
                teacherName,
                department,
                course.getCredits(),
                conducted,
                totalLecturesPlanned,
                syllabusOverview,
                unitResponses
        );
    }

    private StudentProfile resolveStudent(Long userId) {
        return studentProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new AccessDeniedException("Authenticated user is not registered as a student"));
    }

    private String resolveTermName(AcademicTerm term) {
        if (term == null) return "Academic Term";
        StringBuilder sb = new StringBuilder();
        if (term.getProgram() != null && term.getProgram().getCode() != null) {
            sb.append(term.getProgram().getCode()).append(" ");
        }
        if (term.getSemester() != null && term.getSemester().getSemesterNumber() != null) {
            sb.append("Semester ").append(term.getSemester().getSemesterNumber());
        }
        if (sb.length() == 0 && term.getAcademicYear() != null) {
            sb.append(term.getAcademicYear().getName());
        }
        return sb.length() > 0 ? sb.toString() : "Academic Term";
    }

    private String resolveTeacherName(Long courseOfferingId) {
        return courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(courseOfferingId)
                .map(ct -> formatTeacherName(ct.getTeacherProfile()))
                .orElseGet(() -> {
                    List<CourseTeacher> list = courseTeacherRepository.findByCourseOfferingId(courseOfferingId);
                    if (!list.isEmpty() && list.get(0).getTeacherProfile() != null) {
                        return formatTeacherName(list.get(0).getTeacherProfile());
                    }
                    return "Faculty Member";
                });
    }

    private String formatTeacherName(TeacherProfile tp) {
        if (tp == null) return "Faculty Member";
        String first = tp.getFirstName() != null ? tp.getFirstName() : "";
        String last = tp.getLastName() != null ? tp.getLastName() : "";
        String full = (first + " " + last).trim();
        return full.isEmpty() ? "Faculty Member" : full;
    }
}
