<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Lịch Sử Mượn Sách" scope="request" />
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
	href="${pageContext.request.contextPath}/static/app.css">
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
				<c:if test="${isLoggedIn}"><a href="${pageContext.request.contextPath}/feedback" class="nav-link"><i class="bi bi-chat-dots"></i>Phản hồi</a></c:if>
</nav>
				<div class="account dropdown">
					<c:choose>
						<c:when test="${isLoggedIn}">
							<button type="button" class="account-button"
								onclick="toggleDropdown('accountDropdown', event)">
								<span class="avatar">${sessionScope.currentUser.fullName}</span><span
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

		<main class="main-container">
			<c:if test="${not empty success}">
				<p class="notice" role="status"><c:out value="${success}" /></p>
			</c:if>
			<c:if test="${not empty error}">
				<p class="notice" role="alert" style="color: #b91c1c"><c:out value="${error}" /></p>
			</c:if>
			<div class="breadcrumb">
				<i class="bi bi-house-door"></i> <span>/</span> <span>Lịch sử</span>
			</div>

			<div class="page-heading">
				<div>
					<div class="eyebrow">HÀNH TRÌNH TRI THỨC</div>
					<h1>Lịch sử mượn sách</h1>
					<p>Nhìn lại những cuốn sách đã đồng hành cùng bạn.</p>
				</div>
				<a href="${pageContext.request.contextPath}/borrow/active"
					class="button secondary"> <i class="bi bi-bookmark-check"></i>
					Sách đang mượn
				</a>
			</div>

			<div class="filter-panel">
				<form action="${pageContext.request.contextPath}/borrow/history"
					method="get" class="search-field">
					<i class="bi bi-search"></i> <input type="text" name="q"
						aria-label="Tìm kiếm"
						placeholder="Tên sách<c:if test="${canManage}">,tên người dùng</c:if> hoặc mã"
						value="${fn:escapeXml(q)}" />
					<c:if test="${not empty q}">
						<a href="${pageContext.request.contextPath}/borrow/history"
							aria-label="Xóa tìm kiếm"
							style="color: #8a96a8; display: inline-flex;"> <i
							class="bi bi-x"></i>
						</a>
					</c:if>
				</form>
				<c:if test="${canManage}">
					<button type="button" class="button primary"
						data-action="${pageContext.request.contextPath}/borrow/update-by-code"
						onclick="openLoanCode({action: this.dataset.action}, null)">
						<i class="bi bi-keyboard"></i> Nhập mã mượn/trả
					</button>
				</c:if>
			</div>

			<c:if test="${not empty records}">
				<div class="table-panel">
					<table>
						<thead>
							<tr>
								<th>#</th>
								<th>Tên sách</th><c:if test="${canManage}"><th>Người mượn</th></c:if>
								<th>Ngày mượn</th>
								<th>Hạn trả</th>
								<th>Ngày trả</th>
								<th>Trạng thái</th>
								<th>Tiền phạt</th>
								<th class="align-right">Hành động</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach var="r" items="${records}" varStatus="s">
								<tr>
									<td>#${r.id}</td>
									<td class="table-title"><c:out value="${r.book.title}" />
										<div class="muted" style="margin-top: 3px;">
											<c:out value="${r.book.author}" />
										</div></td>
									<c:if test="${canManage}"><td><c:out value="${r.accountName}"/></td></c:if><td>${r.borrowDate}</td>
									<td>${r.dueDate}</td>
									<td>${empty r.returnDate ? '—' : r.returnDate}</td>
									<td><c:choose>
											<c:when test="${r.pending}">Chờ lấy sách</c:when>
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
												<span class="pill ${r.finePaid ? 'green' : 'red'}"> <fmt:formatNumber
														value="${r.fineAmount}" type="number"
														maxFractionDigits="0" /> ₫ (${r.finePaid ? 'Đã nộp' : 'Chưa nộp'})
												</span>
											</c:when>
											<c:otherwise>—</c:otherwise>
										</c:choose></td>
									<td class="align-right">
										<div
											style="display: inline-flex; gap: 8px; align-items: center;">
											<a
												href="${pageContext.request.contextPath}/borrow/detail/${r.id}"
												class="text-button"> <i class="bi bi-eye"></i> Chi tiết
											</a>
											<c:if test="${r.returned and r.accountId eq account.id}"><a class="text-button" href="${pageContext.request.contextPath}/books/${r.bookId}/detail"><i class="bi bi-star"></i> Đánh giá</a></c:if><c:if test="${canManage and r.pending}"><form method="post" action="${pageContext.request.contextPath}/borrow/pickup/${r.id}" onsubmit="return openLoanCode(this,true)"><button class="button primary" type="submit">Giao sách</button></form></c:if><c:if test="${canManage and r.status eq 'ACTIVE'}"><form method="post" action="${pageContext.request.contextPath}/borrow/return/${r.id}" onsubmit="return openLoanCode(this,false)"><button class="button primary" type="submit">Trả sách</button></form></c:if><c:if test="${r.fineAmount > 0 and not r.finePaid}">
												<form
													action="${pageContext.request.contextPath}/borrow/pay-fine/${r.id}"
													method="post" style="margin: 0; display: inline;"
													onsubmit="return confirm('Xác nhận thanh toán tiền phạt?')">
													<button type="submit" class="button soft"
														style="min-height: 30px; padding: 5px 10px;">
														<i class="bi bi-cash-coin"></i> Nộp phạt
													</button>
												</form>
											</c:if>
										</div>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</div>
			</c:if>

			<c:if test="${empty records}">
				<div class="empty-state panel">
					<i class="bi bi-clock-history"></i>
					<h3>Chưa có lịch sử mượn nào</h3>
					<p>Những cuốn sách bạn mượn sẽ được lưu lại tại đây.</p>
					<a href="${pageContext.request.contextPath}/books"
						class="button primary"> Khám phá kho sách </a>
				</div>
			</c:if>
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
<div class="modal-backdrop" id="loanCodeModal"><section class="modal" role="dialog" aria-modal="true" aria-labelledby="loanCodeTitle" style="max-width:420px;padding:24px"><h2 id="loanCodeTitle">Xác nhận</h2><form id="loanCodeForm" method="post"><input type="hidden" name="from" value="history"/><label for="loanCode">Nhập mã 5 chữ số</label><input id="loanCode" name="code" required pattern="[0-9]{5}" maxlength="5" inputmode="numeric" autocomplete="off" style="width:100%;margin:12px 0"/><button type="button" class="button secondary" onclick="document.getElementById('loanCodeModal').classList.remove('open')">Hủy</button> <button class="button primary" type="submit">Xác nhận</button></form></section></div>
<script>function openLoanCode(form, pickup){var modal=document.getElementById('loanCodeModal');document.getElementById('loanCodeTitle').textContent=pickup===null?'Nhập mã mượn/trả':pickup?'Xác nhận giao sách':'Xác nhận trả sách';document.getElementById('loanCodeForm').action=form.action;document.getElementById('loanCode').value='';modal.classList.add('open');document.getElementById('loanCode').focus();return false;}</script></body>
</html>
