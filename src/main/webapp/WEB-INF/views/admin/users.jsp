<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="ui" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Quản Lý Người Dùng" scope="request" />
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
					<c:if test="${isLoggedIn}">
						<a href="${pageContext.request.contextPath}/borrow/active"
							class="nav-link"><i class="bi bi-bookmark-check"></i>Đang
							mượn</a>
						<a href="${pageContext.request.contextPath}/borrow/history"
							class="nav-link"><i class="bi bi-clock-history"></i>Lịch sử</a>
						<c:if test="${canManage}">
							<a href="${pageContext.request.contextPath}/admin"
								class="nav-link"><i class="bi bi-grid"></i>Trung tâm quản
								trị</a>
						</c:if>
					</c:if>
				</nav>
				<div class="account dropdown">
					<c:choose>
						<c:when test="${isLoggedIn}">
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
						<h1>Người dùng</h1>
						<p>Quản lý và theo dõi hoạt động thư viện.</p>
						
							
						
					</div>
					
					<span class="pill blue"><i class="bi bi-shield-check"></i>
						${account.role}</span>
				</div>
				<section id="users" class="admin-section">
					<div class="admin-section-head">
						<div>
							<div class="eyebrow">TÀI KHOẢN & PHÂN QUYỀN</div>
							<h2>Quản lý người dùng</h2>
							<p>Tra cứu lịch sử, thăng cấp thủ thư, hạ cấp hoặc khóa tài
								khoản.</p>
						</div>
						
						<div class="admin-actions">
						<span class="pill blue">${fn:length(users)} tài khoản</span>
							<a class="button primary" href="${pageContext.request.contextPath}/admin/users/new">Tạo tài khoản</a>
						</div>
					</div>
					<ui:admin-search page="users" keyword="${keyword}" placeholder="Họ tên, tên đăng nhập, email hoặc mã tài khoản" />
					
					
					<div class="admin-panel admin-table-wrap">
						<table>
							<thead>
								<tr>
									<th>Người dùng</th>
									<th>Email</th>
									<th>Vai trò</th>
									<th>Trạng thái</th>
									<th class="align-right">Hành động</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach var="u" items="${users}">
									<tr>
										<td><strong><c:out value="${u.fullName}" /></strong>
										<div class="admin-mini">
												@
												<c:out value="${u.username}" />
											</div></td>
										<td><c:out value="${empty u.email ? '—' : u.email}" /></td>
										<td><span
											class="pill ${u.admin ? 'blue' : (u.librarian ? 'amber' : 'green')}">${u.role}</span></td>
										<td><span class="pill ${u.active ? 'green' : 'gray'}">${u.active ? 'Hoạt động' : 'Đã khóa'}</span></td>
										<td class="align-right"><div class="admin-actions">
												<a class="text-button"
													href="${pageContext.request.contextPath}/admin/users/${u.id}/edit">Sửa</a><a class="text-button" href="${pageContext.request.contextPath}/admin/users/${u.id}/history">Lịch
													sử</a>
												<c:if test="${isAdmin and u.role eq 'STUDENT'}">
													<form method="post"
														action="${pageContext.request.contextPath}/admin/users/${u.id}/promote">
														<button class="icon-button" title="Thăng cấp thủ thư">
															<i class="bi bi-arrow-up-circle"></i>
														</button>
													</form>
												</c:if>
												<c:if test="${isAdmin and u.role eq 'LIBRARIAN'}">
													<form method="post"
														action="${pageContext.request.contextPath}/admin/users/${u.id}/demote">
														<button class="icon-button" title="Hạ cấp thành viên">
															<i class="bi bi-arrow-down-circle"></i>
														</button>
													</form>
												</c:if>
												<c:if
													test="${isAdmin and u.role ne 'ADMIN' and u.active}">
													<form method="post"
														action="${pageContext.request.contextPath}/admin/users/${u.id}/delete"
														onsubmit="return confirm('Vô hiệu hóa tài khoản này?')">
														<button class="icon-button danger" title="Khóa tài khoản">
															<i class="bi bi-person-x"></i>
														</button>
													</form>
												</c:if>
												<c:if
													test="${isAdmin and u.role ne 'ADMIN' and not u.active}">
													<form method="post"
														action="${pageContext.request.contextPath}/admin/users/${u.id}/activate">
														<button class="icon-button" title="Kích hoạt lại">
															<i class="bi bi-person-check"></i>
														</button>
													</form>
												</c:if>
											</div></td>
									</tr>
								</c:forEach>
							</tbody>
						</table>
					</div>
					<c:if test="${not isAdmin}">
						<p class="admin-mini" style="margin-top: 10px">Chỉ ADMIN mới
							có quyền thay đổi vai trò hoặc vô hiệu hóa tài khoản.</p>
					</c:if>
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
