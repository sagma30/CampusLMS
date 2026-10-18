package com.campuslms.service;

import com.campuslms.dto.admin.*;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class AdminAcademicStructureService {

    private final ProgramRepository programRepository;
    private final AcademicYearRepository academicYearRepository;
    private final SemesterRepository semesterRepository;
    private final AcademicTermRepository academicTermRepository;
    private final CourseRepository courseRepository;
    private final DepartmentRepository departmentRepository;
    private final CourseOfferingRepository courseOfferingRepository;
    private final StudentProfileRepository studentProfileRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final LectureSessionRepository lectureSessionRepository;
    private final CourseTeacherRepository courseTeacherRepository;
    private final TeacherProfileRepository teacherProfileRepository;
    private final TimetableEntryRepository timetableEntryRepository;
    private final AttendanceRecordRepository attendanceRecordRepository;
    private final AssignmentSubmissionRepository assignmentSubmissionRepository;
    private final AssignmentSubmissionHistoryRepository assignmentSubmissionHistoryRepository;

    public AdminAcademicStructureService(
            ProgramRepository programRepository,
            AcademicYearRepository academicYearRepository,
            SemesterRepository semesterRepository,
            AcademicTermRepository academicTermRepository,
            CourseRepository courseRepository,
            DepartmentRepository departmentRepository,
            CourseOfferingRepository courseOfferingRepository,
            StudentProfileRepository studentProfileRepository,
            EnrollmentRepository enrollmentRepository,
            LectureSessionRepository lectureSessionRepository,
            CourseTeacherRepository courseTeacherRepository,
            TeacherProfileRepository teacherProfileRepository,
            TimetableEntryRepository timetableEntryRepository,
            AttendanceRecordRepository attendanceRecordRepository,
            AssignmentSubmissionRepository assignmentSubmissionRepository,
            AssignmentSubmissionHistoryRepository assignmentSubmissionHistoryRepository
    ) {
        this.programRepository = programRepository;
        this.academicYearRepository = academicYearRepository;
        this.semesterRepository = semesterRepository;
        this.academicTermRepository = academicTermRepository;
        this.courseRepository = courseRepository;
        this.departmentRepository = departmentRepository;
        this.courseOfferingRepository = courseOfferingRepository;
        this.studentProfileRepository = studentProfileRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.lectureSessionRepository = lectureSessionRepository;
        this.courseTeacherRepository = courseTeacherRepository;
        this.teacherProfileRepository = teacherProfileRepository;
        this.timetableEntryRepository = timetableEntryRepository;
        this.attendanceRecordRepository = attendanceRecordRepository;
        this.assignmentSubmissionRepository = assignmentSubmissionRepository;
        this.assignmentSubmissionHistoryRepository = assignmentSubmissionHistoryRepository;
    }

    public List<DepartmentResponse> getAllDepartments() {
        return departmentRepository.findAll().stream()
                .map(this::mapToDepartmentResponse)
                .sorted(Comparator.comparing(DepartmentResponse::getCode))
                .collect(Collectors.toList());
    }

    @Transactional
    public DepartmentResponse assignDepartmentHead(Long departmentId, Long teacherProfileId) {
        Department department = departmentRepository.findById(departmentId)
                .orElseThrow(() -> new IllegalArgumentException("Department not found with ID: " + departmentId));

        if (teacherProfileId == null) {
            department.setHeadTeacher(null);
            department.setUpdatedAt(Instant.now());
            Department saved = departmentRepository.save(department);
            return mapToDepartmentResponse(saved);
        }

        TeacherProfile teacher = teacherProfileRepository.findById(teacherProfileId)
                .orElseThrow(() -> new IllegalArgumentException("Teacher profile not found with ID: " + teacherProfileId));

        if (!teacher.getDepartment().getId().equals(department.getId())) {
            throw new IllegalArgumentException(String.format(
                    "Teacher '%s %s' (%s) belongs to department '%s' and cannot be designated as head of department '%s'",
                    teacher.getFirstName(), teacher.getLastName(), teacher.getEmployeeId(),
                    teacher.getDepartment().getCode(), department.getCode()
            ));
        }

        department.setHeadTeacher(teacher);
        department.setUpdatedAt(Instant.now());
        Department saved = departmentRepository.save(department);
        return mapToDepartmentResponse(saved);
    }

    private DepartmentResponse mapToDepartmentResponse(Department d) {
        Long headId = d.getHeadTeacher() != null ? d.getHeadTeacher().getId() : null;
        String headName = d.getHeadTeacher() != null ? d.getHeadTeacher().getFirstName() + " " + d.getHeadTeacher().getLastName() : null;
        String headEmpId = d.getHeadTeacher() != null ? d.getHeadTeacher().getEmployeeId() : null;
        return new DepartmentResponse(d.getId(), d.getCode(), d.getName(), headId, headName, headEmpId);
    }

    public List<ProgramResponse> getAllPrograms() {
        return programRepository.findAllWithDepartment().stream()
                .map(this::mapToProgramResponse)
                .collect(Collectors.toList());
    }

    public List<AcademicYearResponse> getAllAcademicYears() {
        return academicYearRepository.findAllByOrderByStartDateDesc().stream()
                .map(this::mapToAcademicYearResponse)
                .collect(Collectors.toList());
    }

    public List<AcademicTermResponse> getAllAcademicTerms() {
        return academicTermRepository.findAllWithDetails().stream()
                .map(this::mapToAcademicTermResponse)
                .collect(Collectors.toList());
    }

    public List<CourseResponse> getAllCourses() {
        return courseRepository.findAllWithDetails().stream()
                .map(this::mapToCourseResponse)
                .collect(Collectors.toList());
    }

    public List<CourseOfferingResponse> getCourseOfferings(Long termId, Long courseId) {
        List<CourseOffering> offerings;
        if (termId != null && courseId != null) {
            offerings = courseOfferingRepository.findWithDetailsByCourseIdAndAcademicTermId(courseId, termId)
                    .map(List::of)
                    .orElse(List.of());
        } else if (termId != null) {
            offerings = courseOfferingRepository.findWithDetailsByAcademicTermId(termId);
        } else if (courseId != null) {
            offerings = courseOfferingRepository.findWithDetailsByCourseId(courseId);
        } else {
            offerings = courseOfferingRepository.findAllWithDetails();
        }

        return offerings.stream()
                .map(this::mapToCourseOfferingResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public ProgramResponse createProgram(CreateProgramRequest request) {
        String trimmedCode = request.getCode().trim().toUpperCase();
        if (programRepository.existsByCodeIgnoreCase(trimmedCode)) {
            throw new IllegalArgumentException("Program code '" + trimmedCode + "' already exists");
        }

        Department department = departmentRepository.findById(request.getDepartmentId())
                .orElseThrow(() -> new IllegalArgumentException("Department not found with ID: " + request.getDepartmentId()));

        if (request.getTotalSemesters() < 1 || request.getTotalSemesters() > 12) {
            throw new IllegalArgumentException("Total semesters must be between 1 and 12");
        }

        Program program = new Program();
        program.setCode(trimmedCode);
        program.setName(request.getName().trim());
        program.setDepartment(department);
        program.setDegreeType(request.getDegreeType().trim().toUpperCase());
        program.setTotalSemesters(request.getTotalSemesters());
        program.setCreatedAt(Instant.now());
        program.setUpdatedAt(Instant.now());

        Program saved = programRepository.save(program);
        return mapToProgramResponse(saved);
    }

    @Transactional
    public ProgramResponse updateProgram(Long id, UpdateProgramRequest request) {
        Program program = programRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Program not found with ID: " + id));

        Department department = departmentRepository.findById(request.getDepartmentId())
                .orElseThrow(() -> new IllegalArgumentException("Department not found with ID: " + request.getDepartmentId()));

        if (request.getTotalSemesters() < 1 || request.getTotalSemesters() > 12) {
            throw new IllegalArgumentException("Total semesters must be between 1 and 12");
        }

        // Validate that totalSemesters is not less than the highest semester among existing terms
        List<AcademicTerm> existingTerms = academicTermRepository.findAll().stream()
                .filter(t -> t.getProgram().getId().equals(id))
                .collect(Collectors.toList());
        int maxTermSemester = existingTerms.stream()
                .mapToInt(t -> t.getSemester().getSemesterNumber())
                .max()
                .orElse(0);
        if (request.getTotalSemesters() < maxTermSemester) {
            throw new IllegalArgumentException("Cannot reduce total semesters to " + request.getTotalSemesters() +
                    " because existing academic terms use semester " + maxTermSemester);
        }

        program.setName(request.getName().trim());
        program.setDepartment(department);
        program.setDegreeType(request.getDegreeType().trim().toUpperCase());
        program.setTotalSemesters(request.getTotalSemesters());
        program.setUpdatedAt(Instant.now());

        Program saved = programRepository.save(program);
        return mapToProgramResponse(saved);
    }

    @Transactional
    public void deleteProgram(Long id) {
        Program program = programRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Program not found with ID: " + id));

        if (studentProfileRepository.existsByProgramId(id)) {
            throw new IllegalArgumentException("Cannot delete program '" + program.getCode() + "' because students are enrolled in it");
        }
        if (courseRepository.existsByProgramId(id)) {
            throw new IllegalArgumentException("Cannot delete program '" + program.getCode() + "' because courses are registered under it");
        }
        if (academicTermRepository.existsByProgramId(id)) {
            throw new IllegalArgumentException("Cannot delete program '" + program.getCode() + "' because academic terms exist for it");
        }

        programRepository.delete(program);
    }

    @Transactional
    public AcademicYearResponse createAcademicYear(CreateAcademicYearRequest request) {
        if (!request.getStartDate().isBefore(request.getEndDate())) {
            throw new IllegalArgumentException("Academic year start date must be before end date");
        }

        String trimmedName = request.getName().trim();
        if (academicYearRepository.existsByNameIgnoreCase(trimmedName)) {
            throw new IllegalArgumentException("Academic year '" + trimmedName + "' already exists");
        }

        boolean isCurrent = Boolean.TRUE.equals(request.getIsCurrent());
        if (isCurrent) {
            academicYearRepository.clearAllCurrentYears();
        }

        AcademicYear year = new AcademicYear();
        year.setName(trimmedName);
        year.setStartDate(request.getStartDate());
        year.setEndDate(request.getEndDate());
        year.setIsCurrent(isCurrent);
        year.setCreatedAt(Instant.now());

        AcademicYear saved = academicYearRepository.save(year);
        return mapToAcademicYearResponse(saved);
    }

    @Transactional
    public AcademicYearResponse setCurrentAcademicYear(Long id) {
        AcademicYear year = academicYearRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Academic year not found with ID: " + id));

        academicYearRepository.clearOtherCurrentYears(id);
        year.setIsCurrent(true);
        AcademicYear saved = academicYearRepository.save(year);
        return mapToAcademicYearResponse(saved);
    }

    @Transactional
    public AcademicTermResponse createAcademicTerm(CreateAcademicTermRequest request) {
        if (!request.getStartDate().isBefore(request.getEndDate())) {
            throw new IllegalArgumentException("Academic term start date must be before end date");
        }

        Program program = programRepository.findById(request.getProgramId())
                .orElseThrow(() -> new IllegalArgumentException("Program not found with ID: " + request.getProgramId()));

        AcademicYear academicYear = academicYearRepository.findById(request.getAcademicYearId())
                .orElseThrow(() -> new IllegalArgumentException("Academic year not found with ID: " + request.getAcademicYearId()));

        Semester semester = semesterRepository.findBySemesterNumber(request.getSemesterNumber())
                .orElseThrow(() -> new IllegalArgumentException("Semester number " + request.getSemesterNumber() + " not found"));

        if (request.getSemesterNumber() < 1 || request.getSemesterNumber() > program.getTotalSemesters()) {
            throw new IllegalArgumentException("Semester " + request.getSemesterNumber() +
                    " exceeds total semesters (" + program.getTotalSemesters() + ") for program " + program.getCode());
        }

        if (academicTermRepository.existsByProgramAndAcademicYearAndSemester(program, academicYear, semester)) {
            throw new IllegalArgumentException("Academic term already exists for program " + program.getCode() +
                    ", academic year " + academicYear.getName() + ", and semester " + semester.getSemesterNumber());
        }

        AcademicTerm term = new AcademicTerm();
        term.setProgram(program);
        term.setAcademicYear(academicYear);
        term.setSemester(semester);
        term.setStartDate(request.getStartDate());
        term.setEndDate(request.getEndDate());
        term.setIsActive(request.getIsActive() != null ? request.getIsActive() : true);
        term.setCreatedAt(Instant.now());
        term.setUpdatedAt(Instant.now());

        AcademicTerm saved = academicTermRepository.save(term);
        return mapToAcademicTermResponse(saved);
    }

    @Transactional
    public AcademicTermResponse updateTermStatus(Long id, boolean isActive) {
        AcademicTerm term = academicTermRepository.findWithDetailsById(id)
                .orElseGet(() -> academicTermRepository.findById(id)
                        .orElseThrow(() -> new IllegalArgumentException("Academic term not found with ID: " + id)));

        term.setIsActive(isActive);
        term.setUpdatedAt(Instant.now());
        AcademicTerm saved = academicTermRepository.save(term);
        return mapToAcademicTermResponse(saved);
    }

    @Transactional
    public CourseResponse createCourse(CreateCourseRequest request) {
        String trimmedCode = request.getCode().trim().toUpperCase();
        if (courseRepository.existsByCodeIgnoreCase(trimmedCode)) {
            throw new IllegalArgumentException("Course code '" + trimmedCode + "' already exists");
        }

        Department department = departmentRepository.findById(request.getDepartmentId())
                .orElseThrow(() -> new IllegalArgumentException("Department not found with ID: " + request.getDepartmentId()));

        Program program = programRepository.findById(request.getProgramId())
                .orElseThrow(() -> new IllegalArgumentException("Program not found with ID: " + request.getProgramId()));

        String courseType = request.getCourseType().trim().toUpperCase();
        if (!courseType.equals("THEORY") && !courseType.equals("PRACTICAL")) {
            throw new IllegalArgumentException("Course type must be THEORY or PRACTICAL");
        }

        if (request.getCredits() < 0) {
            throw new IllegalArgumentException("Credits must be greater than or equal to 0");
        }

        Course course = new Course();
        course.setCode(trimmedCode);
        course.setName(request.getName().trim());
        course.setDepartment(department);
        course.setProgram(program);
        course.setCourseType(courseType);
        course.setCredits(request.getCredits());
        course.setCreatedAt(Instant.now());
        course.setUpdatedAt(Instant.now());

        Course saved = courseRepository.save(course);
        return mapToCourseResponse(saved);
    }

    @Transactional
    public CourseResponse updateCourse(Long id, UpdateCourseRequest request) {
        Course course = courseRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Course not found with ID: " + id));

        Department department = departmentRepository.findById(request.getDepartmentId())
                .orElseThrow(() -> new IllegalArgumentException("Department not found with ID: " + request.getDepartmentId()));

        Program program = programRepository.findById(request.getProgramId())
                .orElseThrow(() -> new IllegalArgumentException("Program not found with ID: " + request.getProgramId()));

        String courseType = request.getCourseType().trim().toUpperCase();
        if (!courseType.equals("THEORY") && !courseType.equals("PRACTICAL")) {
            throw new IllegalArgumentException("Course type must be THEORY or PRACTICAL");
        }

        if (request.getCredits() < 0) {
            throw new IllegalArgumentException("Credits must be greater than or equal to 0");
        }

        // If program is changing, verify existing course offerings match new program
        if (!course.getProgram().getId().equals(program.getId())) {
            List<CourseOffering> offerings = courseOfferingRepository.findByCourseId(id);
            boolean mismatch = offerings.stream()
                    .anyMatch(co -> !co.getAcademicTerm().getProgram().getId().equals(program.getId()));
            if (mismatch) {
                throw new IllegalArgumentException("Cannot change program for course '" + course.getCode() +
                        "' because existing course offerings are linked to terms of a different program");
            }
        }

        course.setName(request.getName().trim());
        course.setDepartment(department);
        course.setProgram(program);
        course.setCourseType(courseType);
        course.setCredits(request.getCredits());
        course.setUpdatedAt(Instant.now());

        Course saved = courseRepository.save(course);
        return mapToCourseResponse(saved);
    }

    @Transactional
    public void deleteCourse(Long id) {
        Course course = courseRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Course not found with ID: " + id));

        if (courseOfferingRepository.existsByCourseId(id)) {
            throw new IllegalArgumentException("Cannot delete course '" + course.getCode() + "' because course offerings exist for it");
        }

        courseRepository.delete(course);
    }

    @Transactional
    public CourseOfferingResponse createCourseOffering(CreateCourseOfferingRequest request) {
        Course course = courseRepository.findById(request.getCourseId())
                .orElseThrow(() -> new IllegalArgumentException("Course not found with ID: " + request.getCourseId()));

        AcademicTerm term = academicTermRepository.findWithDetailsById(request.getAcademicTermId())
                .orElseGet(() -> academicTermRepository.findById(request.getAcademicTermId())
                        .orElseThrow(() -> new IllegalArgumentException("Academic term not found with ID: " + request.getAcademicTermId())));

        // Rule: Course program must match academic term program!
        if (!course.getProgram().getId().equals(term.getProgram().getId())) {
            throw new IllegalArgumentException("Course program (" + course.getProgram().getCode() +
                    ") does not match academic term program (" + term.getProgram().getCode() + ")");
        }

        // Rule: Reject inactive academic terms!
        if (!Boolean.TRUE.equals(term.getIsActive())) {
            throw new IllegalArgumentException("Cannot create course offering for inactive academic term (ID: " + term.getId() + ")");
        }

        // Rule: Prevent duplicate offerings
        if (courseOfferingRepository.existsByCourseIdAndAcademicTermId(course.getId(), term.getId())) {
            throw new IllegalArgumentException("Course offering already exists for course " + course.getCode() +
                    " in academic term " + term.getId());
        }

        CourseOffering offering = new CourseOffering();
        offering.setCourse(course);
        offering.setAcademicTerm(term);
        offering.setCreatedAt(Instant.now());

        CourseOffering saved = courseOfferingRepository.save(offering);
        return mapToCourseOfferingResponse(saved);
    }

    @Transactional
    public void deleteCourseOffering(Long id) {
        CourseOffering offering = courseOfferingRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Course offering not found with ID: " + id));

        if (enrollmentRepository.existsByCourseOfferingId(id)) {
            throw new IllegalArgumentException("Cannot delete course offering because students are actively enrolled in it");
        }
        if (lectureSessionRepository.existsByCourseOfferingId(id)) {
            throw new IllegalArgumentException("Cannot delete course offering because lecture sessions exist for it");
        }
        if (courseTeacherRepository.existsByCourseOfferingId(id)) {
            throw new IllegalArgumentException("Cannot delete course offering because teachers are assigned to it");
        }

        courseOfferingRepository.delete(offering);
    }

    public List<CourseTeacherResponse> getTeachersForOffering(Long offeringId) {
        if (!courseOfferingRepository.existsById(offeringId)) {
            throw new IllegalArgumentException("Course offering not found with ID: " + offeringId);
        }
        return courseTeacherRepository.findWithDetailsByCourseOfferingId(offeringId).stream()
                .map(this::mapToCourseTeacherResponse)
                .collect(Collectors.toList());
    }

    public List<CourseTeacherResponse> getOfferingsForTeacher(Long teacherProfileId) {
        if (!teacherProfileRepository.existsById(teacherProfileId)) {
            throw new IllegalArgumentException("Teacher profile not found with ID: " + teacherProfileId);
        }
        return courseTeacherRepository.findWithDetailsByTeacherProfileId(teacherProfileId).stream()
                .map(this::mapToCourseTeacherResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public CourseTeacherResponse assignTeacherToOffering(Long offeringId, AssignTeacherRequest request) {
        CourseOffering offering = courseOfferingRepository.findById(offeringId)
                .orElseThrow(() -> new IllegalArgumentException("Course offering not found with ID: " + offeringId));

        if (!Boolean.TRUE.equals(offering.getAcademicTerm().getIsActive())) {
            throw new IllegalArgumentException("Cannot assign teacher to course offering in an inactive academic term (ID: "
                    + offering.getAcademicTerm().getId() + ")");
        }

        TeacherProfile teacher = teacherProfileRepository.findById(request.getTeacherProfileId())
                .orElseThrow(() -> new IllegalArgumentException("Teacher profile not found with ID: " + request.getTeacherProfileId()));

        if (teacher.getUser() == null || !Boolean.TRUE.equals(teacher.getUser().getIsActive())) {
            throw new IllegalArgumentException("Cannot assign inactive teacher '" + teacher.getFirstName() + " " + teacher.getLastName()
                    + "' (Employee ID: " + teacher.getEmployeeId() + ") to course offering");
        }

        if (courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(offeringId, teacher.getId())) {
            throw new IllegalArgumentException("Teacher '" + teacher.getFirstName() + " " + teacher.getLastName()
                    + "' is already assigned to this course offering");
        }

        boolean isPrimary = Boolean.TRUE.equals(request.getIsPrimary());
        if (isPrimary) {
            courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(offeringId).ifPresent(prevPrimary -> {
                prevPrimary.setIsPrimary(false);
                courseTeacherRepository.save(prevPrimary);
            });
        }

        CourseTeacher ct = new CourseTeacher();
        ct.setCourseOffering(offering);
        ct.setTeacherProfile(teacher);
        ct.setIsPrimary(isPrimary);
        ct.setAssignedAt(Instant.now());

        CourseTeacher saved = courseTeacherRepository.save(ct);
        return mapToCourseTeacherResponse(saved);
    }

    @Transactional
    public void removeTeacherFromOffering(Long offeringId, Long teacherProfileId) {
        if (!courseOfferingRepository.existsById(offeringId)) {
            throw new IllegalArgumentException("Course offering not found with ID: " + offeringId);
        }

        if (!teacherProfileRepository.existsById(teacherProfileId)) {
            throw new IllegalArgumentException("Teacher profile not found with ID: " + teacherProfileId);
        }

        CourseTeacher ct = courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(offeringId, teacherProfileId)
                .orElseThrow(() -> new IllegalArgumentException("Teacher assignment not found for course offering ID "
                        + offeringId + " and teacher profile ID " + teacherProfileId));

        // Historical safety checks
        if (lectureSessionRepository.existsByCourseOfferingIdAndTeacherProfileId(offeringId, teacherProfileId)) {
            throw new IllegalArgumentException("Cannot remove teacher assignment: Teacher has conducted lecture sessions and recorded attendance for this course offering");
        }

        if (attendanceRecordRepository.existsByCourseOfferingIdAndMarkedByTeacherId(offeringId, teacherProfileId)) {
            throw new IllegalArgumentException("Cannot remove teacher assignment: Teacher has marked attendance records for this course offering");
        }

        if (timetableEntryRepository.existsByCourseOfferingIdAndTeacherProfileId(offeringId, teacherProfileId)) {
            throw new IllegalArgumentException("Cannot remove teacher assignment: Teacher has scheduled timetable entries for this course offering");
        }

        courseTeacherRepository.delete(ct);
    }

    @Transactional
    public CourseTeacherResponse replaceTeacherInOffering(Long offeringId, Long currentTeacherProfileId, ReplaceTeacherRequest request) {
        CourseOffering offering = courseOfferingRepository.findById(offeringId)
                .orElseThrow(() -> new IllegalArgumentException("Course offering not found with ID: " + offeringId));

        if (!Boolean.TRUE.equals(offering.getAcademicTerm().getIsActive())) {
            throw new IllegalArgumentException("Cannot replace teacher for course offering in an inactive academic term");
        }

        CourseTeacher currentCt = courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(offeringId, currentTeacherProfileId)
                .orElseThrow(() -> new IllegalArgumentException("Current teacher assignment not found for course offering ID "
                        + offeringId + " and teacher profile ID " + currentTeacherProfileId));

        // Historical safety checks on current teacher
        if (lectureSessionRepository.existsByCourseOfferingIdAndTeacherProfileId(offeringId, currentTeacherProfileId)) {
            throw new IllegalArgumentException("Cannot replace teacher assignment: Current teacher has conducted lecture sessions and recorded attendance for this course offering. Co-assign the new teacher instead");
        }

        if (attendanceRecordRepository.existsByCourseOfferingIdAndMarkedByTeacherId(offeringId, currentTeacherProfileId)) {
            throw new IllegalArgumentException("Cannot replace teacher assignment: Current teacher has marked attendance records for this course offering. Co-assign the new teacher instead");
        }

        if (timetableEntryRepository.existsByCourseOfferingIdAndTeacherProfileId(offeringId, currentTeacherProfileId)) {
            throw new IllegalArgumentException("Cannot replace teacher assignment: Current teacher has scheduled timetable entries for this course offering");
        }

        if (currentTeacherProfileId.equals(request.getNewTeacherProfileId())) {
            throw new IllegalArgumentException("New teacher cannot be the same as the current teacher");
        }

        TeacherProfile newTeacher = teacherProfileRepository.findById(request.getNewTeacherProfileId())
                .orElseThrow(() -> new IllegalArgumentException("New teacher profile not found with ID: " + request.getNewTeacherProfileId()));

        if (newTeacher.getUser() == null || !Boolean.TRUE.equals(newTeacher.getUser().getIsActive())) {
            throw new IllegalArgumentException("Cannot assign inactive teacher '" + newTeacher.getFirstName() + " " + newTeacher.getLastName()
                    + "' (Employee ID: " + newTeacher.getEmployeeId() + ") to course offering");
        }

        if (courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(offeringId, newTeacher.getId())) {
            throw new IllegalArgumentException("New teacher '" + newTeacher.getFirstName() + " " + newTeacher.getLastName()
                    + "' is already assigned to this course offering");
        }

        boolean isPrimary = request.getIsPrimary() != null ? request.getIsPrimary() : Boolean.TRUE.equals(currentCt.getIsPrimary());
        if (isPrimary) {
            courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(offeringId).ifPresent(prevPrimary -> {
                if (!prevPrimary.getId().equals(currentCt.getId())) {
                    prevPrimary.setIsPrimary(false);
                    courseTeacherRepository.save(prevPrimary);
                }
            });
        }

        currentCt.setTeacherProfile(newTeacher);
        currentCt.setIsPrimary(isPrimary);
        currentCt.setAssignedAt(Instant.now());

        CourseTeacher saved = courseTeacherRepository.save(currentCt);
        return mapToCourseTeacherResponse(saved);
    }

    @Transactional
    public CourseTeacherResponse updateTeacherPrimaryStatus(Long offeringId, Long teacherProfileId, boolean isPrimary) {
        if (!courseOfferingRepository.existsById(offeringId)) {
            throw new IllegalArgumentException("Course offering not found with ID: " + offeringId);
        }

        CourseTeacher ct = courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(offeringId, teacherProfileId)
                .orElseThrow(() -> new IllegalArgumentException("Teacher assignment not found for course offering ID "
                        + offeringId + " and teacher profile ID " + teacherProfileId));

        if (isPrimary) {
            courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(offeringId).ifPresent(prevPrimary -> {
                if (!prevPrimary.getId().equals(ct.getId())) {
                    prevPrimary.setIsPrimary(false);
                    courseTeacherRepository.save(prevPrimary);
                }
            });
        }

        ct.setIsPrimary(isPrimary);
        CourseTeacher saved = courseTeacherRepository.save(ct);
        return mapToCourseTeacherResponse(saved);
    }

    private AcademicYearResponse mapToAcademicYearResponse(AcademicYear year) {
        return new AcademicYearResponse(
                year.getId(),
                year.getName(),
                year.getStartDate(),
                year.getEndDate(),
                year.getIsCurrent(),
                year.getCreatedAt()
        );
    }

    private ProgramResponse mapToProgramResponse(Program program) {
        Department dept = program.getDepartment();
        return new ProgramResponse(
                program.getId(),
                program.getCode(),
                program.getName(),
                program.getDegreeType(),
                dept != null ? dept.getId() : null,
                dept != null ? dept.getCode() : null,
                dept != null ? dept.getName() : null,
                program.getTotalSemesters(),
                program.getCreatedAt()
        );
    }

    private AcademicTermResponse mapToAcademicTermResponse(AcademicTerm term) {
        Program program = term.getProgram();
        return new AcademicTermResponse(
                term.getId(),
                program != null ? program.getId() : null,
                program != null ? program.getCode() : null,
                program != null ? program.getName() : null,
                term.getAcademicYear() != null ? term.getAcademicYear().getId() : null,
                term.getAcademicYear() != null ? term.getAcademicYear().getName() : null,
                term.getAcademicYear() != null ? term.getAcademicYear().getIsCurrent() : null,
                term.getSemester() != null ? term.getSemester().getId() : null,
                term.getSemester() != null ? term.getSemester().getSemesterNumber() : null,
                term.getSemester() != null ? term.getSemester().getTermType() : null,
                term.getStartDate(),
                term.getEndDate(),
                term.getIsActive(),
                term.getCreatedAt()
        );
    }

    private CourseResponse mapToCourseResponse(Course course) {
        Department dept = course.getDepartment();
        Program prog = course.getProgram();
        return new CourseResponse(
                course.getId(),
                course.getCode(),
                course.getName(),
                dept != null ? dept.getId() : null,
                dept != null ? dept.getCode() : null,
                dept != null ? dept.getName() : null,
                prog != null ? prog.getId() : null,
                prog != null ? prog.getCode() : null,
                prog != null ? prog.getName() : null,
                course.getCourseType(),
                course.getCredits(),
                course.getCreatedAt()
        );
    }

    private CourseOfferingResponse mapToCourseOfferingResponse(CourseOffering offering) {
        Course c = offering.getCourse();
        AcademicTerm t = offering.getAcademicTerm();
        Program p = c != null ? c.getProgram() : null;
        AcademicYear y = t != null ? t.getAcademicYear() : null;
        Semester s = t != null ? t.getSemester() : null;

        CourseOfferingResponse resp = new CourseOfferingResponse(
                offering.getId(),
                c != null ? c.getId() : null,
                c != null ? c.getCode() : "",
                c != null ? c.getName() : "",
                c != null ? c.getCourseType() : "",
                c != null ? c.getCredits() : 0,
                p != null ? p.getId() : null,
                p != null ? p.getCode() : null,
                p != null ? p.getName() : null,
                t != null ? t.getId() : null,
                y != null ? y.getName() : "",
                s != null ? s.getSemesterNumber() : null,
                s != null ? s.getTermType() : null,
                t != null ? t.getIsActive() : false,
                t != null ? t.getStartDate() : null,
                t != null ? t.getEndDate() : null,
                offering.getCreatedAt()
        );

        List<CourseTeacherResponse> teachers = courseTeacherRepository.findWithDetailsByCourseOfferingId(offering.getId()).stream()
                .map(this::mapToCourseTeacherResponse)
                .collect(Collectors.toList());
        resp.setAssignedTeachers(teachers);

        long enrolledCount = enrollmentRepository.countByCourseOfferingIdAndStatus(offering.getId(), "ACTIVE");
        resp.setEnrolledCount((int) enrolledCount);

        if (offering.getCurriculum() != null) {
            resp.setCurriculumId(offering.getCurriculum().getId());
            resp.setCurriculumTitle(offering.getCurriculum().getTitle());
        }

        return resp;
    }

    public List<EnrollmentResponse> getEnrollmentsForOffering(Long offeringId) {
        if (!courseOfferingRepository.existsById(offeringId)) {
            throw new IllegalArgumentException("Course offering not found with ID: " + offeringId);
        }
        return enrollmentRepository.findByCourseOfferingId(offeringId).stream()
                .map(this::mapToEnrollmentResponse)
                .collect(Collectors.toList());
    }

    public List<EnrollmentResponse> getEnrollmentsForStudent(Long studentProfileId) {
        if (!studentProfileRepository.existsById(studentProfileId)) {
            throw new IllegalArgumentException("Student profile not found with ID: " + studentProfileId);
        }
        return enrollmentRepository.findByStudentProfileId(studentProfileId).stream()
                .map(this::mapToEnrollmentResponse)
                .collect(Collectors.toList());
    }

    public List<EnrollmentResponse> getEnrollments(Long offeringId, Long studentProfileId) {
        if (offeringId != null && studentProfileId != null) {
            return enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(studentProfileId, offeringId)
                    .map(this::mapToEnrollmentResponse)
                    .map(List::of)
                    .orElse(List.of());
        } else if (offeringId != null) {
            return getEnrollmentsForOffering(offeringId);
        } else if (studentProfileId != null) {
            return getEnrollmentsForStudent(studentProfileId);
        } else {
            return enrollmentRepository.findAll().stream()
                    .map(this::mapToEnrollmentResponse)
                    .collect(Collectors.toList());
        }
    }

    @Transactional
    public EnrollmentResponse enrollStudent(Long offeringId, EnrollStudentRequest request) {
        Long targetOfferingId = offeringId != null ? offeringId : request.getCourseOfferingId();
        if (targetOfferingId == null) {
            throw new IllegalArgumentException("Course offering ID must be provided");
        }
        if (request.getStudentProfileId() == null) {
            throw new IllegalArgumentException("Student profile ID must be provided");
        }

        CourseOffering offering = courseOfferingRepository.findById(targetOfferingId)
                .orElseThrow(() -> new IllegalArgumentException("Course offering not found with ID: " + targetOfferingId));

        StudentProfile student = studentProfileRepository.findById(request.getStudentProfileId())
                .orElseThrow(() -> new IllegalArgumentException("Student profile not found with ID: " + request.getStudentProfileId()));

        // 1. Validate student account active status
        if (student.getUser() != null && !Boolean.TRUE.equals(student.getUser().getIsActive())) {
            throw new IllegalArgumentException("Cannot enroll inactive student account: " + student.getStudentId());
        }

        // 2. Validate course offering academic term active status
        if (!Boolean.TRUE.equals(offering.getAcademicTerm().getIsActive())) {
            throw new IllegalArgumentException("Cannot enroll student: Course offering academic term is inactive");
        }

        // 3. Validate student program compatibility
        if (student.getProgram() == null || offering.getCourse().getProgram() == null ||
                !student.getProgram().getId().equals(offering.getCourse().getProgram().getId())) {
            String studentProg = student.getProgram() != null ? student.getProgram().getCode() : "N/A";
            String courseProg = offering.getCourse().getProgram() != null ? offering.getCourse().getProgram().getCode() : "N/A";
            throw new IllegalArgumentException("Enrollment rejected: Student program (" + studentProg +
                    ") does not match course program (" + courseProg + ")");
        }

        // 4. Validate student academic term compatibility
        if (student.getCurrentTerm() == null || offering.getAcademicTerm() == null ||
                !student.getCurrentTerm().getId().equals(offering.getAcademicTerm().getId())) {
            throw new IllegalArgumentException("Enrollment rejected: Student current academic term does not match course offering academic term");
        }

        // 5. Prevent duplicate enrollments
        java.util.Optional<Enrollment> existingOpt = enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(
                student.getId(), offering.getId());
        if (existingOpt.isPresent()) {
            Enrollment existing = existingOpt.get();
            if ("ACTIVE".equalsIgnoreCase(existing.getStatus())) {
                throw new IllegalArgumentException("Student is already enrolled in this course offering");
            } else {
                existing.setStatus("ACTIVE");
                existing.setEnrolledAt(Instant.now());
                Enrollment reactivated = enrollmentRepository.save(existing);
                return mapToEnrollmentResponse(reactivated);
            }
        }

        Enrollment enrollment = new Enrollment();
        enrollment.setCourseOffering(offering);
        enrollment.setStudentProfile(student);
        enrollment.setStatus("ACTIVE");
        enrollment.setEnrolledAt(Instant.now());

        Enrollment saved = enrollmentRepository.save(enrollment);
        return mapToEnrollmentResponse(saved);
    }

    @Transactional
    public void removeEnrollment(Long offeringId, Long studentProfileId) {
        Enrollment enrollment = enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(studentProfileId, offeringId)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found for student " + studentProfileId + " in course offering " + offeringId));

        // 1. Guard against existing attendance records
        if (attendanceRecordRepository.existsByCourseOfferingIdAndStudentProfileId(offeringId, studentProfileId)) {
            throw new IllegalArgumentException("Enrollment cannot be removed because student has existing attendance records for this course offering. Academic history must be preserved.");
        }

        // 2. Guard against existing assignment submissions and history
        if (assignmentSubmissionRepository.existsByCourseOfferingIdAndStudentProfileId(offeringId, studentProfileId) ||
            assignmentSubmissionHistoryRepository.existsByCourseOfferingIdAndStudentProfileId(offeringId, studentProfileId)) {
            throw new IllegalArgumentException("Enrollment cannot be removed because student has existing assignment submissions for this course offering. Academic history must be preserved.");
        }

        enrollmentRepository.delete(enrollment);
    }

    @Transactional
    public void removeEnrollmentById(Long enrollmentId) {
        Enrollment enrollment = enrollmentRepository.findById(enrollmentId)
                .orElseThrow(() -> new IllegalArgumentException("Enrollment not found with ID: " + enrollmentId));
        removeEnrollment(enrollment.getCourseOffering().getId(), enrollment.getStudentProfile().getId());
    }

    private EnrollmentResponse mapToEnrollmentResponse(Enrollment e) {
        CourseOffering co = e.getCourseOffering();
        Course c = co != null ? co.getCourse() : null;
        AcademicTerm t = co != null ? co.getAcademicTerm() : null;
        AcademicYear y = t != null ? t.getAcademicYear() : null;
        Program p = c != null ? c.getProgram() : null;

        StudentProfile sp = e.getStudentProfile();
        User u = sp != null ? sp.getUser() : null;

        String fullName = "";
        if (sp != null) {
            String first = sp.getFirstName() != null ? sp.getFirstName() : "";
            String last = sp.getLastName() != null ? sp.getLastName() : "";
            fullName = (first + " " + last).trim();
        }

        String termName = "";
        if (t != null && t.getSemester() != null) {
            termName = "Semester " + t.getSemester().getSemesterNumber() + (y != null ? " (" + y.getName() + ")" : "");
        }

        return new EnrollmentResponse(
                e.getId(),
                co != null ? co.getId() : null,
                c != null ? c.getId() : null,
                c != null ? c.getCode() : "",
                c != null ? c.getName() : "",
                c != null ? c.getCredits() : null,
                t != null ? t.getId() : null,
                termName,
                y != null ? y.getName() : "",
                p != null ? p.getId() : null,
                p != null ? p.getCode() : "",
                p != null ? p.getName() : "",
                sp != null ? sp.getId() : null,
                sp != null ? sp.getStudentId() : "",
                sp != null ? sp.getFirstName() : "",
                sp != null ? sp.getLastName() : "",
                fullName,
                u != null ? u.getEmail() : "",
                sp != null ? sp.getDivision() : "",
                e.getStatus(),
                e.getEnrolledAt()
        );
    }

    private CourseTeacherResponse mapToCourseTeacherResponse(CourseTeacher ct) {
        CourseOffering co = ct.getCourseOffering();
        Course c = co != null ? co.getCourse() : null;
        TeacherProfile tp = ct.getTeacherProfile();
        User u = tp != null ? tp.getUser() : null;
        Department d = tp != null ? tp.getDepartment() : null;

        return new CourseTeacherResponse(
                ct.getId(),
                co != null ? co.getId() : null,
                c != null ? c.getCode() : "",
                c != null ? c.getName() : "",
                tp != null ? tp.getId() : null,
                tp != null ? tp.getEmployeeId() : "",
                tp != null ? tp.getFirstName() : "",
                tp != null ? tp.getLastName() : "",
                u != null ? u.getEmail() : "",
                d != null ? d.getCode() : "",
                d != null ? d.getName() : "",
                ct.getIsPrimary(),
                ct.getAssignedAt()
        );
    }
}
