package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.*;
import com.tdc.nhom6.doanjava1.service.*;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import java.util.*;
import java.time.LocalDate;

@Controller
@RequestMapping("/admin")
public class AdminBookController extends AdminControllerSupport {
	public AdminBookController(AccountService a, BorrowService b, BookService k, DocumentService d) {
		super(a, b, k, d);
	}

	@GetMapping("/books")
	public String booksPage(HttpSession s, Model m) {
		if (!requireAdmin(s))
			return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "books");
		return "admin/books";
	}

	@GetMapping("/books/new")
	public String newBookPage(HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("editBook", null);
		m.addAttribute("activeAdminPage", "books");
		return "admin/book-form";
	}

	@GetMapping("/books/{id}/edit")
	public String editBookPage(@PathVariable Long id, HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		Book book = books.findById(id);
		if (book == null) return "redirect:/admin/books";
		loadAdminData(current(s), m);
		m.addAttribute("editBook", book);
		m.addAttribute("activeAdminPage", "books");
		return "admin/book-form";
	}

	@PostMapping("/books/create")
	public String createBook(@ModelAttribute Book book, HttpSession s, RedirectAttributes ra) {
		if (!allowed(s)) return "redirect:/login";
		try { books.save(book); ra.addFlashAttribute("success", "Đã thêm sách."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/books";
	}

	@PostMapping("/books/{id}/update")
	public String updateBook(@PathVariable Long id, @ModelAttribute Book book, HttpSession s, RedirectAttributes ra) {
		if (!allowed(s)) return "redirect:/login";
		try { books.update(id, book); ra.addFlashAttribute("success", "Đã cập nhật sách."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/books";
	}

	@PostMapping("/books/{id}/delete")
	public String deleteBook(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (!allowed(s)) return "redirect:/login";
		try { books.delete(id); ra.addFlashAttribute("success", "Đã xóa sách."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/books";
	}

}
