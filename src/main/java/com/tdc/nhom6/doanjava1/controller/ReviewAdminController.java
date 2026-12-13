package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.Account;
import com.tdc.nhom6.doanjava1.model.Book;
import com.tdc.nhom6.doanjava1.model.Review;
import com.tdc.nhom6.doanjava1.service.*;
import java.util.*;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/admin/reviews")
public class ReviewAdminController {
    private final ReviewService reviews;
    private final BookService books;
    private final AccountService accounts;
    private final BorrowService borrows;

    public ReviewAdminController(ReviewService reviews, BookService books, AccountService accounts, BorrowService borrows) {
        this.reviews = reviews;
        this.books = books;
        this.accounts = accounts;
        this.borrows = borrows;
    }

    private Account manager(HttpSession session) {
        Account a = (Account) session.getAttribute("currentUser");
        if (a == null) return null;
        Account current = accounts.findById(a.getId());
        return current != null && current.isActive() && current.canManage() ? current : null;
    }

    @GetMapping
    public String list(@RequestParam(defaultValue = "") String q,
                       @RequestParam(defaultValue = "false") boolean profanity,
                       HttpSession session, Model model) {
        Account a = manager(session);
        if (a == null) return "redirect:/login";
        String key = ReviewFilter.searchKey(q);
        List<Review> all = reviews.findAll();
        Map<Long, Book> byId = new HashMap<>();
        for (Book book : books.findAll()) byId.put(book.getId(), book);
        List<Map<String, Object>> rows = new ArrayList<>();
        int flagged = 0;
        for (Review review : all) {
            boolean bad = ReviewFilter.containsProfanity(review.getComment());
            if (bad) flagged++;
            Book book = byId.get(review.getBookId());
            String title = book == null ? "Sách #" + review.getBookId() + " (đã xóa)" : Objects.toString(book.getTitle(), "");
            if (profanity && !bad) continue;
            if (!key.isEmpty() && !ReviewFilter.searchKey(review.getComment()).contains(key)
                    && !ReviewFilter.searchKey(review.getReviewerName()).contains(key)
                    && !ReviewFilter.searchKey(title).contains(key)) continue;
            rows.add(Map.of("review", review, "bookTitle", title, "bookExists", book != null, "flagged", bad));
        }
        model.addAttribute("account", a);
        model.addAttribute("isLoggedIn", true);
        model.addAttribute("isAdmin", a.isAdmin());
        model.addAttribute("canManage", true);
        model.addAttribute("overdueCount", borrows.findOverdue().size());
        model.addAttribute("reviewRows", rows);
        model.addAttribute("totalReviews", all.size());
        model.addAttribute("flaggedReviews", flagged);
        model.addAttribute("q", q);
        model.addAttribute("profanity", profanity);
        return "admin/reviews";
    }

    @PostMapping("/{bookId}/{accountId}/delete")
    public String delete(@PathVariable Long bookId, @PathVariable Long accountId,
                         @RequestParam(defaultValue = "") String q,
                         @RequestParam(defaultValue = "false") boolean profanity,
                         HttpSession session, RedirectAttributes ra) {
        if (manager(session) == null) return "redirect:/login";
        boolean deleted = reviews.delete(accountId, bookId);
        ra.addFlashAttribute(deleted ? "success" : "error",
            deleted ? "Đã xóa bình luận và đánh giá." : "Bình luận không còn tồn tại.");
        if (!q.isBlank()) ra.addAttribute("q", q);
        if (profanity) ra.addAttribute("profanity", true);
        return "redirect:/admin/reviews";
    }
}
