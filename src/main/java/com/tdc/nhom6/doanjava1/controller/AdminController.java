package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.*;
import com.tdc.nhom6.doanjava1.service.*;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import java.util.*;
import java.time.LocalDate;
import java.time.YearMonth;

@Controller
@RequestMapping("/admin")
public class AdminController {

	@ModelAttribute
	public void addViewPermissions(HttpSession session, Model model) {
		Account account = (Account) session.getAttribute("currentUser");
		model.addAttribute("isLoggedIn", account != null);
		model.addAttribute("isAdmin", account != null && account.isAdmin());
		model.addAttribute("canManage", account != null && account.canManage());
	}

	private final AccountService accounts;
	private final BorrowService borrows;
	private final BookService books;
	private final DocumentService documents;

	public AdminController(AccountService a, BorrowService b, BookService k, DocumentService d) {
		accounts = a;
		borrows = b;
		books = k;
		documents = d;
	}

	private Account current(HttpSession s) {
		return (Account) s.getAttribute("currentUser");
	}

	private boolean allowed(HttpSession s) {
		Account a = current(s);
		return a != null && a.canManage();
	}

	private boolean isAdmin(HttpSession s) {
		Account account = current(s);
		return account != null && account.isAdmin();
	}

	private void loadAdminData(Account a, Model m) {
		List<Book> allBooks = books.findAll();
		int total = allBooks.stream().mapToInt(b -> b.getTotalCopies() == null ? 0 : b.getTotalCopies()).sum();
		int available = allBooks.stream().mapToInt(b -> b.getAvailableCopies() == null ? 0 : b.getAvailableCopies())
				.sum();
		Map<String, Object> inventory = new HashMap<>();
		inventory.put("totalTitles", allBooks.size());
		inventory.put("totalCopies", total);
		inventory.put("availableCopies", available);
		inventory.put("borrowedCopies", total - available);
		Map<String, Object> monthly = new HashMap<>();
		monthly.put("month", java.time.YearMonth.now().toString());
		monthly.put("totalBorrows", borrows.countBorrowedThisMonth());
		monthly.put("totalReturns", borrows.countReturnedThisMonth());
		monthly.put("currentOverdue", borrows.findOverdue().size());
		Map<String, Object> revenue = new HashMap<>();
		revenue.put("totalFinesCollected", borrows.finesCollected());
		m.addAttribute("account", a);
		m.addAttribute("users", accounts.findAll());
		m.addAttribute("books", allBooks);
		m.addAttribute("activeRecords", borrows.findActive());
		m.addAttribute("pendingRecords", borrows.findPending());
		m.addAttribute("allRecords", borrows.findAll());
		m.addAttribute("overdueRecords", borrows.findOverdue());
		m.addAttribute("documents", documents.findAll());
		m.addAttribute("inventory", inventory);
		m.addAttribute("monthly", monthly);
		m.addAttribute("revenue", revenue);
		m.addAttribute("overdueCount", borrows.findOverdue().size());
		m.addAttribute("mostBorrowed", borrows.mostBorrowed(10));
	}

	@GetMapping({ "", "/" })
	public String dashboard(HttpSession s) {
		if (!allowed(s))
			return "redirect:/login";
		return "redirect:/admin/reports";
	}

