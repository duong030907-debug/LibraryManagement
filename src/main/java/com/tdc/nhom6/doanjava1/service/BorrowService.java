package com.tdc.nhom6.doanjava1.service;

import com.tdc.nhom6.doanjava1.model.*;
import org.springframework.stereotype.Service;
import java.time.*;
import java.time.temporal.ChronoUnit;
import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class BorrowService {
	private final List<BorrowRecord> records = new ArrayList<>();
	private static final int BORROW_DAYS = 14;
	private static final BigDecimal DAILY_FINE = BigDecimal.valueOf(2000);
	private long nextId = 1;
	private final BookService books;
	private final AccountService accounts;

	public BorrowService(BookService b, AccountService a) {
		books = b;
		accounts = a;
		seedDemoRecords();
	}

	private void seedDemoRecords() {
		LocalDate today = LocalDate.now();
		seedRecord(2L, 1L, today.minusDays(2), today.plusDays(12), null, "ACTIVE", "Đang mượn");
		seedRecord(3L, 3L, today.minusDays(20), today.minusDays(6), null, "ACTIVE", "Quá hạn - cần nhắc trả");
		seedRecord(4L, 2L, today.minusDays(16), today.minusDays(2), today.minusDays(1), "RETURNED_LATE", "Đã trả trễ");
		seedRecord(5L, 5L, today.minusDays(8), today.plusDays(6), null, "ACTIVE", "Đang mượn");
		seedRecord(6L, 4L, today.minusDays(30), today.minusDays(16), today.minusDays(13), "RETURNED_LATE", "Đã thanh toán tiền phạt");
		seedRecord(2L, 3L, today.minusDays(40), today.minusDays(26), today.minusDays(28), "RETURNED", "Lịch sử mượn");
		seedRecord(3L, 1L, today.minusDays(5), today.plusDays(9), null, "ACTIVE", "Đang mượn");

		// Open loans, including both overdue and pending pickup.
		seedRecord(2L, 6L, today.minusDays(19), today.minusDays(5), null, "ACTIVE", "Quá hạn");
		seedRecord(7L, 8L, today.minusDays(1), today.plusDays(13), null, "ACTIVE", "Đang mượn");
		seedRecord(8L, 10L, today.minusDays(17), today.minusDays(3), null, "ACTIVE", "Quá hạn");
		seedRecord(9L, 11L, today.minusDays(3), today.plusDays(11), null, "ACTIVE", "Đang mượn");
		seedRecord(10L, 12L, today, today.plusDays(14), null, "ACTIVE", "Đang mượn");
		requestBorrow(2L, 7L, "Chờ lấy sách tại quầy");
		requestBorrow(5L, 9L, "Chờ xác nhận lấy sách");
		requestBorrow(11L, 14L, "Chờ lấy sách - bản cuối cùng");
		requestBorrow(12L, 13L, "Chờ lấy sách");

		// Completed loans make the demo reviewers eligible to rate the books.
		seedRecord(2L, 2L, today.minusDays(9), today.plusDays(5), today.minusDays(2), "RETURNED", "Đã trả đúng hạn");
		seedRecord(4L, 3L, today.minusDays(11), today.plusDays(3), today.minusDays(3), "RETURNED", "Đã trả đúng hạn");
		seedRecord(5L, 3L, today.minusDays(24), today.minusDays(10), today.minusDays(6), "RETURNED_LATE", "Chưa thanh toán");
		seedRecord(7L, 1L, today.minusDays(10), today.plusDays(4), today.minusDays(1), "RETURNED", "Đã trả đúng hạn");
		seedRecord(8L, 5L, today.minusDays(13), today.plusDays(1), today.minusDays(4), "RETURNED", "Đã trả đúng hạn");
		seedRecord(9L, 6L, today.minusDays(18), today.minusDays(4), today.minusDays(1), "RETURNED_LATE", "Đã thanh toán tiền phạt");
		seedRecord(10L, 7L, today.minusDays(8), today.plusDays(6), today.minusDays(2), "RETURNED", "Đã trả đúng hạn");
		seedRecord(11L, 10L, today.minusDays(7), today.plusDays(7), today.minusDays(1), "RETURNED", "Đã trả đúng hạn");
		seedRecord(12L, 11L, today.minusDays(12), today.plusDays(2), today.minusDays(4), "RETURNED", "Đã trả đúng hạn");
		seedRecord(13L, 13L, today.minusDays(12), today.plusDays(2), today.minusDays(3), "RETURNED", "Đã trả đúng hạn");

		// Keep the current month and three past months populated on any startup date.
		seedRecord(13L, 4L, today, today.plusDays(14), today, "RETURNED", "Đã trả trong ngày");
		for (int month = 1; month <= 3; month++) {
			YearMonth period = YearMonth.from(today).minusMonths(month);
			for (int week = 0; week < 4; week++) {
				for (int count = 0; count <= week % 3; count++) {
					LocalDate date = period.atDay(1 + week * 7 + count);
					seedRecord(4L + week, 1L + (month + week + count) % 13,
						date, date.plusDays(14), date.plusDays(3), "RETURNED", "Lịch sử demo");
				}
			}
		}
	}

	private void seedRecord(Long accountId, Long bookId, LocalDate borrowed, LocalDate due, LocalDate returned, String status, String notes) {
		Account account = accounts.findById(accountId);
		Book book = books.findById(bookId);
		if (account == null || book == null) return;
		BorrowRecord record = new BorrowRecord();
		record.setId(nextId++);
		record.setAccount(account);
		record.setBook(book);
		record.setBorrowDate(borrowed);
		record.setDueDate(due);
		record.setReturnDate(returned);
		record.setStatus(status);
		record.setNotes(notes);
		if ("RETURNED_LATE".equals(status)) {
			long days = Math.max(1, ChronoUnit.DAYS.between(due, returned));
			record.setFineAmount(DAILY_FINE.multiply(BigDecimal.valueOf(days)));
			record.setFinePaid(notes.startsWith("Đã thanh toán"));
		}
		if ("RETURNED".equals(status)) record.setFinePaid(true);
		if ("ACTIVE".equals(status)) books.changeAvailableCopies(bookId, -1);
		if ("ACTIVE".equals(status)) record.setReturnCode(newCode());
		records.add(record);
	}

	public synchronized BorrowRecord requestBorrow(Long aid, Long bid, String notes) {
		Account a = accounts.findById(aid);
		Book b = books.findById(bid);
		if (a == null || !a.isActive())
			throw new IllegalArgumentException("Không tìm thấy tài khoản");
		if (b == null)
			throw new IllegalArgumentException("Không tìm thấy sách");
		if (b.getAvailableCopies() <= 0)
			throw new IllegalStateException("Sách hiện không còn bản để mượn");
		if (records.stream().anyMatch(
				r -> r.getAccountId().equals(aid) && r.getBookId().equals(bid) && ("ACTIVE".equals(r.getStatus()) || r.isPending())))
			throw new IllegalStateException("Bạn đang mượn cuốn sách này rồi");
		String pickupCode = newCode();
		books.changeAvailableCopies(bid, -1);
		BorrowRecord r = new BorrowRecord();
		r.setId(nextId++);
		r.setAccount(a);
		r.setBook(b);
		r.setBorrowDate(LocalDate.now());
		r.setStatus("PENDING");
		r.setPickupCode(pickupCode);
		r.setNotes(notes);
		records.add(r);
		return r;
	}

	public synchronized void confirmPickup(Long id, String code) {
		BorrowRecord r = require(id);
		if (!r.isPending() || code == null || !code.equals(r.getPickupCode()))
			throw new IllegalArgumentException("Mã lấy sách không hợp lệ");
		String returnCode = newCode();
		r.setStatus("ACTIVE");
		r.setBorrowDate(LocalDate.now());
		r.setDueDate(LocalDate.now().plusDays(BORROW_DAYS));
		r.setPickupCode(null);
		r.setReturnCode(returnCode);
	}

	public synchronized List<BorrowRecord> findPending() {
		return findAll().stream().filter(BorrowRecord::isPending).collect(Collectors.toList());
	}

	public synchronized BorrowRecord borrow(Book b, Account a) {
		return requestBorrow(a.getId(), b.getId(), null);
	}

	private final java.security.SecureRandom codeRandom = new java.security.SecureRandom();

	private String newCode() {
		Set<String> used = new HashSet<>();
		for (BorrowRecord r : records) {
			if (r.getPickupCode() != null) used.add(r.getPickupCode());
			if (r.getReturnCode() != null) used.add(r.getReturnCode());
		}
		if (used.size() >= 90000)
			throw new IllegalStateException("Không còn mã giao dịch khả dụng");
		String code;
		do {
			code = String.valueOf(10000 + codeRandom.nextInt(90000));
		} while (used.contains(code));
		return code;
	}

	public synchronized BorrowRecord updateByCode(String code) {
		if (code == null || !code.matches("[0-9]{5}"))
			throw new IllegalArgumentException("Vui lòng nhập mã gồm 5 chữ số");
		BorrowRecord match = null;
		for (BorrowRecord r : records) {
			if ((r.isPending() && code.equals(r.getPickupCode()))
					|| ("ACTIVE".equals(r.getStatus()) && code.equals(r.getReturnCode()))) {
				if (match != null)
					throw new IllegalStateException("Mã bị trùng. Vui lòng chọn phiếu mượn để xác nhận.");
				match = r;
			}
		}
		if (match == null)
			throw new IllegalArgumentException("Mã không hợp lệ hoặc đã được sử dụng");
		if (match.isPending()) {
			confirmPickup(match.getId(), code);
			return match;
		}
		return returnBook(match.getId(), code);
	}

	public synchronized BorrowRecord returnBook(Long id, String code) {
		BorrowRecord r = require(id);
		if (!"ACTIVE".equals(r.getStatus()))
			throw new IllegalStateException("Phiếu mượn này đã được đóng");
		if (code == null || !code.equals(r.getReturnCode())) throw new IllegalArgumentException("Mã trả sách không hợp lệ");
		LocalDate today = LocalDate.now();
		r.setReturnCode(null);
		r.setReturnDate(today);
		long days = Math.max(0, ChronoUnit.DAYS.between(r.getDueDate(), today));
		r.setFineAmount(DAILY_FINE.multiply(BigDecimal.valueOf(days)));
		r.setStatus(days > 0 ? "RETURNED_LATE" : "RETURNED");
		r.setFinePaid(days == 0);
		books.changeAvailableCopies(r.getBookId(), 1);
		return r;
	}

	public synchronized List<BorrowRecord> search(Account account, boolean openOnly, String query) {
		String q = query == null ? "" : query.trim().toLowerCase(Locale.ROOT).replaceFirst("^#", "");
		return findAll().stream().filter(r -> account.canManage() || r.getAccountId().equals(account.getId()))
			.filter(r -> !openOnly || r.isPending() || "ACTIVE".equals(r.getStatus()))
			.filter(r -> q.isEmpty() || r.getBookTitle().toLowerCase(Locale.ROOT).contains(q) || r.getAccountName().toLowerCase(Locale.ROOT).contains(q) || r.getId().toString().equals(q) || q.equals(r.getPickupCode()) || q.equals(r.getReturnCode()))
			.collect(Collectors.toList());
	}


	public synchronized void updateDueDate(Long id, LocalDate dueDate, String notes) {
		BorrowRecord r = require(id);
		if (!"ACTIVE".equals(r.getStatus())) throw new IllegalStateException("Chỉ sửa được phiếu đang mượn");
		if (dueDate == null || dueDate.isBefore(r.getBorrowDate())) throw new IllegalArgumentException("Hạn trả không hợp lệ");
		r.setDueDate(dueDate);
		r.setNotes(notes);
	}

	public synchronized void deleteRecord(Long id) {
		BorrowRecord r = require(id);
		if ("ACTIVE".equals(r.getStatus()) || r.isPending()) books.changeAvailableCopies(r.getBookId(), 1);
		records.remove(r);
	}

	public synchronized void payFine(Long id) {
		BorrowRecord r = require(id);
		if (r.isFinePaid() || r.getFineAmount().signum() == 0)
			throw new IllegalStateException("Không có khoản phạt cần thanh toán");
		r.setFinePaid(true);
	}

	public synchronized BorrowRecord findById(Long id) {
		return records.stream().filter(r -> r.getId().equals(id)).findFirst().orElse(null);
	}

	private BorrowRecord require(Long id) {
		BorrowRecord r = findById(id);
		if (r == null)
			throw new IllegalArgumentException("Không tìm thấy phiếu mượn");
		return r;
	}

	public synchronized void deleteBook(Long id) {
		if (hasHistory(id))
			throw new IllegalStateException("Không thể xóa sách đã có lịch sử mượn trả");
		books.delete(id);
	}

	private boolean hasHistory(Long id) {
		return records.stream().anyMatch(r -> r.getBookId().equals(id));
	}

	public synchronized List<BorrowRecord> findAll() {
		return records.stream().sorted(Comparator.comparing(BorrowRecord::getId).reversed())
				.collect(Collectors.toList());
	}

	public synchronized List<BorrowRecord> findActive() {
		return findAll().stream().filter(r -> "ACTIVE".equals(r.getStatus())).collect(Collectors.toList());
	}

	public synchronized List<BorrowRecord> findOpenByAccount(Long id) {
		return findByAccount(id).stream().filter(r -> r.isPending() || "ACTIVE".equals(r.getStatus())).collect(Collectors.toList());
	}

	public synchronized List<BorrowRecord> findActiveByAccount(Long id) {
		return findActive().stream().filter(r -> r.getAccountId().equals(id)).collect(Collectors.toList());
	}

	public synchronized List<BorrowRecord> findByAccount(Long id) {
		return findAll().stream().filter(r -> r.getAccountId().equals(id)).collect(Collectors.toList());
	}

	public BigDecimal estimateFine(BorrowRecord record) {
		return DAILY_FINE.multiply(BigDecimal.valueOf(record.getOverdueDays()));
	}

	public synchronized List<BorrowRecord> findOverdue() {
		return findActive().stream().filter(BorrowRecord::isOverdue).collect(Collectors.toList());
	}

	public synchronized Set<Long> findActiveBookIds(Long id) {
		return findByAccount(id).stream().filter(r -> r.isPending() || "ACTIVE".equals(r.getStatus())).map(BorrowRecord::getBookId).collect(Collectors.toSet());
	}

	public synchronized List<Map<String, Object>> mostBorrowed(int n) {
		Map<Long, Long> counts = findAll().stream().filter(r -> !r.isPending())
				.collect(Collectors.groupingBy(BorrowRecord::getBookId, Collectors.counting()));
		return counts.entrySet().stream().sorted(Map.Entry.<Long, Long>comparingByValue().reversed()).limit(n)
				.map(e -> {
					Book b = books.findById(e.getKey());
					Map<String, Object> m = new HashMap<>();
					m.put("bookId", e.getKey());
					m.put("title", b.getTitle());
					m.put("author", b.getAuthor());
					m.put("borrowCount", e.getValue());
					return m;
				}).collect(Collectors.toList());
	}

    public synchronized List<Map<String, Object>> weeklyBorrowCounts(YearMonth month) {
        int weeks = (month.lengthOfMonth() + 6) / 7;
        long[] counts = new long[weeks];
        for (BorrowRecord r : records) {
            LocalDate date = r.getBorrowDate();
            if (!r.isPending() && date != null && YearMonth.from(date).equals(month))
                counts[(date.getDayOfMonth() - 1) / 7]++;
        }
        long max = Math.max(1, Arrays.stream(counts).max().orElse(0));
        List<Map<String, Object>> result = new ArrayList<>();
        for (int i = 0; i < weeks; i++) {
            Map<String, Object> week = new HashMap<>();
            week.put("label", "Tuần " + (i + 1));
            week.put("days", (i * 7 + 1) + "–" + Math.min((i + 1) * 7, month.lengthOfMonth()));
            week.put("count", counts[i]);
            week.put("percent", Math.round(100.0 * counts[i] / max));
            result.add(week);
        }
        return result;
    }

	public synchronized long countBorrowedThisMonth() {
		return findAll().stream().filter(r -> !r.isPending() && YearMonth.from(r.getBorrowDate()).equals(YearMonth.now())).count();
	}

	public synchronized long countReturnedThisMonth() {
		return findAll().stream()
				.filter(r -> r.getReturnDate() != null && YearMonth.from(r.getReturnDate()).equals(YearMonth.now()))
				.count();
	}

	public synchronized BigDecimal finesCollected() {
		return records.stream().filter(BorrowRecord::isFinePaid).map(BorrowRecord::getFineAmount)
				.reduce(BigDecimal.ZERO, BigDecimal::add);
	}
}