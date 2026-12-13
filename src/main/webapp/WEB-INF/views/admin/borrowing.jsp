<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="ui" tagdir="/WEB-INF/tags"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Quản Lý Mượn Trả" scope="request" />
<c:set var="activeAdminPage" value="borrowing" scope="request" />
<!DOCTYPE html>
<html lang="vi" data-bs-theme="light">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${pageTitle}—Thư Viện Sách</title>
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
					<span class="brand-icon"><i class="bi bi-book-half"></i></span> <span>Thư
						Viện<span class="brand-light"> Sách</span>
				</span>
				</a>
				<button class="mobile-toggle" type="button"
					aria-label="Mở điều hướng" onclick="toggleMobileNav()">
					<i class="bi bi-list"></i>
				</button>
				<nav class="main-nav" id="mainNav">
					<a href="${pageContext.request.contextPath}/books" class="nav-link"><i
						class="bi bi-journals"></i>Sách</a> <a
						href="${pageContext.request.contextPath}/documents"
						class="nav-link"><i class="bi bi-file-earmark-text"></i>Tài
						liệu số</a> <a href="${pageContext.request.contextPath}/borrow/active"
						class="nav-link"><i class="bi bi-bookmark-check"></i>Đang mượn</a>
					<a href="${pageContext.request.contextPath}/borrow/history"
						class="nav-link"><i class="bi bi-clock-history"></i>Lịch sử</a>
				</nav>
				<div class="account dropdown">
					<button type="button" class="account-button"
						onclick="toggleDropdown('accountDropdown', event)">
						<span class="avatar" aria-hidden="true"><i
							class="bi bi-person-fill"></i></span> <span class="account-info"><strong>${sessionScope.currentUser.fullName}</strong><small>${sessionScope.currentUser.role}</small></span>
						<i class="bi bi-chevron-down"></i>
					</button>
					<div class="dropdown-menu right" id="accountDropdown">
						<a href="${pageContext.request.contextPath}/profile"><i
							class="bi bi-person"></i>Tài khoản</a> <a
							href="${pageContext.request.contextPath}/logout"><i
							class="bi bi-box-arrow-right"></i>Đăng xuất</a>
					</div>
				</div>
			</div>
		</header>
		<main class="admin-shell">
			<aside class="admin-sidebar">
				<div class="admin-sidebar-label">WORKSPACE</div>
				<a
					class="admin-side-link ${activeAdminPage eq 'reports' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/reports"><i
					class="bi bi-graph-up-arrow"></i><span>Thống kê &amp; Báo
						cáo</span></a>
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
					class="bi bi-file-earmark-text"></i><span>Tài liệu số</span></a> <a
					class="admin-side-link ${activeAdminPage eq 'feedback' ? 'active' : ''}"
					href="${pageContext.request.contextPath}/admin/feedback"><i
					class="bi bi-chat-dots"></i><span>Phản hồi</span></a>
				<a class="admin-side-link ${activeAdminPage eq 'reviews' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/reviews"><i class="bi bi-chat-left-text"></i><span>Bình luận</span></a>
				<div class="admin-sidebar-bottom">
					<a href="${pageContext.request.contextPath}/books"><i
						class="bi bi-arrow-left"></i> Về trang thư viện</a>
				</div>
			</aside>
			<div class="admin-content">
				<c:if test="${not empty success}">
					<p class="notice" role="status">
						<c:out value="${success}" />
					</p>
				</c:if>
				<c:if test="${not empty error}">
					<p class="notice" role="alert" style="color: #b91c1c">
						<c:out value="${error}" />
					</p>
				</c:if>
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
						<div class="admin-actions">
							<form method="post" action="${pageContext.request.contextPath}/admin/borrowing/search" style="margin:0">
								<input type="hidden" name="keyword" value="${fn:escapeXml(keyword)}" />
								<button class="button ${overdueOnly ? 'primary' : 'secondary'}" type="submit"
									name="overdueOnly" value="${not overdueOnly}" aria-pressed="${overdueOnly}">
									<i class="bi bi-funnel"></i> ${overdueOnly ? 'Đang lọc quá hạn' : 'Lọc quá hạn'} (${overdueCount})
								</button>
							</form>
							<button type="button" class="button primary"
								data-action="${pageContext.request.contextPath}/borrow/update-by-code"
								onclick="openLoanCode({action: this.dataset.action}, null)">
								<i class="bi bi-keyboard"></i> Nhập mã mượn/trả
							</button>
							<a class="button primary"
								href="${pageContext.request.contextPath}/admin/borrowing/new">Tạo
								phiếu mượn</a>
						</div>
					</div>
					<ui:admin-search page="borrowing" keyword="${keyword}"
						privateSearch="true" overdueOnly="${overdueOnly}"
						placeholder="Tên sách, người mượn, mã phiếu, mã lấy hoặc mã trả" />
					<div class="admin-panel admin-table-wrap">
						<c:if test="${not overdueOnly}">
						<h3>Phiếu chờ lấy sách</h3>
						<c:forEach var="r" items="${pendingRecords}">
							<div class="card">
								<p>
									<a class="text-button" href="${pageContext.request.contextPath}/admin/users/${r.accountId}/history?from=${overdueOnly ? 'overdue' : 'borrowing'}" title="Xem thông tin người dùng"><i class="bi bi-person-circle"></i> <c:out value="${r.accountName}" /></a>
									—
									<c:out value="${r.bookTitle}" />
								</p>
								<form method="post"
									action="${pageContext.request.contextPath}/borrow/pickup/${r.id}"
									onsubmit="return openLoanCode(this,true)">
									<button class="button primary" type="submit">Giao sách</button>
								</form>
							</div>
						</c:forEach>
						</c:if>
						<h3>${overdueOnly ? 'Phiếu mượn quá hạn' : 'Phiếu đang mượn / quá hạn'}</h3>
						<table>
							<thead>
								<tr>
									<th>Người mượn</th>
									<th>Sách</th>
									<th>Ngày mượn</th>
									<th>Hạn trả</th>
									<th>Trạng thái</th>
									<th>Tiền phạt dự kiến</th>
									<th class="align-right">Xử lý</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach var="r" items="${activeRecords}">
									<tr>
										<td><strong><a class="text-button" href="${pageContext.request.contextPath}/admin/users/${r.accountId}/history?from=${overdueOnly ? 'overdue' : 'borrowing'}" title="Xem thông tin người dùng"><i class="bi bi-person-circle"></i> <c:out value="${r.accountName}" /></a></strong>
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
										<td><c:choose><c:when test="${r.overdue}"><fmt:formatNumber value="${estimatedFines[r.id]}" maxFractionDigits="0" /> ₫<div class="admin-mini">2.000 ₫ / ngày trễ</div></c:when><c:otherwise>—</c:otherwise></c:choose></td>
										<td class="align-right"><a class="text-button" href="${pageContext.request.contextPath}/borrow/detail/${r.id}">Xem</a><form
												action="${pageContext.request.contextPath}/admin/borrowing/${r.id}/delete"
												method="post">
												<button class="icon-button danger" type="submit"
													title="Xóa phiếu">
													<i class="bi bi-trash"></i>
												</button>
											</form>
											<a class="text-button"
											href="${pageContext.request.contextPath}/admin/borrowing/${r.id}/edit">Sửa</a>
										<form
												action="${pageContext.request.contextPath}/borrow/return/${r.id}"
												method="post" onsubmit="return openLoanCode(this,false)">
												<button class="button primary" type="submit">Xác
													nhận trả</button>
											</form></td>
									</tr>
								</c:forEach>
								<c:if test="${empty activeRecords}">
									<tr>
										<td colspan="7" class="admin-empty">${overdueOnly ? 'Không có phiếu quá hạn phù hợp.' : 'Không có phiếu mượn đang mở.'}</td>
									</tr>
								</c:if>
							</tbody>
						</table>
					</div>
					<c:if test="${not overdueOnly}">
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
										<td><a class="text-button" href="${pageContext.request.contextPath}/admin/users/${r.accountId}/history?from=${overdueOnly ? 'overdue' : 'borrowing'}" title="Xem thông tin người dùng"><i class="bi bi-person-circle"></i> <c:out value="${r.accountName}" /></a></td>
										<td><c:out value="${r.bookTitle}" /></td>
										<td>${r.borrowDate}</td>
										<td>${empty r.returnDate ? '—' : r.returnDate}</td>
										<td><c:choose>
												<c:when test="${r.overdue}">
													<span class="pill red">Quá hạn</span>
												</c:when>
												<c:when test="${r.pending}">Chờ lấy sách</c:when>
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
											</c:if> <c:if test="${r.fineAmount le 0}">—</c:if></td>
										<td><c:if test="${r.status eq 'ACTIVE'}">${''}<a
													class="text-button"
													href="${pageContext.request.contextPath}/admin/borrowing/${r.id}/edit">Sửa</a>
											</c:if><a class="text-button"
											href="${pageContext.request.contextPath}/borrow/detail/${r.id}">Xem</a>
										<form style="display: inline" method="post"
												action="${pageContext.request.contextPath}/admin/borrowing/${r.id}/delete">
												<button class="text-button danger" type="submit">Xóa</button>
											</form> <c:if test="${r.fineAmount gt 0 and not r.finePaid}">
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
	<div class="modal-backdrop" id="loanCodeModal">
		<section class="modal" role="dialog" aria-modal="true"
			aria-labelledby="loanCodeTitle"
			style="max-width: 420px; padding: 24px">
			<h2 id="loanCodeTitle">Xác nhận</h2>
			<form id="loanCodeForm" method="post">
				<input type="hidden" name="from" value="${overdueOnly ? 'admin-overdue' : 'admin'}" />
				<label for="loanCode">Nhập mã 5 chữ số</label><input id="loanCode"
					name="code" required pattern="[0-9]{5}" maxlength="5"
					inputmode="numeric" autocomplete="off"
					style="width: 100%; margin: 12px 0" />
				<button type="button" class="button secondary"
					onclick="document.getElementById('loanCodeModal').classList.remove('open')">Hủy</button>
				<button class="button primary" type="submit">Xác nhận</button>
			</form>
		</section>
	</div>
	<script>
		function openLoanCode(form, pickup) {
			var modal = document.getElementById('loanCodeModal');
			document.getElementById('loanCodeTitle').textContent = pickup === null ? 'Nhập mã mượn/trả'
					: pickup ? 'Xác nhận giao sách' : 'Xác nhận trả sách';
			document.getElementById('loanCodeForm').action = form.action;
			document.getElementById('loanCode').value = '';
			modal.classList.add('open');
			document.getElementById('loanCode').focus();
			return false;
		}
	</script>
</body>
</html>
