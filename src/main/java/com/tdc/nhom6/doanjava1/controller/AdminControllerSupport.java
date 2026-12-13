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

abstract class AdminControllerSupport {
	protected final AccountService accounts;
	protected final BorrowService borrows;
	protected final BookService books;
	protected final DocumentService documents;

	protected AdminControllerSupport(AccountService a, BorrowService b, BookService k, DocumentService d) {
		accounts = a;
		borrows = b;
		books = k;
		documents = d;
	}

	protected Account current(HttpSession s) {
		return (Account) s.getAttribute("currentUser");
	}

	protected boolean allowed(HttpSession s) {
		Account a = current(s);
		return a != null && a.canManage();
	}

	protected void loadAdminData(Account a, Model m) {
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
		m.addAttribute("allRecords", borrows.findAll());
		m.addAttribute("overdueRecords", borrows.findOverdue());
		m.addAttribute("documents", documents.findAll());
		m.addAttribute("inventory", inventory);
		m.addAttribute("monthly", monthly);
		m.addAttribute("revenue", revenue);
		m.addAttribute("overdueCount", borrows.findOverdue().size());
		m.addAttribute("mostBorrowed", borrows.mostBorrowed(10));
	}

	protected boolean requireAdmin(HttpSession s) {
		return allowed(s);
	}

}
