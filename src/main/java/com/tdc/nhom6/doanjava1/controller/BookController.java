package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.*;
import com.tdc.nhom6.doanjava1.service.*;
import javax.servlet.http.*;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import java.io.IOException;
import java.util.*;

@Controller
@RequestMapping("/books")
public class BookController {

	@ModelAttribute
	public void addViewPermissions(HttpSession session, Model model) {
		Account account = (Account) session.getAttribute("currentUser");
		model.addAttribute("isLoggedIn", account != null);
		model.addAttribute("isAdmin", account != null && account.isAdmin());
		model.addAttribute("canManage", account != null && account.canManage());
	}

	private final BookService books;
	private final BorrowService borrows;
	private final ReviewService reviews;

	public BookController(BookService b, BorrowService r, ReviewService reviews) {
		books = b;
		borrows = r;
		this.reviews = reviews;
	}

	@GetMapping
	public String list(@RequestParam(required = false) String keyword, @RequestParam(required = false) String category,
			@RequestParam(defaultValue = "false") boolean availableOnly, HttpSession s, Model m) {
		Account a = (Account) s.getAttribute("currentUser");
		List<Book> list = keyword != null && !keyword.isBlank() ? books.search(keyword)
				: category != null && !category.isBlank() ? books.findByCategory(category)
						: availableOnly ? books.findAvailable() : books.findAll();
		m.addAttribute("account", a);
		m.addAttribute("books", list);
		m.addAttribute("keyword", keyword);
		m.addAttribute("selectedCat", category);
		m.addAttribute("availableOnly", availableOnly);
		m.addAttribute("borrowedIds", a == null ? Collections.emptySet() : borrows.findActiveBookIds(a.getId()));
		return "books/list";
	}

	@GetMapping({"/{id}/detail", "/{id}/reviews"})
	public String detail(@PathVariable Long id, HttpSession s, Model m) {
		Book book = books.findById(id);
		if (book == null) return "redirect:/books";
		Account a = (Account) s.getAttribute("currentUser");
		List<Review> list = reviews.findByBook(id);
		m.addAttribute("book", book);
		m.addAttribute("alreadyBorrowed", a != null && borrows.findActiveBookIds(a.getId()).contains(id));
		m.addAttribute("reviews", list);
		m.addAttribute("average", list.stream().mapToInt(Review::getRating).average().orElse(0));
		m.addAttribute("reviewCount", list.size());
		m.addAttribute("canReview", reviews.canReview(a, id));
		m.addAttribute("myReview", a == null ? null : reviews.findOwn(a.getId(), id));
		return "books/detail";
	}

	@PostMapping("/{id}/reviews")
	public String saveReview(@PathVariable Long id, @RequestParam String rating,
			@RequestParam String comment, HttpSession s, RedirectAttributes ra) {
		Account a = (Account) s.getAttribute("currentUser");
		if (a == null) return "redirect:/login";
		try {
			reviews.save(a, id, rating, comment);
			ra.addFlashAttribute("success", "Đã lưu đánh giá.");
		} catch (IllegalArgumentException e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/books/" + id + "/detail";
	}

	@GetMapping("/{id}/cover")
	public void cover(@PathVariable Long id, @RequestParam(defaultValue = "false") boolean download,
			HttpServletResponse res) throws IOException {
		Book b = books.findById(id);
		if (b == null || !b.isHasCover()) {
			res.setStatus(404);
			return;
		}
		String type = b.getCoverType() == null ? "image/jpeg" : b.getCoverType();
		res.setContentType(type);
		res.setHeader("Content-Disposition", download ? "attachment; filename=cover_" + id : "inline");
		res.getOutputStream().write(b.getCoverImage());
	}

	@GetMapping({ "/add", "/new" })
	public String add(HttpSession s) {
		if (!manager(s))
			return "redirect:/books";
		return "redirect:/admin/books/new";
	}

	@PostMapping({"", "/add"})
	public String addPost(@ModelAttribute Book b, BindingResult binding, HttpSession s, RedirectAttributes ra) {
		if (!manager(s))
			return "redirect:/books";
		b.setId(null);
		try {
			if (binding.hasErrors()) throw new IllegalArgumentException("Năm xuất bản hoặc số lượng bản không hợp lệ.");
			books.save(b);
			ra.addFlashAttribute("success", "Đã thêm sách '" + b.getTitle() + "'!");
			return "redirect:/books";
		} catch (IllegalArgumentException e) {
			ra.addFlashAttribute("error", e.getMessage());
			ra.addFlashAttribute("newBook", b);
			return "redirect:/admin/books/new";
		}
	}

	@GetMapping({ "/edit/{id}", "/{id}/edit" })
	public String edit(@PathVariable Long id, HttpSession s) {
		if (!manager(s))
			return "redirect:/books";
		Book b = books.findById(id);
		if (b == null)
			return "redirect:/books";
		return "redirect:/admin/books/" + id + "/edit";
	}

	@PostMapping({"/edit/{id}", "/{id}"})
	public String editPost(@PathVariable Long id, @ModelAttribute Book b, HttpSession s, RedirectAttributes ra) {
		if (!manager(s))
			return "redirect:/books";
		try {
			books.update(id, b);
			ra.addFlashAttribute("success", "Đã cập nhật sách!");
		} catch (RuntimeException e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/books";
	}

	@PostMapping("/{id}/cover")
	public String uploadCover(@PathVariable Long id, @RequestParam("file") MultipartFile f, HttpSession s,
			RedirectAttributes ra) {
		if (!manager(s))
			return "redirect:/books";
		try {
			if (f.isEmpty() || f.getContentType() == null || !f.getContentType().startsWith("image/"))
				throw new IllegalArgumentException("Chỉ chấp nhận file ảnh");
			books.uploadCover(id, f);
			ra.addFlashAttribute("success", "Đã cập nhật ảnh bìa!");
		} catch (Exception e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/admin/books/" + id + "/edit";
	}

	@PostMapping({ "/delete/{id}", "/{id}/delete" })
	public String delete(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (!manager(s))
			return "redirect:/books";
		try {
			borrows.deleteBook(id);
			ra.addFlashAttribute("success", "Đã xóa sách!");
		} catch (RuntimeException e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/books";
	}

	private boolean manager(HttpSession s) {
		Account a = (Account) s.getAttribute("currentUser");
		return a != null && a.canManage();
	}
}