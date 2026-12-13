package com.tdc.nhom6.doanjava1.service;

import com.tdc.nhom6.doanjava1.model.*;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.util.*;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class DocumentService {
	private final Map<Long, DigitalDocument> docs = new LinkedHashMap<>();
	private final AtomicLong ids = new AtomicLong();

	public DocumentService() {
		seedDocument("Hướng dẫn sử dụng thư viện", "Phòng Thư viện", "Quy định mượn, trả và sử dụng tài liệu.", "OTHER");
		seedDocument("Nội quy phòng đọc", "Ban quản lý thư viện", "Các quy định dành cho bạn đọc tại phòng đọc.", "OTHER");
		seedDocument("Đề cương Java cơ bản", "Bộ môn Công nghệ thông tin", "Tài liệu tham khảo về Java, OOP và collections.", "TEXTBOOK");
		seedDocument("Hướng dẫn cấu trúc dữ liệu", "Khoa Công nghệ thông tin", "Tổng quan danh sách, ngăn xếp, hàng đợi và cây.", "TEXTBOOK");
		seedDocument("Nhập môn cơ sở dữ liệu", "Khoa Công nghệ thông tin", "Mô hình quan hệ, SQL và chuẩn hóa dữ liệu.", "TEXTBOOK");
		seedDocument("Giáo trình lập trình web", "Bộ môn Lập trình", "HTML, CSS, HTTP và mô hình MVC.", "TEXTBOOK");
		seedDocument("Báo cáo xây dựng hệ thống thư viện", "Nhóm demo", "Mô hình chức năng và thiết kế hệ thống quản lý thư viện.", "THESIS");
		seedDocument("Báo cáo khảo sát trải nghiệm bạn đọc", "Nhóm demo", "Khảo sát giả lập về trải nghiệm sử dụng thư viện.", "THESIS");
		seedDocument("Hướng dẫn trích dẫn tài liệu", "Phòng Thư viện", "Nguyên tắc trình bày tài liệu tham khảo.", "OTHER");
	}

	private void seedDocument(String title, String author, String description, String type) {
		DigitalDocument document = new DigitalDocument();
		document.setId(ids.incrementAndGet());
		document.setTitle(title);
		document.setAuthor(author);
		document.setDescription(description);
		document.setDocumentType(type);
		document.setFileName("demo-" + document.getId() + ".pdf");
		byte[] data = createDemoPdf(title, description);
		document.setFileData(data);
		document.setContentType("application/pdf");
		document.setFileSize((long) data.length);
		document.setDownloadCount((document.getId() * 7 + 3) % 31);
		document.setUploadedAt(java.time.LocalDateTime.now().minusDays(document.getId() * 2));
		docs.put(document.getId(), document);
	}

	private byte[] createDemoPdf(String title, String description) {
		// The built-in PDF font is ASCII-only; transliterate demo text before computing offsets.
		String safeTitle = pdfText(title);
		String safeDescription = pdfText(description);
		String stream = "BT /F1 16 Tf 50 780 Td (" + safeTitle + ") Tj /F1 11 Tf 0 -28 Td (" + safeDescription + ") Tj ET";
		String[] objects = {
			"<< /Type /Catalog /Pages 2 0 R >>",
			"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
			"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
			"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
			"<< /Length " + stream.length() + " >>\nstream\n" + stream + "\nendstream"
		};
		StringBuilder pdf = new StringBuilder("%PDF-1.4\n");
		List<Integer> offsets = new ArrayList<>();
		for (int i = 0; i < objects.length; i++) {
			offsets.add(pdf.length());
			pdf.append(i + 1).append(" 0 obj\n").append(objects[i]).append("\nendobj\n");
		}
		int xref = pdf.length();
		pdf.append("xref\n0 ").append(objects.length + 1).append("\n0000000000 65535 f \n");
		for (Integer offset : offsets) pdf.append(String.format(Locale.ROOT, "%010d 00000 n \n", offset));
		pdf.append("trailer\n<< /Size ").append(objects.length + 1).append(" /Root 1 0 R >>\nstartxref\n").append(xref).append("\n%%EOF");
		return pdf.toString().getBytes(java.nio.charset.StandardCharsets.US_ASCII);
	}

	private String pdfText(String text) {
		return java.text.Normalizer.normalize(text, java.text.Normalizer.Form.NFD)
			.replaceAll("\\p{M}+", "").replace('đ', 'd').replace('Đ', 'D')
			.replaceAll("[^\\x20-\\x7E]", "?")
			.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)");
	}

	public synchronized DigitalDocument upload(MultipartFile f, String title, String author, String description,
			String type, Long uploader) throws java.io.IOException {
		if (f == null || f.isEmpty())
			throw new IllegalArgumentException("Vui lòng chọn file");
		if (f.getSize() > 50L * 1024 * 1024)
			throw new IllegalArgumentException("File vượt quá 50MB");
		String name = f.getOriginalFilename() == null ? "document" : f.getOriginalFilename();
		String low = name.toLowerCase();
		if (!(low.endsWith(".pdf") || low.endsWith(".doc") || low.endsWith(".docx")))
			throw new IllegalArgumentException("Chỉ hỗ trợ PDF, DOC, DOCX");
		DigitalDocument d = new DigitalDocument();
		d.setId(ids.incrementAndGet());
		d.setTitle(title);
		d.setAuthor(author);
		d.setDescription(description);
		d.setDocumentType(type == null ? "OTHER" : type);
		d.setFileName(name);
		d.setFileData(f.getBytes());
		d.setContentType(f.getContentType());
		d.setFileSize(f.getSize());
		d.setDownloadCount(0L);
		docs.put(d.getId(), d);
		return d;
	}

	public synchronized List<DigitalDocument> findAll() {
		return new ArrayList<>(docs.values());
	}

	public synchronized DigitalDocument findById(Long id) {
		return docs.get(id);
	}


	public synchronized DigitalDocument update(Long id, String title, String author, String description, String type,
			MultipartFile replacement) throws java.io.IOException {
		DigitalDocument d = docs.get(id);
		if (d == null) throw new IllegalArgumentException("Không tìm thấy tài liệu");
		if (title == null || title.isBlank()) throw new IllegalArgumentException("Tiêu đề không được để trống");
		d.setTitle(title.trim());
		d.setAuthor(author);
		d.setDescription(description);
		d.setDocumentType(type == null || type.isBlank() ? "OTHER" : type);
		if (replacement != null && !replacement.isEmpty()) {
			String name = replacement.getOriginalFilename() == null ? "document" : replacement.getOriginalFilename();
			String low = name.toLowerCase();
			if (!(low.endsWith(".pdf") || low.endsWith(".doc") || low.endsWith(".docx")))
				throw new IllegalArgumentException("Chỉ hỗ trợ PDF, DOC, DOCX");
			if (replacement.getSize() > 50L * 1024 * 1024) throw new IllegalArgumentException("File vượt quá 50MB");
			d.setFileName(name);
			d.setFileData(replacement.getBytes());
			d.setContentType(replacement.getContentType());
			d.setFileSize(replacement.getSize());
		}
		return d;
	}

	public synchronized void delete(Long id) {
		docs.remove(id);
	}

	public synchronized void incrementDownload(Long id) {
		DigitalDocument d = docs.get(id);
		if (d != null)
			d.setDownloadCount(d.getDownloadCount() + 1);
	}
}