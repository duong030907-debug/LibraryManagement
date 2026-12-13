package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.Account;
import com.tdc.nhom6.doanjava1.service.*;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller

public class FeedbackController {
    private final FeedbackService feedback;
    private final AccountService accounts;

    public FeedbackController(FeedbackService feedback, AccountService accounts) {
        this.feedback = feedback;
        this.accounts = accounts;
    }

    private Account current(HttpSession session) {
        Account a = (Account) session.getAttribute("currentUser");
        if (a == null) return null;
        Account current = accounts.findById(a.getId());
        return current != null && current.isActive() ? current : null;
    }

    @GetMapping("/feedback")
    public String list(HttpSession session, Model model) {
        Account a = current(session);
        if (a == null) return "redirect:/login";
        model.addAttribute("account", a);
        model.addAttribute("isLoggedIn", true);
        model.addAttribute("isAdmin", a.isAdmin());
        model.addAttribute("canManage", a.canManage());
        model.addAttribute("feedbackItems", feedback.findVisible(a));
        return "feedback/list";
    }

    @PostMapping("/feedback")
    public String send(@RequestParam String title, @RequestParam String content, HttpSession session, RedirectAttributes ra) {
        Account a = current(session);
        if (a == null) return "redirect:/login";
        try {
            feedback.send(a, title, content);
            ra.addFlashAttribute("success", "Đã gửi phản hồi.");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
            ra.addFlashAttribute("draftTitle", title);
            ra.addFlashAttribute("draftContent", content);
        }
        return "redirect:/feedback";
    }

    @PostMapping("/feedback/{id}/resolve")
    public String resolve(@PathVariable Long id, HttpSession session, RedirectAttributes ra) {
        Account a = current(session);
        if (a == null) return "redirect:/login";
        try {
            feedback.resolve(a, id);
            ra.addFlashAttribute("success", "Đã xử lý phản hồi.");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return "redirect:/feedback";
    }
    @GetMapping("/admin/feedback")
    public String adminList(HttpSession session, Model model) {
        Account a = current(session);
        if (a == null) return "redirect:/login";
        if (!a.canManage()) return "redirect:/feedback";
        model.addAttribute("account", a);
        model.addAttribute("isLoggedIn", true);
        model.addAttribute("canManage", true);
        model.addAttribute("isAdmin", a.isAdmin());
        model.addAttribute("feedbackItems", feedback.findVisible(a));
        return "admin/feedback";
    }

    @PostMapping("/admin/feedback/{id}/resolve")
    public String adminResolve(@PathVariable Long id, HttpSession session, RedirectAttributes ra) {
        Account a = current(session);
        if (a == null) return "redirect:/login";
        if (!a.canManage()) return "redirect:/feedback";
        resolve(id, session, ra);
        return "redirect:/admin/feedback";
    }
}
