<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="ui" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Quản Lý Kho Sách" scope="request" />
<c:set var="activeAdminPage" value="books" scope="request" />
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
    <a class="brand" href="${pageContext.request.contextPath}/books">
      <span class="brand-icon"><i class="bi bi-book-half"></i></span>
      <span>Thư Viện<span class="brand-light"> Sách</span></span>
    </a>
    <button class="mobile-toggle" type="button" aria-label="Mở điều hướng" onclick="toggleMobileNav()"><i class="bi bi-list"></i></button>
    <nav class="main-nav" id="mainNav">
      <a href="${pageContext.request.contextPath}/books" class="nav-link"><i class="bi bi-journals"></i>Sách</a>
      <a href="${pageContext.request.contextPath}/documents" class="nav-link"><i class="bi bi-file-earmark-text"></i>Tài liệu số</a>
      <a href="${pageContext.request.contextPath}/borrow/active" class="nav-link"><i class="bi bi-bookmark-check"></i>Đang mượn</a>
      <a href="${pageContext.request.contextPath}/borrow/history" class="nav-link"><i class="bi bi-clock-history"></i>Lịch sử</a>
    </nav>
    <div class="account dropdown">
      <button type="button" class="account-button" onclick="toggleDropdown('accountDropdown', event)">
        <span class="avatar" aria-hidden="true"><i class="bi bi-person-fill"></i></span>
        <span class="account-info"><strong>${sessionScope.currentUser.fullName}</strong><small>${sessionScope.currentUser.role}</small></span>
        <i class="bi bi-chevron-down"></i>
      </button>
      <div class="dropdown-menu right" id="accountDropdown">
        <a href="${pageContext.request.contextPath}/profile"><i class="bi bi-person"></i>Tài khoản</a>
        <a href="${pageContext.request.contextPath}/logout"><i class="bi bi-box-arrow-right"></i>Đăng xuất</a>
      </div>
    </div>
  </div>
</header>
<main class="admin-shell">
  <aside class="admin-sidebar">
    <div class="admin-sidebar-label">WORKSPACE</div>
    <a class="admin-side-link ${activeAdminPage eq 'reports' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/reports"><i class="bi bi-graph-up-arrow"></i><span>Thống kê &amp; Báo cáo</span></a>
    <div class="admin-sidebar-label">QUẢN LÝ THƯ VIỆN</div>
    <a class="admin-side-link ${activeAdminPage eq 'books' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/books"><i class="bi bi-book"></i><span>Kho sách</span></a>
    <a class="admin-side-link ${activeAdminPage eq 'borrowing' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/borrowing"><i class="bi bi-arrow-left-right"></i><span>Mượn và trả</span><c:if test="${overdueCount gt 0}"><span class="admin-side-count">${overdueCount}</span></c:if></a>
    <a class="admin-side-link ${activeAdminPage eq 'users' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/users"><i class="bi bi-people"></i><span>Người dùng</span></a>
    <a class="admin-side-link ${activeAdminPage eq 'documents' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/documents"><i class="bi bi-file-earmark-text"></i><span>Tài liệu số</span></a>
    <a class="admin-side-link ${activeAdminPage eq 'feedback' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/feedback"><i class="bi bi-chat-dots"></i><span>Phản hồi</span></a>
    <a class="admin-side-link ${activeAdminPage eq 'reviews' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/reviews"><i class="bi bi-chat-left-text"></i><span>Bình luận</span></a>
    <div class="admin-sidebar-bottom"><a href="${pageContext.request.contextPath}/books"><i class="bi bi-arrow-left"></i> Về trang thư viện</a></div>
  </aside>
  <div class="admin-content">
				<div class="admin-content-top">
					<div>
						<span class="eyebrow">LIBRARY CONTROL CENTER</span>
						<h1>Kho sách</h1>
						<p>Quản lý danh mục sách trong thư viện.</p>
					</div>
					<div class="admin-actions">
						<a class="button primary" href="${pageContext.request.contextPath}/admin/books/new"><i class="bi bi-plus-lg"></i> Thêm sách</a>
						<span class="pill blue"><i class="bi bi-shield-check"></i> ${account.role}</span>
					</div>
				</div>
				<c:if test="${not empty success}"><p class="notice" role="status"><c:out value="${success}"/></p></c:if>
				<c:if test="${not empty error}"><p class="notice" role="alert"><c:out value="${error}"/></p></c:if>
				<section id="books" class="admin-section">
					<div class="admin-section-head">
						<div>
							<div class="eyebrow">DANH MỤC SÁCH</div>
							<h2>Danh mục hiện có</h2>
							<p>Danh sách các sách hiện có trong thư viện.</p>
						</div>
						<span class="pill blue">${fn:length(books)} đầu sách</span>
					</div>
					<ui:admin-search page="books" keyword="${keyword}" placeholder="Tên sách, tác giả, ISBN hoặc mã nội bộ" />
					<div class="admin-panel">
						<div class="admin-table-wrap">
							<table>
								<thead><tr><th style="width:34%">Tên sách</th><th>Tác giả</th><th>Thể loại</th><th>Tồn kho</th><th class="align-right">Thao tác</th></tr></thead>
								<tbody>
									<c:forEach var="b" items="${books}">
										<tr>
										<td>
											<div class="admin-book-title"><c:out value="${b.title}" /></div>
											<div class="admin-mini">ISBN-13: <c:out value="${b.isbn}" default="Chưa xác minh" /></div>
											<div class="admin-mini">Mã nội bộ #${b.id}</div>
										</td>
										<td><c:out value="${b.author}" /></td>
										<td><c:out value="${empty b.category ? 'Chưa phân loại' : b.category}" /></td>
										<td>${b.availableCopies}/${b.totalCopies}</td>
										<td class="align-right"><div class="admin-actions">
											<a class="text-button" href="${pageContext.request.contextPath}/admin/books/${b.id}/edit">Sửa</a>
											<form action="${pageContext.request.contextPath}/admin/books/${b.id}/delete" method="post" onsubmit="return confirm('Xóa sách này?')"><button class="icon-button danger" type="submit" title="Xóa"><i class="bi bi-trash"></i></button></form>
										</div></td>
									</tr>
									</c:forEach>
									<c:if test="${empty books}"><tr><td colspan="5" class="admin-empty">${empty keyword ? 'Chưa có sách nào.' : 'Không tìm thấy sách phù hợp.'}</td></tr></c:if>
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
