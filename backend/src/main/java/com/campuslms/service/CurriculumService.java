package com.campuslms.service;

import com.campuslms.dto.admin.CourseOfferingResponse;
import com.campuslms.dto.curriculum.*;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.security.CurriculumSecurityService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

@Service
@org.springframework.context.annotation.Lazy
@Transactional
public class CurriculumService {

    private static final Logger log = LoggerFactory.getLogger(CurriculumService.class);

    private final CourseCurriculumRepository curriculumRepository;
    private final CurriculumUnitRepository unitRepository;
    private final CurriculumTopicRepository topicRepository;
    private final CourseRepository courseRepository;
    private final SemesterRepository semesterRepository;
    private final CourseOfferingRepository courseOfferingRepository;
    private final CurriculumSecurityService curriculumSecurityService;

    public CurriculumService(
            CourseCurriculumRepository curriculumRepository,
            CurriculumUnitRepository unitRepository,
            CurriculumTopicRepository topicRepository,
            CourseRepository courseRepository,
            SemesterRepository semesterRepository,
            CourseOfferingRepository courseOfferingRepository,
            CurriculumSecurityService curriculumSecurityService) {
        this.curriculumRepository = curriculumRepository;
        this.unitRepository = unitRepository;
        this.topicRepository = topicRepository;
        this.courseRepository = courseRepository;
        this.semesterRepository = semesterRepository;
        this.courseOfferingRepository = courseOfferingRepository;
        this.curriculumSecurityService = curriculumSecurityService;
    }

    @Transactional(readOnly = true)
    public List<CurriculumSummaryResponse> listCurricula(Long courseId, Long departmentId, String status, Authentication auth) {
        List<CourseCurriculum> allCurricula = curriculumRepository.findAll();

        return allCurricula.stream()
                .filter(c -> courseId == null || c.getCourse().getId().equals(courseId))
                .filter(c -> departmentId == null || c.getCourse().getDepartment().getId().equals(departmentId))
                .filter(c -> status == null || c.getStatus().equalsIgnoreCase(status))
                .filter(c -> {
                    // Admins see all
                    if (curriculumSecurityService.isCurriculumManager(auth, c.getId())) {
                        return true;
                    }
                    // Regular teachers can only view PUBLISHED curricula
                    return "PUBLISHED".equalsIgnoreCase(c.getStatus());
                })
                .sorted(Comparator.comparing((CourseCurriculum c) -> c.getCourse().getCode())
                        .thenComparing(CourseCurriculum::getRevisionNumber, Comparator.reverseOrder()))
                .map(this::mapToSummaryResponse)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public CurriculumDetailResponse getCurriculumDetails(Long id, Authentication auth) {
        CourseCurriculum curriculum = curriculumRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + id));

        boolean canManage = curriculumSecurityService.isCurriculumManager(auth, id);
        if (!canManage && !"PUBLISHED".equalsIgnoreCase(curriculum.getStatus())) {
            throw new AccessDeniedException("Access denied: Regular faculty may only inspect published curricula. Draft curricula are restricted to administrators and the designated department head.");
        }

