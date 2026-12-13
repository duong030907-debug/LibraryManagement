package com.tdc.nhom6.doanjava1.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class Feedback {
    private final Long id, accountId;
    private final String senderName, title, content;
    private final LocalDateTime createdAt = LocalDateTime.now();
    private String handledBy;

    public Feedback(Long id, Long accountId, String senderName, String title, String content) {
        this(id, accountId, senderName, title, content, null);
    }

    private Feedback(Long id, Long accountId, String senderName, String title, String content, String handledBy) {
        this.id = id;
        this.accountId = accountId;
        this.senderName = senderName;
        this.title = title;
        this.content = content;
        this.handledBy = handledBy;
    }

    public Long getId() { return id; }
    public Long getAccountId() { return accountId; }
    public String getSenderName() { return senderName; }
    public String getTitle() { return title; }
    public String getContent() { return content; }
    public String getCreatedAtText() { return createdAt.format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm")); }
    public String getHandledBy() { return handledBy; }
    public void setHandledBy(String name) { this.handledBy = name; }
    public boolean isResolved() { return handledBy != null; }
}
