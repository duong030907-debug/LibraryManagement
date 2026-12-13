package com.tdc.nhom6.doanjava1.service;

import com.tdc.nhom6.doanjava1.model.Book;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicLong;
import java.util.stream.Collectors;

@Service
public class BookService {
	private final Map<Long, Book> books = new ConcurrentHashMap<>();
	private final AtomicLong ids = new AtomicLong();

	public BookService() {
		// Demo borrowing records refer to the first five books by ID.
		seed("How to Win Friends and Influence People", "Dale Carnegie", "Kỹ năng",
				"Những nguyên tắc giao tiếp và xây dựng quan hệ.", 8, "Pocket Books", "9780671027032");
		seed("Cho Tôi Xin Một Vé Đi Tuổi Thơ", "Nguyễn Nhật Ánh", "Tiểu thuyết",
				"Câu chuyện tuổi thơ qua góc nhìn hồn nhiên.", 6, "NXB Trẻ", "9786041198418");
		seed("Clean Code", "Robert C. Martin", "Lập trình",
				"Hướng dẫn viết mã rõ ràng và dễ bảo trì.", 4, "Prentice Hall", "9780132350884");
		seed("A Brief History of Time", "Stephen Hawking", "Khoa học",
				"Khám phá vũ trụ và thời gian.", 3, "Bantam", "9780553380163");
		seed("Introduction to Algorithms", "Thomas H. Cormen, Charles E. Leiserson, Ronald L. Rivest, Clifford Stein",
				"Lập trình", "Giáo trình nền tảng về thuật toán, ấn bản thứ tư.", 5, "MIT Press", "9780262046305");
		seed("Effective Java", "Joshua Bloch", "Lập trình", "Các thực hành tốt khi phát triển ứng dụng Java.", 5, "Addison-Wesley", "9780134685991");
		seed("The Pragmatic Programmer", "David Thomas, Andrew Hunt", "Lập trình", "Kỹ năng và tư duy thực tế dành cho lập trình viên.", 4, "Addison-Wesley", "9780135957059");
		seed("Design Patterns", "Erich Gamma, Richard Helm, Ralph Johnson, John Vlissides", "Lập trình", "Các mẫu thiết kế hướng đối tượng phổ biến.", 3, "Addison-Wesley", "9780201633610");
		seed("Head First Java", "Kathy Sierra, Bert Bates, Trisha Gee", "Lập trình", "Giáo trình Java với ví dụ minh họa trực quan.", 4, "O’Reilly Media", "9781491910771");
		seed("Atomic Habits", "James Clear", "Kỹ năng", "Phương pháp xây dựng thói quen nhỏ và bền vững.", 6, "Avery", "9780735211292");
		seed("Deep Work", "Cal Newport", "Kỹ năng", "Rèn luyện khả năng tập trung trong công việc.", 4, "Grand Central Publishing", "9781455586691");
		seed("Thinking, Fast and Slow", "Daniel Kahneman", "Tâm lý", "Hai hệ thống tư duy và các thiên kiến nhận thức.", 3, "Farrar, Straus and Giroux", "9780374533557");
		seed("The Little Prince", "Antoine de Saint-Exupéry", "Tiểu thuyết", "Câu chuyện về tình bạn và những điều quan trọng trong cuộc sống.", 5, "Mariner Books", "9780156012195");
		seed("1984", "George Orwell", "Tiểu thuyết", "Tiểu thuyết về xã hội giám sát và quyền tự do.", 1, "Signet", "9780451524935");
	}

	private void seed(String t, String a, String c, String d, int n, String publisher, String isbn) {
		Book b = new Book(null, t, a, c, d, n);
		b.setPublisher(publisher);
		b.setIsbn(isbn);
		save(b);
	}

	public List<Book> findAll() {
		return books.values().stream().sorted(Comparator.comparing(Book::getId)).collect(Collectors.toList());
	}

