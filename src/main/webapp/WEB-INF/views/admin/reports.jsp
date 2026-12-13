<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Thống kê và Báo cáo" scope="request" />
<c:set var="activeAdminPage" value="reports" scope="request" />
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
	href="${pageContext.request.contextPath}/static/app.css?v=20261213-borrow-chart">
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
						<h1>Thống kê &amp; Báo cáo</h1>
						<p>Tổng hợp số liệu, tình trạng kho sách và hiệu suất hoạt động thư viện.</p>
					</div>
					<span class="pill blue"><i class="bi bi-shield-check"></i>
						${account.role}</span>
				</div>
				<section id="reports" class="admin-section">
					<div class="admin-section-head">
						<div>
							<div class="eyebrow">THỐNG KÊ &amp; BÁO CÁO</div>
							<h2>Tổng quan hoạt động thư viện</h2>
							<p>Số liệu được tính trực tiếp từ dữ liệu hiện tại · Tháng ${monthly['month']}</p>
						</div>
					</div>
					<div class="admin-kpis">
						<div class="admin-kpi">
							<small>Lượt mượn tháng này</small><strong>${monthly['totalBorrows']}</strong>
						</div>
						<div class="admin-kpi">
							<small>Lượt trả tháng này</small><strong>${monthly['totalReturns']}</strong>
						</div>
						<div class="admin-kpi">
							<small>Phiếu quá hạn</small><strong><a href="${pageContext.request.contextPath}/admin/borrowing?overdueOnly=true">${monthly['currentOverdue']}</a></strong>
						</div>
						<div class="admin-kpi">
							<small>Tiền phạt đã thu</small><strong style="font-size: 21px"><fmt:formatNumber
									value="${revenue['totalFinesCollected']}" maxFractionDigits="0" />
								₫</strong>
						</div>
					</div>
					<div class="admin-panel borrow-chart-panel">
    <div class="borrow-chart-heading">
        <div><h3>Lượt mượn sách trong tháng</h3><p>Tổng lượt mượn: <strong>${chartTotal}</strong> · Không tính phiếu chưa lấy sách.</p></div>
        <form method="get" action="${pageContext.request.contextPath}/admin/reports" class="borrow-chart-filter">
            <label for="chartMonth">Tháng / năm</label>
            <input id="chartMonth" type="month" name="month" value="${chartMonth}" required />
            <button class="button secondary" type="submit">Xem thống kê</button>
        </form>
    </div>
    <c:if test="${not empty chartError}"><p class="muted"><c:out value="${chartError}"/></p></c:if>
    <c:if test="${chartTotal eq 0}"><p class="muted">Không có lượt mượn trong tháng này.</p></c:if>
    <div class="borrow-chart" role="group" aria-label="Biểu đồ lượt mượn theo tuần">
        <c:forEach var="week" items="${chartWeeks}">
            <div class="borrow-chart-column">
                <div class="borrow-chart-track">
                    <div class="borrow-chart-bar" style="height:${week.percent}%">
                        <strong class="borrow-chart-value">${week.count}</strong>
                    </div>
                </div>
                <strong>${week.label}</strong>
                <small>Ngày ${week.days}</small>
            </div>
        </c:forEach>
    </div>
</div>
<div class="admin-panel admin-table-wrap" style="margin-top: 16px">
						<h3>Tình trạng kho sách</h3>
						<table>
							<thead><tr><th>Chỉ tiêu</th><th>Số lượng</th><th>Ý nghĩa</th></tr></thead>
							<tbody>
								<tr><td>Tổng đầu sách</td><td><strong>${inventory['totalTitles']}</strong></td><td>Đầu sách trong danh mục</td></tr>
								<tr><td>Tổng số bản sách</td><td><strong>${inventory['totalCopies']}</strong></td><td>Toàn bộ bản sách</td></tr>
								<tr><td>Sách còn sẵn</td><td><strong>${inventory['availableCopies']}</strong></td><td>Có thể cho mượn</td></tr>
								<tr><td>Sách đang được mượn</td><td><strong>${inventory['borrowedCopies']}</strong></td><td>Đang lưu hành</td></tr>
								<tr><td>Tài khoản người dùng</td><td><strong>${fn:length(users)}</strong></td><td>Tất cả vai trò</td></tr>
								<tr><td>Tài liệu số</td><td><strong>${fn:length(documents)}</strong></td><td>Tài liệu đã tải lên</td></tr>
							</tbody>
						</table>
					</div>

					<div class="admin-panel admin-table-wrap" style="margin-top: 16px">
						<h3>Top sách được mượn nhiều</h3>
						<table>
							<thead>
								<tr>
									<th>#</th>
									<th>Tên sách</th>
									<th>Tác giả</th>
									<th>Lượt mượn</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach var="stat" items="${mostBorrowed}" varStatus="i">
									<tr>
										<td>${i.count}</td>
										<td><strong><c:out value="${stat['title']}" /></strong></td>
										<td><c:out value="${stat['author']}" /></td>
										<td>${stat['borrowCount']}</td>
									</tr>
								</c:forEach>
								<c:if test="${empty mostBorrowed}">
									<tr>
										<td colspan="4" class="admin-empty">Chưa có dữ liệu.</td>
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
