package com.tdc.nhom6.doanjava1.controller;

import com.tdc.nhom6.doanjava1.model.*;
import com.tdc.nhom6.doanjava1.service.*;
import java.lang.reflect.Proxy;
import javax.servlet.http.HttpSession;
import org.junit.Test;
import org.springframework.ui.ExtendedModelMap;
import org.springframework.validation.BeanPropertyBindingResult;
import org.springframework.web.servlet.mvc.support.RedirectAttributesModelMap;
import static org.junit.Assert.*;

public class CreateBookTest {
    @Test public void createAndRetryPreserveInventoryAndInput() {
        AccountService accounts = new AccountService();
        BookService books = new BookService();
        BorrowService borrows = new BorrowService(books, accounts);
        AdminController admin = new AdminController(accounts, borrows, books, new DocumentService());
        HttpSession manager = session(accounts.findById(1L));
        HttpSession student = session(accounts.findById(2L));
        int before = books.findAll().size();

        Book book = new Book(null, "New title", "Author", "Test", "Description", 3);
        book.setIsbn("invalid");
        RedirectAttributesModelMap flash = new RedirectAttributesModelMap();
        assertEquals("redirect:/admin/books/new", admin.createBook(book, binding(book), manager, flash));
        assertNotNull(flash.getFlashAttributes().get("error"));
        assertSame(book, flash.getFlashAttributes().get("newBook"));
        assertEquals(before, books.findAll().size());

        ExtendedModelMap model = new ExtendedModelMap();
        model.addAllAttributes(flash.getFlashAttributes());
        assertEquals("admin/book-form", admin.newBookPage(manager, model));
        assertSame(book, model.get("newBook"));
        assertNull(model.get("editBook"));

        book.setIsbn("978-0-306-40615-7");
        book.setId(1L);
        Book original = books.findById(1L);
        flash = new RedirectAttributesModelMap();
        assertEquals("redirect:/admin/books", admin.createBook(book, binding(book), manager, flash));
        assertEquals(before + 1, books.findAll().size());
        assertSame(original, books.findById(1L));
        assertEquals("9780306406157", book.getIsbn());
        assertEquals(Integer.valueOf(3), book.getAvailableCopies());
        assertNotNull(flash.getFlashAttributes().get("success"));

        Book duplicate = new Book(null, "Duplicate", "Author", "Test", "", 1);
        duplicate.setIsbn(book.getIsbn());
        assertEquals("redirect:/admin/books/new", admin.createBook(duplicate, binding(duplicate), manager, new RedirectAttributesModelMap()));
        BeanPropertyBindingResult badNumber = binding(duplicate);
        badNumber.rejectValue("publishYear", "typeMismatch");
        assertEquals("redirect:/admin/books/new", admin.createBook(duplicate, badNumber, manager, new RedirectAttributesModelMap()));
        assertEquals("redirect:/login", admin.createBook(duplicate, binding(duplicate), student, new RedirectAttributesModelMap()));
        assertEquals(before + 1, books.findAll().size());

        BookController legacy = new BookController(books, borrows, new ReviewService(borrows, books, accounts));
        flash = new RedirectAttributesModelMap();
        assertEquals("redirect:/admin/books/new", legacy.addPost(duplicate, binding(duplicate), manager, flash));
        assertSame(duplicate, flash.getFlashAttributes().get("newBook"));
    }

    private BeanPropertyBindingResult binding(Book book) {
        return new BeanPropertyBindingResult(book, "book");
    }

    private HttpSession session(Account account) {
        return (HttpSession) Proxy.newProxyInstance(HttpSession.class.getClassLoader(),
            new Class<?>[]{HttpSession.class}, (proxy, method, args) ->
                "getAttribute".equals(method.getName()) && "currentUser".equals(args[0]) ? account : null);
    }
}
