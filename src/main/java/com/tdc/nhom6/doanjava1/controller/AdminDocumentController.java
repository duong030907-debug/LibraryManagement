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
public class AdminDocumentController extends AdminControllerSupport {
	public AdminDocumentController(AccountService a, BorrowService b, BookService k, DocumentService d) {
		super(a, b, k, d);
	}

	@GetMapping("/documents")
	public String documentsPage(HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "documents");
		return "admin/documents";
	}
	@GetMapping("/documents/new")
	public String newDocumentPage(HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "documents");
		return "admin/document-form";
	}
	@GetMapping("/documents/{id}/edit")
	public String editDocumentPage(@PathVariable Long id, HttpSession s, Model m) {
		if (!requireAdmin(s)) return "redirect:/login";
		DigitalDocument document = documents.findById(id);
		if (document == null) return "redirect:/admin/documents";
		loadAdminData(current(s), m);
		m.addAttribute("editDocument", document);
		m.addAttribute("activeAdminPage", "documents");
		return "admin/document-form";
	}

	@PostMapping("/documents/{id}/update")
	public String updateDocument(@PathVariable Long id, @RequestParam String title, @RequestParam(required = false) String author,
			@RequestParam(required = false) String description, @RequestParam(required = false) String documentType,
			@RequestParam(required = false) org.springframework.web.multipart.MultipartFile file, HttpSession s, RedirectAttributes ra) {
		if (!allowed(s)) return "redirect:/login";
		try { documents.update(id, title, author, description, documentType, file); ra.addFlashAttribute("success", "Đã cập nhật tài liệu."); }
		catch (Exception e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/documents";
	}

}
