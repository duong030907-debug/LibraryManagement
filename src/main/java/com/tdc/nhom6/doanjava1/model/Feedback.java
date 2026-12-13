package com.tdc.nhom6.doanjava1.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class Feedback {
    private final Long id;
    private final String title, content;
    private final LocalDateTime createdAt = LocalDateTime.now();
    private String handledBy;

    public Feedback(Long id, String title, String content) {
        this.id = id;
        this.title = title;
        this.content = content;
    }

    public Long getId() { return id; }
    public String getTitle() { return title; }
    public String getContent() { return content; }
    public String getCreatedAtText() { return createdAt.format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm")); }
    public String getHandledBy() { return handledBy; }
    public void setHandledBy(String name) { this.handledBy = name; }
    public boolean isResolved() { return handledBy != null; }
}
