<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Tài Khoản Người Dùng" scope="request" />
<c:set var="activeAdminPage" value="users" scope="request" />
<!DOCTYPE html>
<html lang="vi" data-bs-theme="light">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${pageTitle}— Thư Viện Sách</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet"
	href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap">
<link rel="stylesheet"
	href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/static/app.css?v=20261129-admin-layout">
</head>
<body>
	<div class="app">
		<header class="header">
			<div class="nav-container">
				<a class="brand" href="${pageContext.request.contextPath}/books"><span
					class="brand-icon"><i class="bi bi-book-half"></i></span><span>Thư
						Viện<span class="brand-light"> Sách</span>
				</span></a>
				<button class="mobile-toggle" type="button"
					aria-label="Mở điều hướng" onclick="toggleMobileNav()">
					<i class="bi bi-list"></i>
				</button>
				<nav class="main-nav" id="mainNav">
					<a href="${pageContext.request.contextPath}/books" class="nav-link"><i
						class="bi bi-journals"></i>Sách</a><a
						href="${pageContext.request.contextPath}/documents"
						class="nav-link"><i class="bi bi-file-earmark-text"></i>Tài
						liệu số</a>
					<c:if test="${sessionScope.currentUser != null}">
						<a href="${pageContext.request.contextPath}/borrow/active"
							class="nav-link"><i class="bi bi-bookmark-check"></i>Đang
							mượn</a>
						<a href="${pageContext.request.contextPath}/borrow/history"
							class="nav-link"><i class="bi bi-clock-history"></i>Lịch sử</a>
						<c:if test="${sessionScope.currentUser.canManage()}">
							<a href="${pageContext.request.contextPath}/admin"
								class="nav-link"><i class="bi bi-grid"></i>Trung tâm quản
								trị</a>
						</c:if>
					</c:if>
				</nav>
				<div class="account dropdown">
					<c:choose>
						<c:when test="${sessionScope.currentUser != null}">
							<button type="button" class="account-button"
								onclick="toggleDropdown('accountDropdown', event)">
								<span class="avatar" aria-hidden="true"><i class="bi bi-person-fill"></i></span><span
									class="account-info"><strong>${sessionScope.currentUser.fullName}</strong><small>${sessionScope.currentUser.role}</small></span><i
									class="bi bi-chevron-down"></i>
							</button>
							<div class="dropdown-menu right" id="accountDropdown">
								<a href="${pageContext.request.contextPath}/profile"><i
									class="bi bi-person"></i>Tài khoản</a><a
									href="${pageContext.request.contextPath}/logout"><i
									class="bi bi-box-arrow-right"></i>Đăng xuất</a>
							</div>
						</c:when>
						<c:otherwise>
							<a href="${pageContext.request.contextPath}/login"
								class="button light">Đăng nhập</a>
							<a href="${pageContext.request.contextPath}/register"
								class="button primary">Đăng ký</a>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</header>

		<main class="admin-shell">
			<aside class="admin-sidebar">
				<div class="admin-sidebar-label">WORKSPACE</div>
				<a
					class="admin-side-link ${activeAdminPage eq 'overview' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin"><i
					class="bi bi-grid-1x2"></i><span>Tổng quan</span></a>
				<div class="admin-sidebar-label">QUẢN LÝ THƯ VIỆN</div>
				<a
					class="admin-side-link ${activeAdminPage eq 'books' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/users"><i
					class="bi bi-book"></i><span>Kho sách</span></a> <a
					class="admin-side-link ${activeAdminPage eq 'borrowing' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/borrowing"><i
					class="bi bi-arrow-left-right"></i><span>Mượn và trả</span>
				<c:if test="${overdueCount gt 0}">
						<span class="admin-side-count">${overdueCount}</span>
					</c:if></a> <a
					class="admin-side-link ${activeAdminPage eq 'users' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/users"><i
					class="bi bi-people"></i><span>Người dùng</span></a> <a
					class="admin-side-link ${activeAdminPage eq 'documents' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/documents"><i
					class="bi bi-file-earmark-text"></i><span>Tài liệu số</span></a>
				<div class="admin-sidebar-label">PHÂN TÍCH</div>
				<a
					class="admin-side-link ${activeAdminPage eq 'reports' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/reports"><i
					class="bi bi-graph-up-arrow"></i><span>Báo cáo</span></a>
				<div class="admin-sidebar-bottom">
					<a href="${pageContext.request.contextPath}/books"><i
						class="bi bi-arrow-left"></i> Về trang thư viện</a>
				</div>
			</aside>
			<div class="admin-content">
				<div class="admin-content-top">
					<div>
						<span class="eyebrow">LIBRARY CONTROL CENTER</span>
						<h1>${empty editBook ? 'Thêm sách mới' : 'Chỉnh sửa sách'}</h1>
						<p>${empty editBook ? 'Nhập thông tin để thêm đầu sách vào thư viện.' : 'Cập nhật thông tin đầu sách trong thư viện.'}</p>
					</div>
					<span class="pill blue"><i class="bi bi-shield-check"></i> ${account.role}</span>
				</div>
				<section class="admin-section">
					<div class="admin-section-head">
						<div><div class="eyebrow">THÔNG TIN SÁCH</div><h2>Thông tin đầu sách</h2></div>
						<a class="button secondary" href="${pageContext.request.contextPath}/admin/books"><i class="bi bi-arrow-left"></i> Về danh mục</a>
					</div>
					<div class="admin-panel" style="max-width:900px">
						<form action="${pageContext.request.contextPath}${empty editBook ? '/admin/books/create' : '/admin/books/'.concat(editBook.id).concat('/update')}" method="post" class="edit-form">
							<div class="admin-form-grid">
								<label class="wide">Tên sách *<input name="title" required value="${fn:escapeXml(editBook.title)}" placeholder="Tên sách" /></label>
								<label>Tác giả *<input name="author" required value="${fn:escapeXml(editBook.author)}" placeholder="Tác giả" /></label>
								<label>Thể loại<input name="category" value="${fn:escapeXml(editBook.category)}" placeholder="Thể loại" /></label>
								<label>Nhà xuất bản<input name="publisher" value="${fn:escapeXml(editBook.publisher)}" /></label>
								<label>Năm xuất bản<input type="number" name="publishYear" value="${editBook.publishYear}" /></label>
								<label>Số lượng bản *<input type="number" name="totalCopies" min="1" required value="${empty editBook.totalCopies ? 1 : editBook.totalCopies}" /></label>
								<label class="wide">Đường dẫn ảnh bìa<input type="url" name="imagePath" value="${fn:escapeXml(editBook.imagePath)}" placeholder="https://example.com/book-cover.jpg" /><small class="field-help">Để trống để dùng bìa mặc định.</small></label>
								<label class="wide">Mô tả<textarea name="description" rows="4"><c:out value="${editBook.description}" /></textarea></label>
							</div>
							<div class="form-actions">
								<a class="button secondary" href="${pageContext.request.contextPath}/admin/books">Hủy</a>
								<button class="button primary" type="submit"><i class="bi bi-check-lg"></i> ${empty editBook ? 'Thêm sách' : 'Lưu thay đổi'}</button>
							</div>
						</form>
						<c:if test="${not empty editBook}">
							<hr style="border:0;border-top:1px solid var(--border);margin:24px 0" />
							<h3>Ảnh bìa: <c:out value="${editBook.title}" /></h3>
							<form action="${pageContext.request.contextPath}/books/${editBook.id}/cover" method="post" enctype="multipart/form-data" class="edit-form">
								<label>Chọn ảnh bìa<input type="file" name="file" accept="image/*" required /></label>
								<button class="button secondary" type="submit"><i class="bi bi-image"></i> Tải ảnh bìa lên</button>
							</form>
						</c:if>
					</div>
				</section>
			</div>
			</div>
		</main>
		<footer class="footer">
			<div>
				<span><i class="bi bi-book-half"></i> Thư Viện Sách</span>
				<p>Kết nối tri thức. Nuôi dưỡng tương lai.</p>
			</div>
			<p>
				Created by <strong>Ngô Đức Hải</strong><span
					class="footer-separator"> · </span>24211TT2856
			</p>
			<span class="footer-year">© 2026 Thư Viện Sách</span>
		</footer>
	</div>
	<script src="${pageContext.request.contextPath}/static/app.js"></script>
