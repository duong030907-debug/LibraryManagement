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
		seedDocument("Hướng dẫn sử dụng thư viện", "Phòng Thư viện", "Quy định mượn, trả và sử dụng tài liệu.", "GUIDE");
		seedDocument("Nội quy phòng đọc", "Ban quản lý thư viện", "Các quy định dành cho bạn đọc tại phòng đọc.", "POLICY");
		seedDocument("Đề cương Java cơ bản", "Bộ môn Công nghệ thông tin", "Tài liệu tham khảo về Java, OOP và collections.", "STUDY");
		seedDocument("Hướng dẫn cấu trúc dữ liệu", "Khoa Công nghệ thông tin", "Tổng quan danh sách, ngăn xếp, hàng đợi và cây.", "STUDY");
	}

	private void seedDocument(String title, String author, String description, String type) {
		DigitalDocument document = new DigitalDocument();
		document.setId(ids.incrementAndGet());
		document.setTitle(title);
		document.setAuthor(author);
		document.setDescription(description);
		document.setDocumentType(type);
		document.setFileName("demo-" + document.getId() + ".pdf");
		byte[] data = ("%PDF-1.1\\n% Demo document: " + title + "\\n%%EOF").getBytes(java.nio.charset.StandardCharsets.US_ASCII);
		document.setFileData(data);
		document.setContentType("application/pdf");
		document.setFileSize((long) data.length);
		document.setDownloadCount(0L);
		docs.put(document.getId(), document);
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