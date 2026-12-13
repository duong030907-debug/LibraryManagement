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
public class AdminBorrowController extends AdminControllerSupport {
	public AdminBorrowController(AccountService a, BorrowService b, BookService k, DocumentService d) {
		super(a, b, k, d);
	}

	@GetMapping("/borrowing")
	public String borrowingPage(HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "borrowing");
		return "admin/borrowing";
	}
	@GetMapping("/borrowing/new")
	public String newBorrowPage(HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "borrowing");
		return "admin/borrowing-form";
	}
	@GetMapping("/borrowing/{id}/edit")
	public String editBorrowPage(@PathVariable Long id, HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		BorrowRecord record = borrows.findById(id);
		if (record == null) return "redirect:/admin/borrowing";
		loadAdminData(current(s), m);
		m.addAttribute("editBorrow", record);
		m.addAttribute("activeAdminPage", "borrowing");
		return "admin/borrowing-form";
	}

	@PostMapping("/borrowing/create")
	public String createBorrow(@RequestParam Long accountId, @RequestParam Long bookId, @RequestParam(required = false) String notes,
			HttpSession s, RedirectAttributes ra) {
		if (!allowed(s)) return "redirect:/login";
		try { borrows.requestBorrow(accountId, bookId, notes); ra.addFlashAttribute("success", "Đã tạo phiếu mượn."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/borrowing";
	}

	@PostMapping("/borrowing/{id}/update")
	public String updateBorrow(@PathVariable Long id, @RequestParam String dueDate, @RequestParam(required = false) String notes,
			HttpSession s, RedirectAttributes ra) {
		if (!allowed(s)) return "redirect:/login";
		try { borrows.updateDueDate(id, LocalDate.parse(dueDate), notes); ra.addFlashAttribute("success", "Đã cập nhật phiếu mượn."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/borrowing";
	}

	@PostMapping("/borrowing/{id}/delete")
	public String deleteBorrow(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (!allowed(s)) return "redirect:/login";
		try { borrows.deleteRecord(id); ra.addFlashAttribute("success", "Đã xóa phiếu mượn."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/borrowing";
	}

}
