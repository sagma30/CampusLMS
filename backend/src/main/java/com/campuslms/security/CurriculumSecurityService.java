package com.campuslms.security;

import com.campuslms.entity.Course;
import com.campuslms.entity.CourseCurriculum;
import com.campuslms.entity.Department;
import com.campuslms.entity.TeacherProfile;
import com.campuslms.entity.User;
import com.campuslms.repository.CourseCurriculumRepository;
import com.campuslms.repository.CourseRepository;
import com.campuslms.repository.DepartmentRepository;
import com.campuslms.repository.TeacherProfileRepository;
import com.campuslms.repository.UserRepository;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@org.springframework.context.annotation.Lazy
@Transactional(readOnly = true)
public class CurriculumSecurityService {

    private final UserRepository userRepository;
    private final TeacherProfileRepository teacherProfileRepository;
    private final DepartmentRepository departmentRepository;
    private final CourseRepository courseRepository;
    private final CourseCurriculumRepository curriculumRepository;

    public CurriculumSecurityService(
            UserRepository userRepository,
            TeacherProfileRepository teacherProfileRepository,
            DepartmentRepository departmentRepository,
            CourseRepository courseRepository,
            CourseCurriculumRepository curriculumRepository) {
        this.userRepository = userRepository;
        this.teacherProfileRepository = teacherProfileRepository;
        this.departmentRepository = departmentRepository;
        this.courseRepository = courseRepository;
        this.curriculumRepository = curriculumRepository;
    }

    public User getCurrentUser(Authentication auth) {
        if (auth == null || !auth.isAuthenticated() || auth.getName() == null) {
            throw new AccessDeniedException("Authentication required to access curriculum resources");
        }
        return userRepository.findByEmailIgnoreCase(auth.getName())
                .orElseThrow(() -> new AccessDeniedException("User account not found: " + auth.getName()));
    }

    public boolean isDepartmentCurriculumManager(Authentication auth, Long departmentId) {
        User user = getCurrentUser(auth);
        if (!Boolean.TRUE.equals(user.getIsActive())) {
            return false;
        }

        if ("ADMIN".equalsIgnoreCase(user.getRole().getCode())) {
            return true;
        }

        if ("TEACHER".equalsIgnoreCase(user.getRole().getCode())) {
            Department department = departmentRepository.findById(departmentId).orElse(null);
            if (department == null || department.getHeadTeacher() == null) {
                return false;
            }
            TeacherProfile teacherProfile = teacherProfileRepository.findByUserId(user.getId()).orElse(null);
            return teacherProfile != null && department.getHeadTeacher().getId().equals(teacherProfile.getId());
        }

        return false;
    }

    public boolean isCourseCurriculumManager(Authentication auth, Long courseId) {
        Course course = courseRepository.findById(courseId).orElse(null);
        if (course == null || course.getDepartment() == null) {
            return false;
        }
        return isDepartmentCurriculumManager(auth, course.getDepartment().getId());
    }

    public boolean isCurriculumManager(Authentication auth, Long curriculumId) {
        CourseCurriculum curriculum = curriculumRepository.findById(curriculumId).orElse(null);
        if (curriculum == null || curriculum.getCourse() == null) {
            return false;
        }
        return isCourseCurriculumManager(auth, curriculum.getCourse().getId());
    }

    public void assertCanManageDepartment(Authentication auth, Long departmentId) {
        if (!isDepartmentCurriculumManager(auth, departmentId)) {
            throw new AccessDeniedException("Access denied: Only administrators and the designated department head are authorized to manage curricula for this department.");
        }
    }

    public void assertCanManageCourse(Authentication auth, Long courseId) {
        if (!isCourseCurriculumManager(auth, courseId)) {
            throw new AccessDeniedException("Access denied: Only administrators and the designated department head are authorized to manage curricula for this course.");
        }
    }

    public void assertCanManageCurriculum(Authentication auth, Long curriculumId) {
        if (!isCurriculumManager(auth, curriculumId)) {
            throw new AccessDeniedException("Access denied: Only administrators and the designated department head are authorized to manage this curriculum.");
        }
    }
}
