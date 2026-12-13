package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.*;
import com.tdc.nhom6.doanjava1.service.*;
import java.lang.reflect.Proxy;
import java.util.List;
import javax.servlet.http.HttpSession;
import org.junit.Test;
import org.springframework.ui.ExtendedModelMap;
import static org.junit.Assert.*;

public class OverdueFilterTest {
    @Test public void adminOverdueFilterAndLegacyRoute() {
        AccountService accounts = new AccountService();
        BookService books = new BookService();
        BorrowService borrows = new BorrowService(books, accounts);
        AdminController admin = new AdminController(accounts, borrows, books, new DocumentService());
        HttpSession session = session(accounts.findById(1L));
        ExtendedModelMap model = new ExtendedModelMap();
        assertEquals("admin/borrowing", admin.borrowingPage(true, session, model));
        List<?> active = (List<?>) model.get("activeRecords");
        assertFalse(active.isEmpty());
        assertTrue(active.stream().allMatch(r -> ((BorrowRecord) r).isOverdue()));
        assertTrue(((List<?>) model.get("pendingRecords")).isEmpty());
        assertEquals(active.size(), ((List<?>) model.get("allRecords")).size());
        model = new ExtendedModelMap();
        admin.searchBorrowing("nonexistent demo query", true, session, model);
        assertTrue(((List<?>) model.get("activeRecords")).isEmpty());
        assertEquals("redirect:/login", admin.borrowingPage(true, session(accounts.findById(2L)), new ExtendedModelMap()));
    }

    private HttpSession session(Account account) {
        return (HttpSession) Proxy.newProxyInstance(HttpSession.class.getClassLoader(),
            new Class<?>[]{HttpSession.class}, (proxy, method, args) ->
                "getAttribute".equals(method.getName()) && "currentUser".equals(args[0]) ? account : null);
    }
}
