<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="activeAdminPage" value="${fromBorrowing ? 'borrowing' : 'users'}" scope="request" />
<c:set var="pageTitle" value="Thông tin người dùng"
	scope="request" />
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
				<div class="breadcrumb">
					<i class="bi bi-house-door"></i> <span>/</span> <a href="${pageContext.request.contextPath}${fromBorrowing ? '/admin/borrowing' : '/admin/users'}${fromOverdue ? '?overdueOnly=true' : ''}">${fromBorrowing ? 'Mượn và trả' : 'Người dùng'}</a> <span>/</span> <span>Thông tin người dùng</span>
				</div>

				<div class="page-heading">
					<div>
						<div class="eyebrow">HÀNH TRÌNH TRI THỨC</div>
						<h1>
							Thông tin người dùng —
							<c:out value="${targetUser.fullName}" />
						</h1>
						<p>
							Danh sách các lượt mượn sách của tài khoản <strong><c:out
									value="${targetUser.username}" /></strong> (${fn:length(records)} bản
							ghi).
						</p>
					</div>
					<a href="${pageContext.request.contextPath}${fromBorrowing ? '/admin/borrowing' : '/admin/users'}${fromOverdue ? '?overdueOnly=true' : ''}"
						class="button secondary"> <i class="bi bi-arrow-left"></i>
						Quay lại
					</a>
				</div>

				<section class="admin-section">
					<div class="admin-panel profile-panel">
						<h2><i class="bi bi-person-vcard"></i> Thông tin tài khoản</h2>
						<dl>
							<div><dt>Mã người dùng</dt><dd>#${targetUser.id}</dd></div>
							<div><dt>Họ và tên</dt><dd><c:out value="${targetUser.fullName}" /></dd></div>
							<div><dt>Tên đăng nhập</dt><dd><c:out value="${targetUser.username}" /></dd></div>
							<div><dt>Email</dt><dd><c:out value="${empty targetUser.email ? '—' : targetUser.email}" /></dd></div>
							<div><dt>Vai trò</dt><dd><c:out value="${targetUser.role}" /></dd></div>
							<div><dt>Trạng thái</dt><dd><span class="pill ${targetUser.active ? 'green' : 'red'}">${targetUser.active ? 'Hoạt động' : 'Vô hiệu hóa'}</span></dd></div>
							<div><dt>Ngày tạo tài khoản</dt><dd><c:out value="${empty createdDate ? '—' : createdDate}" /></dd></div>
						</dl>
					</div>
					<div class="admin-kpis" style="margin:16px 0">
						<div class="admin-kpi"><small>Chờ lấy sách</small><strong>${pendingCount}</strong></div>
						<div class="admin-kpi"><small>Đang mượn</small><strong>${activeCount}</strong></div>
						<div class="admin-kpi"><small>Quá hạn (trong số đang mượn)</small><strong>${userOverdueCount}</strong></div>
						<div class="admin-kpi"><small>Tiền phạt chưa thu</small><strong><fmt:formatNumber value="${unpaidFine}" maxFractionDigits="0" /> ₫</strong></div>
					</div>
					<h2>Lịch sử mượn trả</h2>
				</section>
				<c:if test="${not empty records}">
					<div class="table-panel">
						<table>
							<thead>
								<tr>
									<th>#</th>
									<th>Tên sách</th>
									<th>Ngày mượn</th>
									<th>Hạn trả</th>
									<th>Ngày trả</th>
									<th>Trạng thái</th>
									<th>Tiền phạt</th>
									<th class="align-right">Chi tiết</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach var="r" items="${records}" varStatus="s">
									<tr>
										<td>${s.index + 1}</td>
										<td class="table-title"><c:out value="${r.book.title}" />
											<div class="muted" style="margin-top: 3px;">
												<c:out value="${r.book.author}" />
											</div></td>
										<td>${r.borrowDate}</td>
										<td>${r.dueDate}</td>
										<td>${empty r.returnDate ? '—' : r.returnDate}</td>
										<td><c:choose>
												<c:when test="${r.pending}"><span class="pill amber">Chờ lấy sách</span></c:when>
												<c:when test="${r.status eq 'ACTIVE' and r.overdue}">
													<span class="pill red">Quá hạn</span>
												</c:when>
												<c:when test="${r.status eq 'ACTIVE'}">
													<span class="pill blue">Đang mượn</span>
												</c:when>
												<c:when test="${r.status eq 'RETURNED'}">
													<span class="pill green">Đã trả</span>
												</c:when>
												<c:when test="${r.status eq 'RETURNED_LATE'}">
													<span class="pill amber">Trả trễ</span>
												</c:when>
											</c:choose></td>
										<td><c:choose>
												<c:when test="${r.fineAmount > 0}">
													<span class="pill ${r.finePaid ? 'green' : 'red'}">
														<fmt:formatNumber value="${r.fineAmount}" type="number"
															maxFractionDigits="0" /> ₫
													</span>
												</c:when>
												<c:otherwise>—</c:otherwise>
											</c:choose></td>
										<td class="align-right"><a
											href="${pageContext.request.contextPath}/borrow/detail/${r.id}"
											class="text-button"> <i class="bi bi-eye"></i> Xem
										</a></td>
									</tr>
								</c:forEach>
							</tbody>
						</table>
					</div>
				</c:if>

				<c:if test="${empty records}">
					<div class="empty-state panel">
						<i class="bi bi-clock-history"></i>
						<h3>Người dùng này chưa có lịch sử mượn</h3>
						<p>Các lượt mượn sách của thành viên sẽ hiển thị tại đây.</p>
					</div>
				</c:if>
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
