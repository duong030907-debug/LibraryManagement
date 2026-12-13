package com.tdc.nhom6.doanjava1.service;

import com.tdc.nhom6.doanjava1.model.*;
import org.springframework.stereotype.Service;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class ReviewService {
    private final List<Review> reviews = new ArrayList<>();
    private final BorrowService borrows;
    private final BookService books;
    private final AccountService accounts;

    public ReviewService(BorrowService borrows, BookService books, AccountService accounts) {
        this.borrows = borrows;
        this.books = books;
        this.accounts = accounts;
        seedDemoReviews();
    }

    private void seedDemoReviews() {
        seed(2L, 3L, 9, "Giải thích rõ ràng về cách viết mã dễ bảo trì.");
        seed(2L, 2L, 10, "Câu chuyện nhẹ nhàng, rất đáng đọc.");
        seed(4L, 2L, 8, "Nội dung gần gũi và gợi nhiều kỷ niệm.");
        seed(4L, 3L, 7, "Ví dụ thực tế nhưng cần đọc chậm để hiểu.");
        seed(5L, 3L, 2, "[Demo] Đéo hiểu phần ví dụ này.");
        seed(6L, 4L, 9, "Sách giải thích các khái niệm khoa học rất thú vị.");
        seed(7L, 1L, 8, "Có nhiều bài học giao tiếp hữu ích.");
        seed(8L, 5L, 9, "Giáo trình thuật toán đầy đủ, phù hợp ôn tập.");
        seed(9L, 6L, 3, "[Demo] VCL, phần này quá khó đọc.");
        seed(10L, 7L, 8, "Nhiều lời khuyên thực tế dành cho lập trình viên.");
        seed(11L, 10L, 10, "Các thói quen nhỏ được trình bày rất dễ áp dụng.");
        seed(12L, 11L, 4, "[Demo] This chapter is bullshit.");
        seed(13L, 13L, 9, "Một câu chuyện ngắn nhưng rất ý nghĩa.");
    }

    private void seed(Long accountId, Long bookId, int rating, String comment) {
        save(accounts.findById(accountId), bookId, Integer.toString(rating), comment);
    }

    public boolean canReview(Account account, Long bookId) {
        if (account == null || books.findById(bookId) == null) return false;
        Account current = accounts.findById(account.getId());
        return current != null && current.isActive() &&
            borrows.findByAccount(current.getId()).stream().anyMatch(r ->
                bookId.equals(r.getBookId()) && r.isReturned());
    }

    public synchronized List<Review> findAll() {
        return new ArrayList<>(reviews);
    }

    public synchronized boolean delete(Long accountId, Long bookId) {
        return reviews.removeIf(r -> accountId.equals(r.getAccountId()) && bookId.equals(r.getBookId()));
    }

    public synchronized List<Review> findByBook(Long bookId) {
        return reviews.stream().filter(r -> bookId.equals(r.getBookId())).collect(Collectors.toList());
    }

    public synchronized Review findOwn(Long accountId, Long bookId) {
        return reviews.stream().filter(r -> accountId.equals(r.getAccountId()) &&
            bookId.equals(r.getBookId())).findFirst().orElse(null);
    }

    public synchronized void save(Account account, Long bookId, String ratingText, String comment) {
        if (!canReview(account, bookId))
            throw new IllegalArgumentException("Bạn cần mượn và trả sách trước khi đánh giá.");
        int rating;
        try { rating = Integer.parseInt(ratingText); }
        catch (NumberFormatException e) { throw new IllegalArgumentException("Điểm phải là số nguyên từ 1 đến 10."); }
        if (rating < 1 || rating > 10)
            throw new IllegalArgumentException("Điểm phải từ 1 đến 10.");
        String text = comment == null ? "" : comment.strip();
        if (text.isEmpty() || text.length() > 1000)
            throw new IllegalArgumentException("Bình luận phải có từ 1 đến 1000 ký tự.");
        reviews.removeIf(r -> account.getId().equals(r.getAccountId()) && bookId.equals(r.getBookId()));
        reviews.add(0, new Review(account.getId(), bookId, account.getFullName(), rating, text));
    }
}
