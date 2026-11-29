<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Quản Lý Tài Liệu Số" scope="request" />
<c:set var="activeAdminPage" value="documents" scope="request" />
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
					href="${pageContext.request.contextPath}/admin/books"><i
					class="bi bi-book"></i><span>Kho sách</span></a><a
					class="admin-side-link ${activeAdminPage eq 'borrowing' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/borrowing"><i
					class="bi bi-arrow-left-right"></i><span>Mượn và trả</span></a><a
					class="admin-side-link ${activeAdminPage eq 'users' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/users"><i
					class="bi bi-people"></i><span>Người dùng</span></a><a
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
						<h1>Tài liệu số</h1>
						<p>Quản lý và theo dõi hoạt động thư viện.</p>
					</div>
					<span class="pill blue"><i class="bi bi-shield-check"></i>
						${account.role}</span>
				</div>
				<section id="documents" class="admin-section">
					<div class="admin-section-head">
						<div>
							<div class="eyebrow">TÀI NGUYÊN SỐ</div>
							<h2>Quản lý tài liệu số</h2>
							<p>Đăng tải và quản lý tài liệu PDF, DOC, DOCX (tối đa 50
								MB).</p>
						</div>
						<span class="pill blue">${fn:length(documents)} tài liệu</span>
					</div>
							<c:if test="${not empty editDocument}">
								<div class="admin-panel" style="margin-bottom:16px">
									<h3>Sửa tài liệu</h3>
									<form action="${pageContext.request.contextPath}/admin/documents/${editDocument.id}/update" method="post" enctype="multipart/form-data" class="edit-form">
										<label>Tiêu đề *<input name="title" required value="${fn:escapeXml(editDocument.title)}" /></label>
										<div class="form-row"><label>Tác giả<input name="author" value="${fn:escapeXml(editDocument.author)}" /></label>
											<label>Loại tài liệu<select name="documentType">
												<option value="TEXTBOOK" ${editDocument.documentType eq 'TEXTBOOK' ? 'selected' : ''}>Giáo trình</option>
												<option value="THESIS" ${editDocument.documentType eq 'THESIS' ? 'selected' : ''}>Luận văn / Báo cáo</option>
												<option value="OTHER" ${editDocument.documentType eq 'OTHER' ? 'selected' : ''}>Khác</option>
											</select></label></div>
										<label>Mô tả<textarea name="description" rows="3"><c:out value="${editDocument.description}" /></textarea></label>
										<label>Thay file (không bắt buộc)<input type="file" name="file" accept=".pdf,.doc,.docx" /><small>Để trống để giữ file hiện tại: <c:out value="${editDocument.fileName}" /></small></label>
										<div class="form-actions"><a class="button secondary" href="${pageContext.request.contextPath}/admin/documents">Hủy</a><button class="button primary" type="submit">Lưu tài liệu</button></div>
									</form>
								</div>
							</c:if>

					<div class="admin-two-col">
						<div class="admin-panel">
							<h3>Upload tài liệu mới</h3>
							<form
								action="${pageContext.request.contextPath}/documents/upload"
								method="post" enctype="multipart/form-data" class="edit-form">
								<label>File tài liệu *<input type="file" name="file"
									accept=".pdf,.doc,.docx" required /><small>PDF, DOC,
										DOCX — tối đa 50 MB</small></label> <label>Tiêu đề *<input
									name="title" required placeholder="Tên tài liệu" /></label>
								<div class="form-row">
									<label>Tác giả<input name="author" /></label><label>Loại
										tài liệu<select name="documentType"><option
												value="TEXTBOOK">Giáo trình</option>
											<option value="THESIS">Luận văn / Báo cáo</option>
											<option value="OTHER">Khác</option></select>
									</label>
								</div>
								<label>Mô tả<textarea name="description" rows="3"></textarea></label>
								<button class="button primary" type="submit">
									<i class="bi bi-cloud-upload"></i> Upload tài liệu
								</button>
							</form>
						</div>
						<div class="admin-panel admin-table-wrap">
							<h3>Tài liệu đã đăng</h3>
							<table>
								<thead>
									<tr>
										<th>Tài liệu</th>
										<th>Lượt tải</th>
										<th></th>
									</tr>
								</thead>
								<tbody>
									<c:forEach var="d" items="${documents}">
										<tr>
											<td><strong><c:out value="${d.title}" /></strong>
											<div class="admin-mini">
													<c:out value="${d.fileName}" />
													·
													<c:out value="${d.documentType}" />
												</div></td>
											<td>${d.downloadCount}</td>
											<td><div class="admin-actions">
													<a class="text-button"
														href="${pageContext.request.contextPath}/admin/documents?editDocument=${d.id}">Sửa</a><a class="text-button" href="${pageContext.request.contextPath}/documents/download/${d.id}"
														target="_blank">Mở</a>
													<form method="post"
														action="${pageContext.request.contextPath}/documents/delete/${d.id}"
														onsubmit="return confirm('Xóa tài liệu này?')">
														<button class="icon-button danger" type="submit">
															<i class="bi bi-trash"></i>
														</button>
													</form>
												</div></td>
										</tr>
									</c:forEach>
									<c:if test="${empty documents}">
										<tr>
											<td colspan="3" class="admin-empty">Chưa có tài liệu.</td>
										</tr>
									</c:if>
								</tbody>
							</table>
						</div>
					</div>
				</section>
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
