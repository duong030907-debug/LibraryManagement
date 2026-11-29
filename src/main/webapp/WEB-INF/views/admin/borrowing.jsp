<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Quản Lý Mượn Trả" scope="request" />
<c:set var="activeAdminPage" value="borrowing" scope="request" />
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
						<h1>Mượn và trả</h1>
						<p>Quản lý và theo dõi hoạt động thư viện.</p>
					</div>
					<span class="pill blue"><i class="bi bi-shield-check"></i>
						${account.role}</span>
				</div>
				<section id="borrowing" class="admin-section">
					<div class="admin-section-head">
						<div>
							<div class="eyebrow">LƯU HÀNH SÁCH</div>
							<h2>Quản lý mượn và trả</h2>
							<p>Danh sách phiếu đang mở, quá hạn và toàn bộ lịch sử mượn
								trả.</p>
						</div>
						<span class="pill ${overdueCount gt 0 ? 'red' : 'green'}">${overdueCount}
							quá hạn</span>
					</div>
					<div class="admin-panel" style="margin-bottom:16px">
						<h3>Tạo phiếu mượn thủ công</h3>
						<form action="${pageContext.request.contextPath}/admin/borrowing/create" method="post" class="edit-form">
							<div class="admin-form-grid">
								<label>Người mượn<select name="accountId" required><c:forEach var="u" items="${users}"><c:if test="${u.active and not u.admin}"><option value="${u.id}"><c:out value="${u.fullName}" /> (@<c:out value="${u.username}" />)</option></c:if></c:forEach></select></label>
								<label>Sách<select name="bookId" required><c:forEach var="b" items="${books}"><c:if test="${b.availableCopies gt 0}"><option value="${b.id}"><c:out value="${b.title}" /> — còn ${b.availableCopies}</option></c:if></c:forEach></select></label>
								<label class="wide">Ghi chú<input name="notes" /></label>
							</div><button class="button primary" type="submit">Tạo phiếu mượn</button>
						</form>
					</div>
					<c:if test="${not empty editBorrow}">
						<div class="admin-panel" style="margin-bottom:16px">
							<h3>Sửa phiếu mượn #${editBorrow.id}</h3>
							<form action="${pageContext.request.contextPath}/admin/borrowing/${editBorrow.id}/update" method="post" class="edit-form">
								<label>Hạn trả<input type="date" name="dueDate" required value="${editBorrow.dueDate}" /></label>
								<label>Ghi chú<input name="notes" value="${fn:escapeXml(editBorrow.notes)}" /></label>
								<div class="form-actions"><a class="button secondary" href="${pageContext.request.contextPath}/admin/borrowing">Hủy</a><button class="button primary" type="submit">Lưu</button></div>
							</form>
						</div>
					</c:if>

					<div class="admin-panel admin-table-wrap">
						<h3>Phiếu đang mượn / quá hạn</h3>
						<table>
							<thead>
								<tr>
									<th>Người mượn</th>
									<th>Sách</th>
									<th>Ngày mượn</th>
									<th>Hạn trả</th>
									<th>Trạng thái</th>
									<th class="align-right">Xử lý</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach var="r" items="${activeRecords}">
									<tr>
										<td><strong><c:out value="${r.accountName}" /></strong>
										<div class="admin-mini">
												<c:out value="${r.account.username}" />
											</div></td>
										<td><c:out value="${r.bookTitle}" /></td>
										<td>${r.borrowDate}</td>
										<td>${r.dueDate}</td>
										<td><c:choose>
												<c:when test="${r.overdue}">
													<span class="pill red">Quá hạn ${r.overdueDays} ngày</span>
												</c:when>
												<c:otherwise>
													<span class="pill blue">Đang mượn</span>
												</c:otherwise>
											</c:choose></td>
										<td class="align-right"><form
												action="${pageContext.request.contextPath}/admin/borrowing/${r.id}/delete" method="post"><button class="icon-button danger" type="submit" title="Xóa phiếu"><i class="bi bi-trash"></i></button></form><a class="text-button" href="${pageContext.request.contextPath}/admin/borrowing?editBorrow=${r.id}">Sửa</a><form action="${pageContext.request.contextPath}/borrow/return/${r.id}"
												method="post"
												onsubmit="return confirm('Xác nhận đã nhận lại sách?')">
												<button class="button primary" type="submit">Xác
													nhận trả</button>
											</form></td>
									</tr>
								</c:forEach>
								<c:if test="${empty activeRecords}">
									<tr>
										<td colspan="6" class="admin-empty">Không có phiếu mượn
											đang mở.</td>
									</tr>
								</c:if>
							</tbody>
						</table>
					</div>
					<div class="admin-panel admin-table-wrap" style="margin-top: 16px">
						<h3>Lịch sử mượn trả và tiền phạt</h3>
						<table>
							<thead>
								<tr>
									<th>Người mượn</th>
									<th>Sách</th>
									<th>Mượn</th>
									<th>Trả</th>
									<th>Trạng thái</th>
									<th>Tiền phạt</th>
									<th>Chi tiết</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach var="r" items="${allRecords}">
									<tr>
										<td><c:out value="${r.accountName}" /></td>
										<td><c:out value="${r.bookTitle}" /></td>
										<td>${r.borrowDate}</td>
										<td>${empty r.returnDate ? '—' : r.returnDate}</td>
										<td><c:choose>
												<c:when test="${r.overdue}">
													<span class="pill red">Quá hạn</span>
												</c:when>
												<c:when test="${r.status eq 'ACTIVE'}">
													<span class="pill blue">Đang mượn</span>
												</c:when>
												<c:when test="${r.status eq 'RETURNED_LATE'}">
													<span class="pill amber">Trả trễ</span>
												</c:when>
												<c:otherwise>
													<span class="pill green">Đã trả</span>
												</c:otherwise>
											</c:choose></td>
										<td><c:if test="${r.fineAmount gt 0}">
												<fmt:formatNumber value="${r.fineAmount}"
													maxFractionDigits="0" /> ₫ <c:choose>
													<c:when test="${r.finePaid}">
														<span class="pill green">Đã thu</span>
													</c:when>
													<c:otherwise>
														<span class="pill red">Chưa thu</span>
													</c:otherwise>
												</c:choose>
											</c:if>
											<c:if test="${r.fineAmount le 0}">—</c:if></td>
										<td><c:if test="${r.status eq 'ACTIVE'}">${''}<a class="text-button" href="${pageContext.request.contextPath}/admin/borrowing?editBorrow=${r.id}">Sửa</a></c:if><a class="text-button" href="${pageContext.request.contextPath}/borrow/detail/${r.id}">Xem</a><form style="display:inline" method="post" action="${pageContext.request.contextPath}/admin/borrowing/${r.id}/delete"><button class="text-button danger" type="submit">Xóa</button></form>
										<c:if test="${r.fineAmount gt 0 and not r.finePaid}">
												<form style="display: inline" method="post"
													action="${pageContext.request.contextPath}/borrow/pay-fine/${r.id}">
													<button class="text-button" type="submit">Thu phạt</button>
												</form>
											</c:if></td>
									</tr>
								</c:forEach>
								<c:if test="${empty allRecords}">
									<tr>
										<td colspan="7" class="admin-empty">Chưa có lịch sử mượn.</td>
									</tr>
								</c:if>
							</tbody>
						</table>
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
