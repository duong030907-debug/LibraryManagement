package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.Account;
import com.tdc.nhom6.doanjava1.service.AccountService;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
public class AuthController {

	@ModelAttribute
	public void addViewPermissions(HttpSession session, Model model) {
		Account account = (Account) session.getAttribute("currentUser");
		model.addAttribute("isLoggedIn", account != null);
		model.addAttribute("isAdmin", account != null && account.isAdmin());
		model.addAttribute("canManage", account != null && account.canManage());
	}

    private final AccountService service;

    public AuthController(AccountService service) {
        this.service = service;
    }

    @GetMapping("/login")
    public String loginPage(HttpSession session) {
        Account current = (Account) session.getAttribute("currentUser");
        if (current == null) return "auth/login";
        return current.canManage() ? "redirect:/admin" : "redirect:/books";
    }

    @PostMapping("/login")
    public String login(@RequestParam String username,
                        @RequestParam String password,
                        HttpSession session,
                        RedirectAttributes redirect) {
        Account account = service.authenticate(username, password);
        if (account == null) {
            redirect.addFlashAttribute("error", "Tên đăng nhập hoặc mật khẩu không đúng");
            return "redirect:/login";
        }

        session.setAttribute("currentUser", account);
        String target = (String) session.getAttribute("redirectAfterLogin");
        session.removeAttribute("redirectAfterLogin");

        if (target != null && !target.isBlank() && !target.contains("/login")) {
            return "redirect:" + target;
        }
        return account.canManage() ? "redirect:/admin" : "redirect:/books";
    }

    @GetMapping("/register")
    public String registerPage() {
        return "auth/register";
    }

    @PostMapping("/register")
    public String register(@RequestParam String username,
                           @RequestParam String password,
                           @RequestParam String fullName,
                           @RequestParam(required = false) String email,
                           RedirectAttributes redirect) {
        try {
            service.register(username, password, fullName, email);
            redirect.addFlashAttribute("success", "Đăng ký thành công. Hãy đăng nhập.");
            return "redirect:/login";
        } catch (RuntimeException e) {
            redirect.addFlashAttribute("error", e.getMessage());
            return "redirect:/register";
        }
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }

    @PostMapping("/logout")
    public String logoutPost(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }

    @GetMapping("/profile")
    public String profile(HttpSession session, Model model) {
        Account account = (Account) session.getAttribute("currentUser");
        if (account == null) return "redirect:/login";
        model.addAttribute("account", account);
        return "auth/profile";
    }
}
