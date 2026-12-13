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
public class AdminUserController extends AdminControllerSupport {
	public AdminUserController(AccountService a, BorrowService b, BookService k, DocumentService d) {
		super(a, b, k, d);
	}

	@GetMapping("/users")
	public String usersPage(HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "users");
		return "admin/users";
	}
	@GetMapping("/users/new")
	public String newUserPage(HttpSession s, Model m) {
		if (current(s) == null || !current(s).isAdmin()) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "users");
		return "admin/user-form";
	}
	@GetMapping("/users/{id}/edit")
	public String editUserPage(@PathVariable Long id, HttpSession s, Model m) {
		if (current(s) == null || !current(s).isAdmin()) return "redirect:/login";
		Account user = accounts.findById(id);
		if (user == null) return "redirect:/admin/users";
		loadAdminData(current(s), m);
		m.addAttribute("editUser", user);
		m.addAttribute("activeAdminPage", "users");
		return "admin/user-form";
	}

	@PostMapping("/users/{id}/activate")
	public String activate(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (current(s) == null || !current(s).isAdmin())
			return "redirect:/admin";
		try {
			accounts.activate(id);
			ra.addFlashAttribute("success", "Đã kích hoạt lại tài khoản.");
		} catch (RuntimeException e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/admin/users";
	}

	@PostMapping("/users/create")
	public String createUser(@RequestParam String username, @RequestParam String password, @RequestParam String fullName,
			@RequestParam(required = false) String email, @RequestParam(defaultValue = "STUDENT") String role,
			HttpSession s, RedirectAttributes ra) {
		if (current(s) == null || !current(s).isAdmin()) return "redirect:/admin/users";
		try { accounts.createByAdmin(username, password, fullName, email, role); ra.addFlashAttribute("success", "Đã tạo tài khoản."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/users";
	}

	@PostMapping("/users/{id}/update")
	public String updateUser(@PathVariable Long id, @RequestParam String fullName, @RequestParam(required = false) String email,
			@RequestParam(required = false) String password, @RequestParam String role, HttpSession s, RedirectAttributes ra) {
		if (current(s) == null || !current(s).isAdmin()) return "redirect:/admin/users";
		try {
			Account updated = accounts.updateByAdmin(id, fullName, email, password, role);
			if (current(s).getId().equals(id)) s.setAttribute("currentUser", updated);
			ra.addFlashAttribute("success", "Đã cập nhật tài khoản.");
		} catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/users";
	}

	@GetMapping("/users/{id}/history")
	public String userHistory(@PathVariable Long id, HttpSession s, Model m) {
		if (!allowed(s))
			return "redirect:/login";
		Account target = accounts.findById(id);
		if (target == null)
			return "redirect:/admin/users";
		m.addAttribute("account", current(s));
		m.addAttribute("targetUser", target);
		m.addAttribute("records", borrows.findByAccount(id));
		return "admin/user-history";
	}

	@PostMapping("/users/{id}/promote")
	public String promote(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (current(s) == null || !current(s).isAdmin())
			return "redirect:/admin";
		try {
			accounts.promote(id);
			ra.addFlashAttribute("success", "Đã thăng cấp thành Thủ thư.");
		} catch (RuntimeException e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/admin/users";
	}

	@PostMapping("/users/{id}/demote")
	public String demote(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (current(s) == null || !current(s).isAdmin())
			return "redirect:/admin";
		try {
			accounts.demote(id);
			ra.addFlashAttribute("success", "Đã hạ cấp thành Thành viên.");
		} catch (RuntimeException e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/admin/users";
	}

	@PostMapping("/users/{id}/delete")
	public String disable(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (current(s) == null || !current(s).isAdmin())
			return "redirect:/admin";
		try {
			accounts.delete(id);
			ra.addFlashAttribute("success", "Đã vô hiệu hóa tài khoản.");
		} catch (RuntimeException e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/admin/users";
	}
}