	public List<Book> search(String q) {
		if (q == null || q.isBlank()) return findAll();
		String isbn = normalizeIsbn(q);
		String internalId = q.strip();
		if (internalId.startsWith("#")) internalId = internalId.substring(1).strip();
		String id = internalId;
		return findAll().stream().filter(b -> contains(b.getTitle(), q)
				|| contains(b.getAuthor(), q) || contains(b.getCategory(), q)
				|| isbn.equals(b.getIsbn()) || id.equals(b.getId().toString())).collect(Collectors.toList());
	}

	private boolean contains(String s, String q) {
		return s != null && s.toLowerCase().contains(q.toLowerCase().trim());
	}

	public List<Book> findByCategory(String c) {
		return findAll().stream().filter(b -> c.equalsIgnoreCase(b.getCategory())).collect(Collectors.toList());
	}

	public List<Book> findAvailable() {
		return findAll().stream().filter(Book::isAvailable).collect(Collectors.toList());
	}

	public Book findById(Long id) {
		return books.get(id);
	}

	public synchronized Book save(Book b) {
		if (b.getTitle() == null || b.getTitle().isBlank() || b.getAuthor() == null || b.getAuthor().isBlank())
			throw new IllegalArgumentException("Tiêu đề và tác giả không được để trống");
		String isbn = normalizeIsbn(b.getIsbn());
		if (!isValidIsbn(isbn))
			throw new IllegalArgumentException("Vui lòng nhập ISBN-13 hợp lệ của đúng ấn bản.");
		if (books.values().stream().anyMatch(existing -> isbn.equals(existing.getIsbn())
				&& !existing.getId().equals(b.getId())))
			throw new IllegalArgumentException("ISBN-13 này đã có trong kho sách.");
		b.setIsbn(isbn);
		if (b.getId() == null) {
			b.setId(ids.incrementAndGet());
			if (b.getTotalCopies() == null || b.getTotalCopies() < 1)
				b.setTotalCopies(1);
			b.setAvailableCopies(b.getTotalCopies());
		} else {
			Book old = books.get(b.getId());
			if (old == null)
				throw new IllegalArgumentException("Không tìm thấy sách");
			int borrowed = old.getTotalCopies() - old.getAvailableCopies();
			if (b.getTotalCopies() == null || b.getTotalCopies() < borrowed)
				throw new IllegalArgumentException("Số lượng bản không thể nhỏ hơn số bản đang được mượn");
			b.setAvailableCopies(b.getTotalCopies() - borrowed);
			if (b.getCoverImage() == null) {
				b.setCoverImage(old.getCoverImage());
				b.setCoverType(old.getCoverType());
			}
		}
		books.put(b.getId(), b);
		return b;
	}

	private static String normalizeIsbn(String value) {
		return value == null ? "" : value.replace("-", "").replaceAll("\\s+", "");
	}

	private static boolean isValidIsbn(String isbn) {
		if (!isbn.matches("97[89][0-9]{10}") || isbn.startsWith("9790"))
			return false;
		int sum = 0;
		for (int i = 0; i < isbn.length(); i++)
			sum += (isbn.charAt(i) - '0') * (i % 2 == 0 ? 1 : 3);
		return sum % 10 == 0;
	}

	public void update(Long id, Book b) {
		b.setId(id);
		save(b);
	}

	synchronized void delete(Long id) {
		Book b = books.get(id);
		if (b == null)
			throw new IllegalArgumentException("Không tìm thấy sách");
		if (!Objects.equals(b.getAvailableCopies(), b.getTotalCopies()))
			throw new IllegalStateException("Không thể xóa sách đã có lịch sử mượn trả");
		books.remove(id);
	}

	public void uploadCover(Long id, MultipartFile f) throws java.io.IOException {
		Book b = findById(id);
		if (b == null)
			throw new IllegalArgumentException("Không tìm thấy sách");
		b.setCoverImage(f.getBytes());
		b.setCoverType(f.getContentType());
	}

	public synchronized void changeAvailableCopies(Long id, int delta) {
		Book b = findById(id);
		if (b == null)
			throw new IllegalArgumentException("Không tìm thấy sách");
		int n = b.getAvailableCopies() + delta;
		if (n < 0 || n > b.getTotalCopies())
			throw new IllegalStateException("Không còn bản sách khả dụng");
		b.setAvailableCopies(n);
	}
}