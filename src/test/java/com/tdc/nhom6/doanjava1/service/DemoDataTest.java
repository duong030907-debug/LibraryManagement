package com.tdc.nhom6.doanjava1.service;

import com.tdc.nhom6.doanjava1.model.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.*;
import org.junit.Test;
import static org.junit.Assert.*;

public class DemoDataTest {
    @Test public void demoDataCoversAllScreensAndMaintainsRelationships() {
        AccountService accounts = new AccountService();
        BookService books = new BookService();
        BorrowService borrows = new BorrowService(books, accounts);
        ReviewService reviews = new ReviewService(borrows, books, accounts);
        DocumentService documents = new DocumentService();
        FeedbackService feedback = new FeedbackService();
        assertEquals(15, accounts.findAll().size());
        assertEquals(14, books.findAll().size());
        assertTrue(accounts.findAll().stream().anyMatch(a -> !a.isActive()));
        assertNotNull(accounts.authenticate("user", "user123"));
        assertNotNull(accounts.authenticate("librarian", "librarian123"));

        assertFalse(borrows.findPending().isEmpty());
        assertFalse(borrows.findActive().isEmpty());
        assertFalse(borrows.findOverdue().isEmpty());
        assertTrue(borrows.finesCollected().compareTo(BigDecimal.ZERO) > 0);
        assertTrue(borrows.findAll().stream().anyMatch(r -> r.getFineAmount().signum() > 0 && !r.isFinePaid()));
        assertTrue(borrows.countReturnedThisMonth() > 0);
        assertTrue(borrows.countBorrowedThisMonth() > 0);
        Set<String> codes = new HashSet<>();
        for (BorrowRecord r : borrows.findAll()) {
            assertNotNull(accounts.findById(r.getAccountId()));
            assertNotNull(books.findById(r.getBookId()));
            assertFalse(r.getBorrowDate().isAfter(LocalDate.now()));
            if (r.isReturned()) {
                assertFalse(r.getReturnDate().isBefore(r.getBorrowDate()));
                assertFalse(r.getReturnDate().isAfter(LocalDate.now()));
                assertEquals(r.getReturnDate().isAfter(r.getDueDate()), "RETURNED_LATE".equals(r.getStatus()));
            }
            if (r.isPending()) assertTrue(codes.add(r.getPickupCode()));
            if ("ACTIVE".equals(r.getStatus())) assertTrue(codes.add(r.getReturnCode()));
        }
        for (Book b : books.findAll()) {
            long reserved = borrows.findAll().stream().filter(r -> b.getId().equals(r.getBookId())
                && (r.isPending() || "ACTIVE".equals(r.getStatus()))).count();
            assertEquals(b.getTotalCopies().longValue() - reserved, b.getAvailableCopies().longValue());
        }
        assertFalse(books.findById(14L).isAvailable());
        for (int m = 1; m <= 3; m++) {
            assertTrue(borrows.weeklyBorrowCounts(YearMonth.now().minusMonths(m)).stream()
                .mapToLong(w -> ((Number) w.get("count")).longValue()).sum() > 0);
        }

        assertEquals(13, reviews.findAll().size());
        assertEquals(3, reviews.findAll().stream().filter(r -> ReviewFilter.containsProfanity(r.getComment())).count());
        for (Review review : reviews.findAll()) {
            assertTrue(reviews.canReview(accounts.findById(review.getAccountId()), review.getBookId()));
        }
        assertEquals(9, documents.findAll().size());
        for (DigitalDocument document : documents.findAll()) {
            assertTrue(document.getFileData().length > 100);
            assertEquals(document.getFileData().length, document.getFileSize().longValue());
        }
        List<Feedback> items = feedback.findVisible(accounts.findById(1L));
        assertEquals(8, items.size());
        assertEquals(3, items.stream().filter(Feedback::isResolved).count());
    }
}
