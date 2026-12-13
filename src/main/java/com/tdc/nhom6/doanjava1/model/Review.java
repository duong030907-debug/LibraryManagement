package com.tdc.nhom6.doanjava1.model;

import java.time.LocalDate;

public class Review {
    private final Long accountId, bookId;
    private final String reviewerName, comment;
    private final int rating;
    private final LocalDate date;

    public Review(Long accountId, Long bookId, String reviewerName, int rating, String comment) {
        this.accountId = accountId;
        this.bookId = bookId;
        this.reviewerName = reviewerName;
        this.rating = rating;
        this.comment = comment;
        this.date = LocalDate.now();
    }

    public Long getAccountId() { return accountId; }
    public Long getBookId() { return bookId; }
    public String getReviewerName() { return reviewerName; }
    public int getRating() { return rating; }
    public String getComment() { return comment; }
    public LocalDate getDate() { return date; }
}
