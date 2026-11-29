package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.*;
import com.tdc.nhom6.doanjava1.service.*;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import java.util.*;

@Controller
@RequestMapping("/admin")
public class AdminController {
    private final AccountService accounts;
    private final BorrowService borrows;
    private final BookService books;
    private final DocumentService documents;

    public AdminController(AccountService a, BorrowService b, BookService k, DocumentService d) {
        accounts=a; borrows=b; books=k; documents=d;
    }
    private Account current(HttpSession s) { return (Account)s.getAttribute("currentUser"); }
    private boolean allowed(HttpSession s) { Account a=current(s); return a!=null && a.canManage(); }

    private void loadAdminData(Account a, Model m) {
        List<Book> allBooks=books.findAll();
        int total=allBooks.stream().mapToInt(b -> b.getTotalCopies()==null?0:b.getTotalCopies()).sum();
        int available=allBooks.stream().mapToInt(b -> b.getAvailableCopies()==null?0:b.getAvailableCopies()).sum();
        Map<String,Object> inventory=new HashMap<>();
        inventory.put("totalTitles",allBooks.size()); inventory.put("totalCopies",total);
        inventory.put("availableCopies",available); inventory.put("borrowedCopies",total-available);
        Map<String,Object> monthly=new HashMap<>();
        monthly.put("month",java.time.YearMonth.now().toString());
        monthly.put("totalBorrows",borrows.countBorrowedThisMonth());
        monthly.put("totalReturns",borrows.countReturnedThisMonth());
        monthly.put("currentOverdue",borrows.findOverdue().size());
        Map<String,Object> revenue=new HashMap<>(); revenue.put("totalFinesCollected",borrows.finesCollected());
        m.addAttribute("account",a);
        m.addAttribute("users",accounts.findAll());
        m.addAttribute("books",allBooks);
        m.addAttribute("activeRecords",borrows.findActive());
        m.addAttribute("allRecords",borrows.findAll());
        m.addAttribute("overdueRecords",borrows.findOverdue());
        m.addAttribute("documents",documents.findAll());
        m.addAttribute("inventory",inventory); m.addAttribute("monthly",monthly);
        m.addAttribute("revenue",revenue); m.addAttribute("overdueCount",borrows.findOverdue().size());
        m.addAttribute("mostBorrowed",borrows.mostBorrowed(10));
    }

    private boolean requireAdmin(HttpSession s) {
        return allowed(s);
    }

    @GetMapping({"", "/"})
    public String dashboard(HttpSession s, Model m) {
        if(!requireAdmin(s)) return "redirect:/login";
        loadAdminData(current(s),m);
        m.addAttribute("activeAdminPage","overview");
        return "admin/dashboard";
    }

    @GetMapping("/books")
    public String booksPage(@RequestParam(required=false) Long editBook,HttpSession s,Model m) {
        if(!requireAdmin(s)) return "redirect:/login";
        loadAdminData(current(s),m);
        m.addAttribute("editBook",editBook==null?null:books.findById(editBook));
        m.addAttribute("activeAdminPage","books");
        return "admin/books";
    }

    @GetMapping("/borrowing")
    public String borrowingPage(HttpSession s,Model m) {
        if(!requireAdmin(s)) return "redirect:/login";
        loadAdminData(current(s),m);
        m.addAttribute("activeAdminPage","borrowing");
        return "admin/borrowing";
    }

    @GetMapping("/users")
    public String usersPage(HttpSession s,Model m) {
        if(!requireAdmin(s)) return "redirect:/login";
        loadAdminData(current(s),m);
        m.addAttribute("activeAdminPage","users");
        return "admin/users";
    }

    @GetMapping("/documents")
    public String documentsPage(HttpSession s,Model m) {
        if(!requireAdmin(s)) return "redirect:/login";
        loadAdminData(current(s),m);
        m.addAttribute("activeAdminPage","documents");
        return "admin/documents";
    }

    @GetMapping("/reports")
    public String reportsPage(HttpSession s,Model m) {
        if(!requireAdmin(s)) return "redirect:/login";
        loadAdminData(current(s),m);
        m.addAttribute("activeAdminPage","reports");
        return "admin/reports";
    }

    @PostMapping("/users/{id}/activate")
    public String activate(@PathVariable Long id,HttpSession s,RedirectAttributes ra) {
        if(current(s)==null||!current(s).isAdmin()) return "redirect:/admin";
        try { accounts.activate(id); ra.addFlashAttribute("success","Đã kích hoạt lại tài khoản."); }
        catch(RuntimeException e) { ra.addFlashAttribute("error",e.getMessage()); }
        return "redirect:/admin/users";
    }

    @GetMapping("/stats") public String stats() { return "redirect:/admin/reports"; }
    

    @GetMapping("/users/{id}/history")
    public String userHistory(@PathVariable Long id,HttpSession s,Model m) {
        if(!allowed(s)) return "redirect:/login";
        Account target=accounts.findById(id);
        if(target==null) return "redirect:/admin/users";
        m.addAttribute("account",current(s)); m.addAttribute("targetUser",target);
        m.addAttribute("records",borrows.findByAccount(id));
        return "admin/user-history";
    }
    @PostMapping("/users/{id}/promote")
    public String promote(@PathVariable Long id,HttpSession s,RedirectAttributes ra) {
        if(current(s)==null||!current(s).isAdmin()) return "redirect:/admin";
        try { accounts.promote(id); ra.addFlashAttribute("success","Đã thăng cấp thành Thủ thư."); }
        catch(RuntimeException e) { ra.addFlashAttribute("error",e.getMessage()); }
        return "redirect:/admin#users";
    }
    @PostMapping("/users/{id}/demote")
    public String demote(@PathVariable Long id,HttpSession s,RedirectAttributes ra) {
        if(current(s)==null||!current(s).isAdmin()) return "redirect:/admin";
        try { accounts.demote(id); ra.addFlashAttribute("success","Đã hạ cấp thành Thành viên."); }
        catch(RuntimeException e) { ra.addFlashAttribute("error",e.getMessage()); }
        return "redirect:/admin#users";
    }
    @PostMapping("/users/{id}/delete")
    public String disable(@PathVariable Long id,HttpSession s,RedirectAttributes ra) {
        if(current(s)==null||!current(s).isAdmin()) return "redirect:/admin";
        try { accounts.delete(id); ra.addFlashAttribute("success","Đã vô hiệu hóa tài khoản."); }
        catch(RuntimeException e) { ra.addFlashAttribute("error",e.getMessage()); }
        return "redirect:/admin#users";
    }
}