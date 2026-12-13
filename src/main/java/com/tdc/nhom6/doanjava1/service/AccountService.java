package com.tdc.nhom6.doanjava1.service;

import com.tdc.nhom6.doanjava1.model.Account;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class AccountService {
	private final Map<Long, Account> accounts = new ConcurrentHashMap<>();
	private final AtomicLong ids = new AtomicLong();
	private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

	public AccountService() {
		Account a = new Account(ids.incrementAndGet(), "admin", encoder.encode("admin123"), "Library Administrator",
				"ADMIN");
		a.setEmail("admin@library.local");
		accounts.put(a.getId(), a);
		Account b = new Account(ids.incrementAndGet(), "user", encoder.encode("user123"), "Nguyễn Văn An", "STUDENT");
		b.setEmail("user@library.local");
		accounts.put(b.getId(), b);
		seedAccount("librarian", "librarian123", "Trần Thị Bình", "librarian@library.local", "LIBRARIAN");
		seedAccount("student01", "student123", "Lê Minh Anh", "minhanh@library.local", "STUDENT");
		seedAccount("student02", "student123", "Phạm Quốc Bảo", "quocbao@library.local", "STUDENT");
		seedAccount("student03", "student123", "Võ Thu Hà", "thuha@library.local", "STUDENT");
		seedAccount("student04", "student123", "Đặng Hoàng Long", "hoanglong@library.local", "STUDENT");
		seedAccount("student05", "student123", "Nguyễn Thảo Linh", "thaolinh@library.local", "STUDENT");
		seedAccount("student06", "student123", "Trần Đức Minh", "ducminh@library.local", "STUDENT");
		seedAccount("student07", "student123", "Hoàng Gia Hân", "giahan@library.local", "STUDENT");
		seedAccount("student08", "student123", "Bùi Khánh Nam", "khanhnam@library.local", "STUDENT");
		seedAccount("student09", "student123", "Đỗ Ngọc Mai", "ngocmai@library.local", "STUDENT");
		seedAccount("student10", "student123", "Lý Thanh Tùng", "thanhtung@library.local", "STUDENT");
		seedAccount("student11", "student123", "Phan Minh Châu", "minhchau@library.local", "STUDENT");
		seedAccount("student12", "student123", "Vũ Nhật Quang", "nhatquang@library.local", "STUDENT");
		// Demo inactive account; no active loans.
		accounts.get(ids.get()).setActive(false);
	}

	private void seedAccount(String username, String password, String fullName, String email, String role) {
		Account account = new Account(ids.incrementAndGet(), username, encoder.encode(password), fullName, role);
		account.setEmail(email);
		accounts.put(account.getId(), account);
	}

	public synchronized Account register(String u, String p, String n) {
		return register(u, p, n, null);
	}

	public synchronized Account register(String u, String p, String n, String email) {
		if (u == null || u.trim().length() < 3 || u.trim().length() > 50)
			throw new IllegalArgumentException("Tên đăng nhập phải từ 3 đến 50 ký tự");
		if (p == null || p.length() < 6)
			throw new IllegalArgumentException("Mật khẩu phải có ít nhất 6 ký tự");
		if (n == null || n.isBlank())
			throw new IllegalArgumentException("Họ tên không được để trống");
		final String username = u.trim();
		if (accounts.values().stream().anyMatch(a -> a.getUsername().equalsIgnoreCase(username)))
			throw new IllegalArgumentException("Tên đăng nhập đã tồn tại");
		if (email != null && !email.isBlank()
				&& accounts.values().stream().anyMatch(a -> email.equalsIgnoreCase(a.getEmail())))
			throw new IllegalArgumentException("Email đã được sử dụng");
		Account a = new Account(ids.incrementAndGet(), username, encoder.encode(p), n.trim(), "STUDENT");
		a.setEmail(email);
		accounts.put(a.getId(), a);
		return a;
	}

	public Account authenticate(String u, String p) {
		if (u == null || p == null)
			return null;
		return accounts.values().stream().filter(a -> a.isActive() && a.getUsername().equalsIgnoreCase(u.trim())
				&& encoder.matches(p, a.getPasswordHash())).findFirst().orElse(null);
	}

	public Account findById(Long id) {
		return accounts.get(id);
	}

	public List<Account> findAll() {
		return accounts.values().stream().sorted(Comparator.comparing(Account::getId))
				.collect(java.util.stream.Collectors.toList());
	}

	public synchronized void promote(Long id) {
		Account a = require(id);
		if (a.isAdmin())
			throw new IllegalArgumentException("Không thể thay đổi quyền ADMIN");
		a.setRole("LIBRARIAN");
	}

	public synchronized void demote(Long id) {
		Account a = require(id);
		if (a.isAdmin())
			throw new IllegalArgumentException("Không thể hạ cấp ADMIN");
		a.setRole("STUDENT");
	}

	public synchronized void delete(Long id) {
		Account a = require(id);
		if (a.isAdmin())
			throw new IllegalArgumentException("Không thể vô hiệu hóa ADMIN");
		a.setActive(false);
	}

	public synchronized void activate(Long id) {
		Account a = require(id);
		a.setActive(true);
	}


	public synchronized Account createByAdmin(String username, String password, String fullName, String email, String role) {
		if (!Arrays.asList("STUDENT", "LIBRARIAN", "ADMIN").contains(role)) throw new IllegalArgumentException("Vai trò không hợp lệ");
		Account a = register(username, password, fullName, email);
		setRole(a, role);
		return a;
	}

	public synchronized Account updateByAdmin(Long id, String fullName, String email, String password, String role) {
		Account a = require(id);
		if (fullName == null || fullName.isBlank()) throw new IllegalArgumentException("Họ tên không được để trống");
		if (email != null && !email.isBlank() && accounts.values().stream().anyMatch(x -> !x.getId().equals(id) && email.equalsIgnoreCase(x.getEmail())))
			throw new IllegalArgumentException("Email đã được sử dụng");
		if (password != null && !password.isBlank()) {
			if (password.length() < 6) throw new IllegalArgumentException("Mật khẩu phải có ít nhất 6 ký tự");
			a.setPasswordHash(encoder.encode(password));
		}
		a.setFullName(fullName.trim());
		a.setEmail(email == null || email.isBlank() ? null : email.trim());
		setRole(a, role);
		return a;
	}

	private void setRole(Account a, String role) {
		if (!Arrays.asList("STUDENT", "LIBRARIAN", "ADMIN").contains(role))
			throw new IllegalArgumentException("Vai trò không hợp lệ");
		if (a.isAdmin() && !"ADMIN".equals(role) && accounts.values().stream().filter(Account::isAdmin).count() <= 1)
			throw new IllegalStateException("Không thể hạ cấp ADMIN cuối cùng");
		a.setRole(role);
	}

	private Account require(Long id) {
		Account a = findById(id);
		if (a == null)
			throw new IllegalArgumentException("Không tìm thấy tài khoản");
		return a;
	}
}