</body>
</html><section class="admin-section"><div class="admin-section-head"><div><div class="eyebrow">TÀI KHOẢN & PHÂN QUYỀN</div><h2>${empty editUser ? 'Tạo tài khoản' : 'Sửa tài khoản'}</h2></div><a class="button secondary" href="${pageContext.request.contextPath}/admin/users">Quay lại danh sách</a></div><c:if test="${account.admin}">
						<div class="admin-panel" style="margin-bottom:16px">
							<h3>${empty editUser ? 'Tạo tài khoản' : 'Sửa tài khoản'}</h3>
							<form method="post" class="edit-form" action="${pageContext.request.contextPath}${empty editUser ? '/admin/users/create' : '/admin/users/'.concat(editUser.id).concat('/update')}">
								<div class="admin-form-grid">
									<label>Tên đăng nhập<input name="username" required minlength="3" maxlength="50" ${not empty editUser ? 'readonly' : ''} value="${fn:escapeXml(editUser.username)}" /></label>
									<label>Họ tên<input name="fullName" required value="${fn:escapeXml(editUser.fullName)}" /></label>
									<label>Email<input type="email" name="email" value="${fn:escapeXml(editUser.email)}" /></label>
									<label>Mật khẩu<input type="password" name="password" ${empty editUser ? 'required minlength="6"' : 'minlength="6"'} placeholder="${empty editUser ? 'Ít nhất 6 ký tự' : 'Để trống nếu giữ nguyên'}" /></label>
									<label>Vai trò<select name="role"><option value="STUDENT" ${empty editUser or editUser.role eq 'STUDENT' ? 'selected' : ''}>Thành viên</option><option value="LIBRARIAN" ${editUser.role eq 'LIBRARIAN' ? 'selected' : ''}>Thủ thư</option><option value="ADMIN" ${editUser.role eq 'ADMIN' ? 'selected' : ''}>Quản trị viên</option></select></label>
								</div>
								<div class="form-actions"><c:if test="${not empty editUser}"><a class="button secondary" href="${pageContext.request.contextPath}/admin/users">Hủy</a></c:if><button class="button primary" type="submit">${empty editUser ? 'Tạo tài khoản' : 'Lưu thay đổi'}</button></div>
							</form>
						</div>
					</c:if>

					</section>
			</div>
			</div>
		</main>
		<footer class="footer">
			<div>
				<span><i class="bi bi-book-half"></i> Thư Viện Sách</span>
				<p>Kết nối tri thức. Nuôi dưỡng tương lai.</p>
			</div>
			<p>
				Created by <strong>Ngô Đức Hải</strong><span
					class="footer-separator"> · </span>24211TT2856
			</p>
			<span class="footer-year">© 2026 Thư Viện Sách</span>
		</footer>
	</div>
	<script src="${pageContext.request.contextPath}/static/app.js"></script>
</body>
</html>
