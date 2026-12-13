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
public class AdminController extends AdminControllerSupport {
	public AdminController(AccountService a, BorrowService b, BookService k, DocumentService d) {
		super(a, b, k, d);
	}

	@GetMapping({ "", "/" })
	public String dashboard(HttpSession s) {
		if (!requireAdmin(s))
			return "redirect:/login";
		return "redirect:/admin/reports";
	}

	@GetMapping("/reports")
	public String reportsPage(HttpSession s, Model m) {
		if (!requireAdmin(s))
			return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "reports");
		return "admin/reports";
	}

	@GetMapping("/stats")
	public String stats() {
		return "redirect:/admin/reports";
	}

}
