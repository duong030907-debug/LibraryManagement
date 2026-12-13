package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.Account;
import com.tdc.nhom6.doanjava1.service.*;
import java.lang.reflect.Proxy;
import javax.servlet.http.HttpSession;
import org.junit.Test;
import org.springframework.ui.ExtendedModelMap;
import static org.junit.Assert.*;

public class BorrowerInfoTest {
    @Test public void borrowerInfoIsReadOnlyAndRestrictedToManagers() {
        AccountService accounts = new AccountService();
        BookService books = new BookService();
        BorrowService borrows = new BorrowService(books, accounts);
        AdminController controller = new AdminController(accounts, borrows, books, new DocumentService());
        ExtendedModelMap model = new ExtendedModelMap();
        assertEquals("admin/user-history", controller.userHistory(2L, "overdue", session(accounts.findById(1L)), model));
        assertEquals(accounts.findById(2L), model.get("targetUser"));
        assertEquals(borrows.findByAccount(2L), model.get("records"));
        assertEquals(true, model.get("fromOverdue"));
        assertEquals(true, model.get("fromBorrowing"));
        assertTrue(((Long) model.get("pendingCount")) > 0);
        assertEquals("admin/user-history", controller.userHistory(2L, "borrowing", session(accounts.findById(3L)), new ExtendedModelMap()));
        assertEquals("redirect:/login", controller.userHistory(1L, null, session(accounts.findById(2L)), new ExtendedModelMap()));
        assertEquals("redirect:/admin/users", controller.userHistory(999L, null, session(accounts.findById(1L)), new ExtendedModelMap()));
        accounts.delete(3L);
        assertEquals("redirect:/login", controller.userHistory(2L, null, session(accounts.findById(3L)), new ExtendedModelMap()));
    }

    private HttpSession session(Account account) {
        return (HttpSession) Proxy.newProxyInstance(HttpSession.class.getClassLoader(),
            new Class<?>[]{HttpSession.class}, (proxy, method, args) ->
                "getAttribute".equals(method.getName()) && "currentUser".equals(args[0]) ? account : null);
    }
}