        return mapToDetailResponse(curriculum);
    }

    public CurriculumDetailResponse createDraftCurriculum(CreateCurriculumRequest request, Authentication auth) {
        curriculumSecurityService.assertCanManageCourse(auth, request.getCourseId());

        Course course = courseRepository.findById(request.getCourseId())
                .orElseThrow(() -> new IllegalArgumentException("Course not found with ID: " + request.getCourseId()));

        Semester semester = semesterRepository.findById(request.getSemesterId())
                .orElseThrow(() -> new IllegalArgumentException("Semester not found with ID: " + request.getSemesterId()));

        String schemeVersion = request.getSchemeVersion().trim();
        String title = request.getTitle().trim();
        String overview = request.getSyllabusOverview().trim();

        // Check if an unfinalized DRAFT already exists for this scheme
        boolean draftExists = curriculumRepository.existsByCourseIdAndSemesterIdAndSchemeVersionAndStatus(
                course.getId(), semester.getId(), schemeVersion, "DRAFT"
        );
        if (draftExists) {
            throw new IllegalStateException(String.format(
                    "A DRAFT curriculum already exists for %s Sem %d (%s). Please edit or discard the existing draft.",
                    course.getCode(), semester.getSemesterNumber(), schemeVersion
            ));
        }

        // Determine revision number: max existing revision + 1, or 1 if new scheme
        List<CourseCurriculum> existingRevisions = curriculumRepository
                .findByCourseIdAndSemesterIdAndSchemeVersionOrderByRevisionNumberDesc(course.getId(), semester.getId(), schemeVersion);
        int nextRevision = existingRevisions.isEmpty() ? 1 : existingRevisions.get(0).getRevisionNumber() + 1;

        CourseCurriculum curriculum = new CourseCurriculum();
        curriculum.setCourse(course);
        curriculum.setSemester(semester);
        curriculum.setSchemeVersion(schemeVersion);
        curriculum.setRevisionNumber(nextRevision);
        curriculum.setTitle(title);
        curriculum.setSyllabusOverview(overview);
        curriculum.setStatus("DRAFT");
        curriculum.setPublishedAt(null);
        curriculum.setPublishedBy(null);

        CourseCurriculum saved = curriculumRepository.save(curriculum);
        log.info("Created DRAFT curriculum ID {} for course {} revision {}", saved.getId(), course.getCode(), nextRevision);
        return mapToDetailResponse(saved);
    }

    public CurriculumDetailResponse updateDraftCurriculum(Long id, UpdateCurriculumRequest request, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, id);

        CourseCurriculum curriculum = curriculumRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + id));

        assertCurriculumIsDraft(curriculum, "update metadata of");

        curriculum.setTitle(request.getTitle().trim());
        curriculum.setSyllabusOverview(request.getSyllabusOverview().trim());
        if (request.getSchemeVersion() != null && !request.getSchemeVersion().isBlank()) {
            curriculum.setSchemeVersion(request.getSchemeVersion().trim());
        }
        curriculum.setUpdatedAt(Instant.now());

        CourseCurriculum saved = curriculumRepository.save(curriculum);
        return mapToDetailResponse(saved);
    }

    public CurriculumUnitResponse addUnit(Long curriculumId, CreateCurriculumUnitRequest request, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, curriculumId);

        CourseCurriculum curriculum = curriculumRepository.findById(curriculumId)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + curriculumId));

        assertCurriculumIsDraft(curriculum, "add units to");

        if (unitRepository.existsByCurriculumIdAndUnitNumber(curriculumId, request.getUnitNumber())) {
            throw new IllegalArgumentException(String.format(
                    "Unit number %d already exists in curriculum ID %d", request.getUnitNumber(), curriculumId
            ));
        }

        if (request.getPlannedLectures() != null && request.getPlannedLectures() <= 0) {
            throw new IllegalArgumentException("Planned lecture hours must be greater than 0 if specified.");
        }

        CurriculumUnit unit = new CurriculumUnit();
        unit.setCurriculum(curriculum);
        unit.setUnitNumber(request.getUnitNumber());
        unit.setTitle(request.getTitle().trim());
        unit.setDescription(request.getDescription() != null ? request.getDescription().trim() : null);
        unit.setPlannedLectures(request.getPlannedLectures());
        unit.setSequenceOrder(request.getSequenceOrder() != null ? request.getSequenceOrder() : request.getUnitNumber());

        CurriculumUnit savedUnit = unitRepository.save(unit);
        curriculum.getUnits().add(savedUnit);
        curriculum.setUpdatedAt(Instant.now());
        curriculumRepository.save(curriculum);

        return mapToUnitResponse(savedUnit);
    }

    public CurriculumUnitResponse updateUnit(Long curriculumId, Long unitId, UpdateCurriculumUnitRequest request, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, curriculumId);

        CourseCurriculum curriculum = curriculumRepository.findById(curriculumId)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + curriculumId));

        assertCurriculumIsDraft(curriculum, "update units in");

        CurriculumUnit unit = unitRepository.findById(unitId)
                .orElseThrow(() -> new IllegalArgumentException("Unit not found with ID: " + unitId));

        if (!unit.getCurriculum().getId().equals(curriculumId)) {
            throw new IllegalArgumentException(String.format("Unit ID %d does not belong to curriculum ID %d", unitId, curriculumId));
        }

        if (request.getPlannedLectures() != null && request.getPlannedLectures() <= 0) {
            throw new IllegalArgumentException("Planned lecture hours must be greater than 0 if specified.");
        }

        unit.setTitle(request.getTitle().trim());
        unit.setDescription(request.getDescription() != null ? request.getDescription().trim() : null);
        unit.setPlannedLectures(request.getPlannedLectures());
        if (request.getSequenceOrder() != null) {
            unit.setSequenceOrder(request.getSequenceOrder());
        }
        unit.setUpdatedAt(Instant.now());
        curriculum.setUpdatedAt(Instant.now());

        CurriculumUnit saved = unitRepository.save(unit);
        return mapToUnitResponse(saved);
    }

    public void deleteUnit(Long curriculumId, Long unitId, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, curriculumId);

        CourseCurriculum curriculum = curriculumRepository.findById(curriculumId)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + curriculumId));

        assertCurriculumIsDraft(curriculum, "delete units from");

        CurriculumUnit unit = unitRepository.findById(unitId)
                .orElseThrow(() -> new IllegalArgumentException("Unit not found with ID: " + unitId));

        if (!unit.getCurriculum().getId().equals(curriculumId)) {
            throw new IllegalArgumentException(String.format("Unit ID %d does not belong to curriculum ID %d", unitId, curriculumId));
        }

        curriculum.removeUnit(unit);
        curriculum.setUpdatedAt(Instant.now());
        curriculumRepository.save(curriculum);
    }

    public CurriculumTopicResponse addTopic(Long curriculumId, Long unitId, CreateCurriculumTopicRequest request, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, curriculumId);

        CourseCurriculum curriculum = curriculumRepository.findById(curriculumId)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + curriculumId));

        assertCurriculumIsDraft(curriculum, "add topics to");

        CurriculumUnit unit = unitRepository.findById(unitId)
                .orElseThrow(() -> new IllegalArgumentException("Unit not found with ID: " + unitId));

        if (!unit.getCurriculum().getId().equals(curriculumId)) {
            throw new IllegalArgumentException(String.format("Unit ID %d does not belong to curriculum ID %d", unitId, curriculumId));
        }

        String topicCode = request.getTopicCode().trim();
        if (topicRepository.existsByUnitIdAndTopicCode(unitId, topicCode)) {
            throw new IllegalArgumentException(String.format("Topic code '%s' already exists in unit %d", topicCode, unit.getUnitNumber()));
        }

        CurriculumTopic topic = new CurriculumTopic();
        topic.setUnit(unit);
        topic.setTopicCode(topicCode);
        topic.setTitle(request.getTitle().trim());
        topic.setSubtopics(request.getSubtopics().trim());
        topic.setSequenceOrder(request.getSequenceOrder() != null ? request.getSequenceOrder() : unit.getTopics().size() + 1);

        CurriculumTopic savedTopic = topicRepository.save(topic);
        unit.getTopics().add(savedTopic);
        unit.setUpdatedAt(Instant.now());
        curriculum.setUpdatedAt(Instant.now());
        unitRepository.save(unit);

        return mapToTopicResponse(savedTopic);
    }

    public CurriculumTopicResponse updateTopic(Long curriculumId, Long unitId, Long topicId, UpdateCurriculumTopicRequest request, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, curriculumId);

        CourseCurriculum curriculum = curriculumRepository.findById(curriculumId)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + curriculumId));

        assertCurriculumIsDraft(curriculum, "update topics in");

        CurriculumTopic topic = topicRepository.findById(topicId)
                .orElseThrow(() -> new IllegalArgumentException("Topic not found with ID: " + topicId));

        if (!topic.getUnit().getId().equals(unitId) || !topic.getUnit().getCurriculum().getId().equals(curriculumId)) {
            throw new IllegalArgumentException("Topic does not belong to the specified unit and curriculum.");
        }

        String newTopicCode = request.getTopicCode().trim();
        if (!newTopicCode.equalsIgnoreCase(topic.getTopicCode()) && topicRepository.existsByUnitIdAndTopicCode(unitId, newTopicCode)) {
            throw new IllegalArgumentException(String.format("Topic code '%s' already exists in unit", newTopicCode));
        }

        topic.setTopicCode(newTopicCode);
        topic.setTitle(request.getTitle().trim());
        topic.setSubtopics(request.getSubtopics().trim());
        if (request.getSequenceOrder() != null) {
            topic.setSequenceOrder(request.getSequenceOrder());
        }
        topic.setUpdatedAt(Instant.now());
        curriculum.setUpdatedAt(Instant.now());

        CurriculumTopic saved = topicRepository.save(topic);
        return mapToTopicResponse(saved);
    }

    public void deleteTopic(Long curriculumId, Long unitId, Long topicId, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, curriculumId);

        CourseCurriculum curriculum = curriculumRepository.findById(curriculumId)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + curriculumId));

        assertCurriculumIsDraft(curriculum, "delete topics from");

        CurriculumTopic topic = topicRepository.findById(topicId)
                .orElseThrow(() -> new IllegalArgumentException("Topic not found with ID: " + topicId));

        if (!topic.getUnit().getId().equals(unitId) || !topic.getUnit().getCurriculum().getId().equals(curriculumId)) {
            throw new IllegalArgumentException("Topic does not belong to the specified unit and curriculum.");
        }

        CurriculumUnit unit = topic.getUnit();
        unit.removeTopic(topic);
        unit.setUpdatedAt(Instant.now());
        curriculum.setUpdatedAt(Instant.now());
        unitRepository.save(unit);
    }

    public void deleteCurriculum(Long id, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, id);

        CourseCurriculum curriculum = curriculumRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + id));

        if (!"DRAFT".equalsIgnoreCase(curriculum.getStatus())) {
            throw new IllegalStateException(String.format(
                    "Cannot delete %s curriculum ID %d. Historical academic records must be preserved.",
                    curriculum.getStatus(), id
            ));
        }

        if (courseOfferingRepository.existsByCurriculumId(id)) {
            throw new IllegalStateException(String.format(
                    "Cannot delete curriculum ID %d as it is referenced by academic course offerings.", id
            ));
        }

        curriculumRepository.delete(curriculum);
        log.info("Deleted DRAFT curriculum ID {}", id);
    }

    public CurriculumDetailResponse publishCurriculum(Long id, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, id);

        CourseCurriculum curriculum = curriculumRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + id));

        if (!"DRAFT".equalsIgnoreCase(curriculum.getStatus())) {
            throw new IllegalStateException(String.format(
                    "Only DRAFT curricula can be published. Current status is '%s'.", curriculum.getStatus()
            ));
        }

        // Server-side validation of required curriculum fields and content completeness (Requirement 3)
        validateCurriculumCompleteness(curriculum);

        User currentUser = curriculumSecurityService.getCurrentUser(auth);

        // Optionally archive previously published revisions of this same course, semester and scheme
        curriculumRepository.findFirstByCourseIdAndSemesterIdAndSchemeVersionAndStatusOrderByRevisionNumberDesc(
                curriculum.getCourse().getId(), curriculum.getSemester().getId(), curriculum.getSchemeVersion(), "PUBLISHED"
        ).ifPresent(prevPublished -> {
            log.info("Archiving previous published revision {} (ID: {}) for course {}",
                    prevPublished.getRevisionNumber(), prevPublished.getId(), curriculum.getCourse().getCode());
            prevPublished.setStatus("ARCHIVED");
            prevPublished.setUpdatedAt(Instant.now());
            curriculumRepository.save(prevPublished);
        });

        curriculum.setStatus("PUBLISHED");
        curriculum.setPublishedAt(Instant.now());
        curriculum.setPublishedBy(currentUser);
        curriculum.setUpdatedAt(Instant.now());

        CourseCurriculum published = curriculumRepository.save(curriculum);
        log.info("Published curriculum ID {} for course {} (Rev {}) by user {}",
                published.getId(), published.getCourse().getCode(), published.getRevisionNumber(), currentUser.getEmail());

        return mapToDetailResponse(published);
    }

    public CurriculumDetailResponse createRevision(Long sourceCurriculumId, Authentication auth) {
        curriculumSecurityService.assertCanManageCurriculum(auth, sourceCurriculumId);

        CourseCurriculum source = curriculumRepository.findById(sourceCurriculumId)
                .orElseThrow(() -> new IllegalArgumentException("Source curriculum not found with ID: " + sourceCurriculumId));

        if (!"PUBLISHED".equalsIgnoreCase(source.getStatus()) && !"ARCHIVED".equalsIgnoreCase(source.getStatus())) {
            throw new IllegalStateException(String.format(
                    "Revisions can only be branched from PUBLISHED or ARCHIVED curricula. Curriculum ID %d is '%s'. Edit the draft directly.",
                    sourceCurriculumId, source.getStatus()
            ));
        }

        // Check if an unfinalized DRAFT revision already exists
        boolean draftExists = curriculumRepository.existsByCourseIdAndSemesterIdAndSchemeVersionAndStatus(
                source.getCourse().getId(), source.getSemester().getId(), source.getSchemeVersion(), "DRAFT"
        );
        if (draftExists) {
            throw new IllegalStateException(String.format(
                    "A DRAFT revision already exists for %s Sem %d (%s). Please edit or discard the existing draft.",
                    source.getCourse().getCode(), source.getSemester().getSemesterNumber(), source.getSchemeVersion()
            ));
        }

        // Next revision number = max existing revision + 1
        List<CourseCurriculum> existingRevisions = curriculumRepository
                .findByCourseIdAndSemesterIdAndSchemeVersionOrderByRevisionNumberDesc(
                        source.getCourse().getId(), source.getSemester().getId(), source.getSchemeVersion()
                );
        int nextRevision = existingRevisions.get(0).getRevisionNumber() + 1;

        CourseCurriculum newDraft = new CourseCurriculum();
        newDraft.setCourse(source.getCourse());
        newDraft.setSemester(source.getSemester());
        newDraft.setSchemeVersion(source.getSchemeVersion());
        newDraft.setRevisionNumber(nextRevision);
        newDraft.setTitle(source.getTitle());
        newDraft.setSyllabusOverview(source.getSyllabusOverview());
        newDraft.setStatus("DRAFT");
        newDraft.setPublishedAt(null);
        newDraft.setPublishedBy(null);

        // Deep copy all units and topics
        List<CurriculumUnit> sourceUnits = unitRepository.findByCurriculumIdOrderBySequenceOrderAscUnitNumberAsc(source.getId());
        for (CurriculumUnit sUnit : sourceUnits) {
            CurriculumUnit nUnit = new CurriculumUnit();
            nUnit.setUnitNumber(sUnit.getUnitNumber());
            nUnit.setTitle(sUnit.getTitle());
            nUnit.setDescription(sUnit.getDescription());
            nUnit.setPlannedLectures(sUnit.getPlannedLectures());
            nUnit.setSequenceOrder(sUnit.getSequenceOrder());

            List<CurriculumTopic> sTopics = topicRepository.findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(sUnit.getId());
            for (CurriculumTopic sTopic : sTopics) {
                CurriculumTopic nTopic = new CurriculumTopic();
                nTopic.setTopicCode(sTopic.getTopicCode());
                nTopic.setTitle(sTopic.getTitle());
                nTopic.setSubtopics(sTopic.getSubtopics());
                nTopic.setSequenceOrder(sTopic.getSequenceOrder());
                nUnit.addTopic(nTopic);
            }

            newDraft.addUnit(nUnit);
        }

        CourseCurriculum savedRevision = curriculumRepository.save(newDraft);
        log.info("Created new revision {} (ID: {}) from source curriculum ID: {} (Source preserved untouched)",
                nextRevision, savedRevision.getId(), sourceCurriculumId);

        return mapToDetailResponse(savedRevision);
    }

    public CourseOfferingResponse bindCurriculumToOffering(Long offeringId, Long curriculumId, Authentication auth) {
        CourseOffering offering = courseOfferingRepository.findById(offeringId)
                .orElseThrow(() -> new IllegalArgumentException("Course offering not found with ID: " + offeringId));

        curriculumSecurityService.assertCanManageCourse(auth, offering.getCourse().getId());

        CourseCurriculum curriculum = curriculumRepository.findById(curriculumId)
                .orElseThrow(() -> new IllegalArgumentException("Curriculum not found with ID: " + curriculumId));

        // Strict validation per Requirement 5
        if (!"PUBLISHED".equalsIgnoreCase(curriculum.getStatus())) {
            throw new IllegalArgumentException(String.format(
                    "Cannot bind curriculum ID %d with status '%s'. Only PUBLISHED curricula can be bound to course offerings.",
                    curriculumId, curriculum.getStatus()
            ));
        }

        if (!curriculum.getCourse().getId().equals(offering.getCourse().getId())) {
            throw new IllegalArgumentException(String.format(
                    "Course mismatch: Curriculum is for course '%s' (ID: %d), but offering is for course '%s' (ID: %d).",
                    curriculum.getCourse().getCode(), curriculum.getCourse().getId(),
                    offering.getCourse().getCode(), offering.getCourse().getId()
            ));
        }

        Long offeringSemesterId = offering.getAcademicTerm().getSemester().getId();
        if (!curriculum.getSemester().getId().equals(offeringSemesterId)) {
            throw new IllegalArgumentException(String.format(
                    "Semester mismatch: Curriculum is for Semester %d, but offering academic term is for Semester %d.",
                    curriculum.getSemester().getSemesterNumber(),
                    offering.getAcademicTerm().getSemester().getSemesterNumber()
            ));
        }

        offering.setCurriculum(curriculum);
        CourseOffering savedOffering = courseOfferingRepository.save(offering);

        log.info("Successfully bound PUBLISHED curriculum ID {} (Rev {}) to CourseOffering ID {}",
                curriculum.getId(), curriculum.getRevisionNumber(), offeringId);

        return mapToCourseOfferingResponse(savedOffering);
    }

    private void validateCurriculumCompleteness(CourseCurriculum curriculum) {
        if (curriculum.getTitle() == null || curriculum.getTitle().isBlank()) {
            throw new IllegalArgumentException("Curriculum title cannot be blank.");
        }
        if (curriculum.getSyllabusOverview() == null || curriculum.getSyllabusOverview().isBlank()) {
            throw new IllegalArgumentException("Curriculum syllabus overview cannot be blank.");
        }

        List<CurriculumUnit> units = unitRepository.findByCurriculumIdOrderBySequenceOrderAscUnitNumberAsc(curriculum.getId());
        if (units.isEmpty()) {
            throw new IllegalArgumentException("Curriculum must contain at least one unit before publication.");
        }

        for (CurriculumUnit unit : units) {
            if (unit.getTitle() == null || unit.getTitle().isBlank()) {
                throw new IllegalArgumentException("Unit " + unit.getUnitNumber() + " title cannot be blank.");
            }
            if (unit.getPlannedLectures() != null && unit.getPlannedLectures() <= 0) {
                throw new IllegalArgumentException("Unit " + unit.getUnitNumber() + " planned lectures must be greater than 0 if defined.");
            }

            List<CurriculumTopic> topics = topicRepository.findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(unit.getId());
            if (topics.isEmpty()) {
                throw new IllegalArgumentException(String.format(
                        "Unit %d ('%s') must contain at least one topic before publication.",
                        unit.getUnitNumber(), unit.getTitle()
                ));
            }

            for (CurriculumTopic topic : topics) {
                if (topic.getTopicCode() == null || topic.getTopicCode().isBlank()) {
                    throw new IllegalArgumentException("Topic in unit " + unit.getUnitNumber() + " is missing topicCode.");
                }
                if (topic.getTitle() == null || topic.getTitle().isBlank()) {
                    throw new IllegalArgumentException("Topic '" + topic.getTopicCode() + "' title cannot be blank.");
                }
                if (topic.getSubtopics() == null || topic.getSubtopics().isBlank()) {
                    throw new IllegalArgumentException("Topic '" + topic.getTopicCode() + "' subtopics content cannot be blank.");
                }
            }
        }
    }

    private void assertCurriculumIsDraft(CourseCurriculum curriculum, String action) {
        if (!"DRAFT".equalsIgnoreCase(curriculum.getStatus())) {
            throw new IllegalStateException(String.format(
                    "Cannot %s curriculum ID %d with status '%s'. Published and archived curricula are immutable.",
                    action, curriculum.getId(), curriculum.getStatus()
            ));
        }
    }

    private CurriculumSummaryResponse mapToSummaryResponse(CourseCurriculum c) {
        CurriculumSummaryResponse res = new CurriculumSummaryResponse();
        res.setId(c.getId());
        res.setCourseId(c.getCourse().getId());
        res.setCourseCode(c.getCourse().getCode());
        res.setCourseName(c.getCourse().getName());
        res.setSemesterId(c.getSemester().getId());
        res.setSemesterNumber(c.getSemester().getSemesterNumber());
        res.setDepartmentId(c.getCourse().getDepartment().getId());
        res.setDepartmentCode(c.getCourse().getDepartment().getCode());
        res.setSchemeVersion(c.getSchemeVersion());
        res.setRevisionNumber(c.getRevisionNumber());
        res.setTitle(c.getTitle());
        res.setStatus(c.getStatus());
        res.setPublishedAt(c.getPublishedAt());
        res.setPublishedByName(c.getPublishedBy() != null ? c.getPublishedBy().getEmail() : null);

        List<CurriculumUnit> units = unitRepository.findByCurriculumIdOrderBySequenceOrderAscUnitNumberAsc(c.getId());
        res.setUnitCount(units.size());

        int totalTopics = 0;
        Integer totalHours = null;
        for (CurriculumUnit u : units) {
            totalTopics += topicRepository.countByUnitId(u.getId());
            if (u.getPlannedLectures() != null) {
                totalHours = (totalHours == null ? 0 : totalHours) + u.getPlannedLectures();
            }
        }
        res.setTopicCount(totalTopics);
        res.setTotalPlannedLectures(totalHours);

        return res;
    }

    private CurriculumDetailResponse mapToDetailResponse(CourseCurriculum c) {
        CurriculumDetailResponse res = new CurriculumDetailResponse();
        res.setId(c.getId());
        res.setCourseId(c.getCourse().getId());
        res.setCourseCode(c.getCourse().getCode());
        res.setCourseName(c.getCourse().getName());
        res.setSemesterId(c.getSemester().getId());
        res.setSemesterNumber(c.getSemester().getSemesterNumber());
        res.setDepartmentId(c.getCourse().getDepartment().getId());
        res.setDepartmentCode(c.getCourse().getDepartment().getCode());
        res.setSchemeVersion(c.getSchemeVersion());
        res.setRevisionNumber(c.getRevisionNumber());
        res.setTitle(c.getTitle());
        res.setSyllabusOverview(c.getSyllabusOverview());
        res.setStatus(c.getStatus());
        res.setPublishedAt(c.getPublishedAt());
        res.setPublishedByUserId(c.getPublishedBy() != null ? c.getPublishedBy().getId() : null);
        res.setPublishedByName(c.getPublishedBy() != null ? c.getPublishedBy().getEmail() : null);
        res.setCreatedAt(c.getCreatedAt());
        res.setUpdatedAt(c.getUpdatedAt());

        List<CurriculumUnit> units = unitRepository.findByCurriculumIdOrderBySequenceOrderAscUnitNumberAsc(c.getId());
        List<CurriculumUnitResponse> unitResponses = units.stream().map(this::mapToUnitResponse).collect(Collectors.toList());
        res.setUnits(unitResponses);

        return res;
    }

    private CurriculumUnitResponse mapToUnitResponse(CurriculumUnit u) {
        CurriculumUnitResponse res = new CurriculumUnitResponse();
        res.setId(u.getId());
        res.setCurriculumId(u.getCurriculum().getId());
        res.setUnitNumber(u.getUnitNumber());
        res.setTitle(u.getTitle());
        res.setDescription(u.getDescription());
        res.setPlannedLectures(u.getPlannedLectures());
        res.setSequenceOrder(u.getSequenceOrder());

        List<CurriculumTopic> topics = topicRepository.findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(u.getId());
        res.setTopics(topics.stream().map(this::mapToTopicResponse).collect(Collectors.toList()));

        return res;
    }

    private CurriculumTopicResponse mapToTopicResponse(CurriculumTopic t) {
        return new CurriculumTopicResponse(
                t.getId(),
                t.getUnit().getId(),
                t.getTopicCode(),
                t.getTitle(),
                t.getSubtopics(),
                t.getSequenceOrder()
        );
    }

    private CourseOfferingResponse mapToCourseOfferingResponse(CourseOffering co) {
        Course c = co.getCourse();
        AcademicTerm t = co.getAcademicTerm();
        Program p = c != null ? c.getProgram() : null;
        AcademicYear y = t != null ? t.getAcademicYear() : null;
        Semester s = t != null ? t.getSemester() : null;

        CourseOfferingResponse resp = new CourseOfferingResponse(
                co.getId(),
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
                co.getCreatedAt()
        );

        if (co.getCurriculum() != null) {
            resp.setCurriculumId(co.getCurriculum().getId());
            resp.setCurriculumTitle(co.getCurriculum().getTitle());
        }

        return resp;
    }
}
