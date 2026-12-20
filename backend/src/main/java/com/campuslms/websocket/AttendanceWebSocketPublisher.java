package com.campuslms.websocket;

import com.campuslms.dto.attendance.AttendanceUpdatedEvent;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

@Component
public class AttendanceWebSocketPublisher {

    private static final Logger log = LoggerFactory.getLogger(AttendanceWebSocketPublisher.class);

    private final SimpMessagingTemplate messagingTemplate;

    public AttendanceWebSocketPublisher(SimpMessagingTemplate messagingTemplate) {
        this.messagingTemplate = messagingTemplate;
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onAttendanceRecorded(AttendanceUpdatedEvent event) {
        log.info(
                "Transaction committed: Publishing AttendanceUpdatedEvent for courseOfferingId={}, lectureSessionId={}, sessionDate={}",
                event.getCourseOfferingId(),
                event.getLectureSessionId(),
                event.getSessionDate()
        );

        // Publish to course-level topic formats
        String courseDestination = "/topic/courses/" + event.getCourseOfferingId() + "/attendance";
        String altCourseDestination = "/topic/attendance/courses/" + event.getCourseOfferingId();

        messagingTemplate.convertAndSend(courseDestination, event);
        messagingTemplate.convertAndSend(altCourseDestination, event);
    }
}