	@GetMapping("/books")
	public String booksPage(@RequestParam(required = false) String keyword, HttpSession s, Model m) {
		if (!allowed(s))
			return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "books");
		m.addAttribute("books", books.search(keyword));
		m.addAttribute("keyword", keyword);
		return "admin/books";
	}

	@GetMapping("/books/new")
	public String newBookPage(HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("editBook", null);
		if (!m.containsAttribute("newBook")) m.addAttribute("newBook", new Book());
		m.addAttribute("activeAdminPage", "books");
		return "admin/book-form";
	}

	@GetMapping("/books/{id}/edit")
	public String editBookPage(@PathVariable Long id, HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		Book book = books.findById(id);
		if (book == null) return "redirect:/admin/books";
		loadAdminData(current(s), m);
		m.addAttribute("editBook", book);
		m.addAttribute("activeAdminPage", "books");
		return "admin/book-form";
	}

	@GetMapping("/borrowing")
	public String borrowingPage(@RequestParam(defaultValue = "false") boolean overdueOnly, HttpSession s, Model m) {
		return searchBorrowing(null, overdueOnly, s, m);
	}

	@PostMapping("/borrowing/search")
	public String searchBorrowing(@RequestParam(required = false) String keyword,
			@RequestParam(defaultValue = "false") boolean overdueOnly, HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "borrowing");
		List<BorrowRecord> matches = keyword == null || keyword.isBlank()
				? borrows.findAll() : borrows.search(current(s), false, keyword);
		if (overdueOnly) matches = matches.stream().filter(BorrowRecord::isOverdue).toList();
		m.addAttribute("allRecords", matches);
		m.addAttribute("pendingRecords", matches.stream().filter(BorrowRecord::isPending).toList());
		List<BorrowRecord> active = matches.stream().filter(r -> "ACTIVE".equals(r.getStatus())).toList();
		m.addAttribute("activeRecords", active);
		Map<Long, java.math.BigDecimal> estimatedFines = new HashMap<>();
		for (BorrowRecord r : active) {
			if (r.isOverdue()) estimatedFines.put(r.getId(), borrows.estimateFine(r));
		}
		m.addAttribute("estimatedFines", estimatedFines);
		m.addAttribute("keyword", keyword);
		m.addAttribute("overdueOnly", overdueOnly);
		return "admin/borrowing";
	}
	@GetMapping("/borrowing/new")
	public String newBorrowPage(HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "borrowing");
		return "admin/borrowing-form";
	}
	@GetMapping("/borrowing/{id}/edit")
	public String editBorrowPage(@PathVariable Long id, HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		BorrowRecord record = borrows.findById(id);
		if (record == null) return "redirect:/admin/borrowing";
		loadAdminData(current(s), m);
		m.addAttribute("editBorrow", record);
		m.addAttribute("activeAdminPage", "borrowing");
		return "admin/borrowing-form";
	}

	@GetMapping("/users")
	public String usersPage(@RequestParam(required = false) String keyword, HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "users");
		if (keyword != null && !keyword.isBlank()) {
			m.addAttribute("users", accounts.findAll().stream().filter(a -> matchesSearch(keyword, a.getId(),
					a.getFullName(), a.getUsername(), a.getEmail())).toList());
		}
		m.addAttribute("keyword", keyword);
		return "admin/users";
	}
	@GetMapping("/users/new")
	public String newUserPage(HttpSession s, Model m) {
		if (!isAdmin(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "users");
		return "admin/user-form";
	}
	@GetMapping("/users/{id}/edit")
	public String editUserPage(@PathVariable Long id, HttpSession s, Model m) {
		if (!isAdmin(s)) return "redirect:/login";
		Account user = accounts.findById(id);
		if (user == null) return "redirect:/admin/users";
		loadAdminData(current(s), m);
		m.addAttribute("editUser", user);
		m.addAttribute("activeAdminPage", "users");
		return "admin/user-form";
	}

	@GetMapping("/documents")
	public String documentsPage(@RequestParam(required = false) String keyword, HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "documents");
		if (keyword != null && !keyword.isBlank()) {
			m.addAttribute("documents", documents.findAll().stream().filter(d -> matchesSearch(keyword, d.getId(),
					d.getTitle(), d.getAuthor(), d.getFileName())).toList());
		}
		m.addAttribute("keyword", keyword);
		return "admin/documents";
	}

	private static boolean matchesSearch(String keyword, Long id, String... fields) {
		String query = keyword.strip().toLowerCase(Locale.ROOT);
		String code = query.startsWith("#") ? query.substring(1).strip() : query;
		return code.equals(id.toString()) || Arrays.stream(fields)
				.anyMatch(field -> field != null && field.toLowerCase(Locale.ROOT).contains(query));
	}
	@GetMapping("/documents/new")
	public String newDocumentPage(HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		loadAdminData(current(s), m);
		m.addAttribute("activeAdminPage", "documents");
		return "admin/document-form";
	}
	@GetMapping("/documents/{id}/edit")
	public String editDocumentPage(@PathVariable Long id, HttpSession s, Model m) {
		if (!allowed(s)) return "redirect:/login";
		DigitalDocument document = documents.findById(id);
		if (document == null) return "redirect:/admin/documents";
		loadAdminData(current(s), m);
		m.addAttribute("editDocument", document);
		m.addAttribute("activeAdminPage", "documents");
		return "admin/document-form";
	}

	@GetMapping("/reports")
	public String reportsPage(@RequestParam(required = false) String month, HttpSession s, Model m) {
		if (!allowed(s))
			return "redirect:/login";
		loadAdminData(current(s), m);
        YearMonth selected = YearMonth.now();
        if (month != null && !month.isBlank()) {
            try {
                YearMonth parsed = YearMonth.parse(month);
                if (parsed.getYear() >= 1 && parsed.getYear() <= 9999) selected = parsed;
            } catch (java.time.format.DateTimeParseException ignored) {
                m.addAttribute("chartError", "Tháng không hợp lệ. Đang hiển thị tháng hiện tại.");
            }
        }
        List<Map<String, Object>> weeks = borrows.weeklyBorrowCounts(selected);
        m.addAttribute("chartMonth", selected.toString());
        m.addAttribute("chartWeeks", weeks);
        m.addAttribute("chartTotal", weeks.stream().mapToLong(w -> ((Number) w.get("count")).longValue()).sum());
		m.addAttribute("activeAdminPage", "reports");
		return "admin/reports";
	}

	@PostMapping("/users/{id}/activate")
	public String activate(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (!isAdmin(s))
			return "redirect:/admin";
		try {
			accounts.activate(id);
			ra.addFlashAttribute("success", "Đã kích hoạt lại tài khoản.");
		} catch (RuntimeException e) {
			ra.addFlashAttribute("error", e.getMessage());
		}
		return "redirect:/admin/users";
	}

	@PostMapping("/books/create")
	public String createBook(@ModelAttribute Book book, BindingResult binding, HttpSession s, RedirectAttributes ra) {
		if (!allowed(s)) return "redirect:/login";
		book.setId(null);
		try {
			if (binding.hasErrors()) throw new IllegalArgumentException("Năm xuất bản hoặc số lượng bản không hợp lệ.");
			books.save(book);
			ra.addFlashAttribute("success", "Đã thêm sách.");
			return "redirect:/admin/books";
		} catch (IllegalArgumentException e) {
			ra.addFlashAttribute("error", e.getMessage());
			ra.addFlashAttribute("newBook", book);
			return "redirect:/admin/books/new";
		}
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
		try { borrows.deleteBook(id); ra.addFlashAttribute("success", "Đã xóa sách."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/books";
	}

	@PostMapping("/users/create")
	public String createUser(@RequestParam String username, @RequestParam String password, @RequestParam String fullName,
			@RequestParam(required = false) String email, @RequestParam(defaultValue = "STUDENT") String role,
			HttpSession s, RedirectAttributes ra) {
		if (!isAdmin(s)) return "redirect:/admin/users";
		try { accounts.createByAdmin(username, password, fullName, email, role); ra.addFlashAttribute("success", "Đã tạo tài khoản."); }
		catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/users";
	}

	@PostMapping("/users/{id}/update")
	public String updateUser(@PathVariable Long id, @RequestParam String fullName, @RequestParam(required = false) String email,
			@RequestParam(required = false) String password, @RequestParam String role, HttpSession s, RedirectAttributes ra) {
		if (!isAdmin(s)) return "redirect:/admin/users";
		try {
			Account updated = accounts.updateByAdmin(id, fullName, email, password, role);
			if (current(s).getId().equals(id)) s.setAttribute("currentUser", updated);
			ra.addFlashAttribute("success", "Đã cập nhật tài khoản.");
		} catch (RuntimeException e) { ra.addFlashAttribute("error", e.getMessage()); }
		return "redirect:/admin/users";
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

	@GetMapping("/stats")
	public String stats() {
		return "redirect:/admin/reports";
	}

	@GetMapping("/users/{id}/history")
	public String userHistory(@PathVariable Long id, @RequestParam(required = false) String from,
			HttpSession s, Model m) {
		Account sessionUser = current(s);
		Account manager = sessionUser == null ? null : accounts.findById(sessionUser.getId());
		if (manager == null || !manager.isActive() || !manager.canManage())
			return "redirect:/login";
		Account target = accounts.findById(id);
		if (target == null)
			return "redirect:/admin/users";
		boolean fromBorrowing = "borrowing".equals(from) || "overdue".equals(from);
		List<BorrowRecord> records = borrows.findByAccount(id);
		m.addAttribute("account", manager);
		m.addAttribute("targetUser", target);
		m.addAttribute("records", records);
		m.addAttribute("fromBorrowing", fromBorrowing);
		m.addAttribute("fromOverdue", "overdue".equals(from));
		m.addAttribute("overdueCount", borrows.findOverdue().size());
		m.addAttribute("pendingCount", records.stream().filter(BorrowRecord::isPending).count());
		m.addAttribute("activeCount", records.stream().filter(r -> "ACTIVE".equals(r.getStatus())).count());
		m.addAttribute("userOverdueCount", records.stream().filter(BorrowRecord::isOverdue).count());
		m.addAttribute("unpaidFine", records.stream().filter(r -> !r.isFinePaid())
				.map(BorrowRecord::getFineAmount).reduce(java.math.BigDecimal.ZERO, java.math.BigDecimal::add));
		m.addAttribute("createdDate", target.getCreatedAt() == null ? "" : target.getCreatedAt().format(
				java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm")));
		return "admin/user-history";
	}

	@PostMapping("/users/{id}/promote")
	public String promote(@PathVariable Long id, HttpSession s, RedirectAttributes ra) {
		if (!isAdmin(s))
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
		if (!isAdmin(s))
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
		if (!isAdmin(s))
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