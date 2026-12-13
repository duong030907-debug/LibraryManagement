<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Quản lý bình luận" scope="request" />
<c:set var="activeAdminPage" value="reviews" scope="request" />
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
<div class="admin-content-top"><div><span class="eyebrow">LIBRARY CONTROL CENTER</span><h1>Quản lý bình luận</h1><p>Xem, tìm kiếm và kiểm duyệt bình luận, đánh giá sách.</p></div></div>
<c:if test="${not empty success}"><p class="notice" role="status"><c:out value="${success}"/></p></c:if>
<c:if test="${not empty error}"><p class="notice" role="alert"><c:out value="${error}"/></p></c:if>
<section class="admin-section">
    <div class="admin-section-head"><div><h2>Bình luận và đánh giá</h2><p>${totalReviews} bình luận · ${flaggedReviews} chứa từ tục · ${fn:length(reviewRows)} kết quả</p></div></div>
    <div class="admin-panel" style="margin-bottom:16px">
        <form method="get" action="${pageContext.request.contextPath}/admin/reviews" style="display:flex;align-items:center;flex-wrap:wrap;gap:10px">
            <label class="search-field" style="flex:1;min-width:200px"><i class="bi bi-search"></i><input type="search" name="q" aria-label="Tìm bình luận" placeholder="Tìm nội dung, người viết, tên sách..." value="${fn:escapeXml(q)}"/></label>
            <button class="button secondary" type="submit" name="profanity" value="${profanity}"><i class="bi bi-search"></i> Tìm kiếm</button>
            <button class="button ${profanity ? 'primary' : 'secondary'}" type="submit" name="profanity" value="${not profanity}" aria-pressed="${profanity}"><i class="bi bi-funnel"></i> ${profanity ? 'Đang lọc từ tục' : 'Lọc từ tục'} (${flaggedReviews})</button>
            <c:if test="${profanity or not empty q}"><a class="button secondary" href="${pageContext.request.contextPath}/admin/reviews">Đặt lại</a></c:if>
        </form>
        <p class="muted" style="margin-top:10px">Bộ lọc dựa trên danh sách từ khóa, không tự động xóa bình luận.</p>
    </div>
    <div class="admin-panel admin-table-wrap">
        <table>
            <thead><tr><th>Sách</th><th>Người viết</th><th>Bình luận</th><th>Điểm</th><th>Ngày gửi</th><th>Thao tác</th></tr></thead>
            <tbody>
                <c:forEach var="row" items="${reviewRows}">
                    <tr>
                        <td><c:choose><c:when test="${row.bookExists}"><a href="${pageContext.request.contextPath}/books/${row.review.bookId}/detail"><c:out value="${row.bookTitle}"/></a></c:when><c:otherwise><c:out value="${row.bookTitle}"/></c:otherwise></c:choose></td>
                        <td><c:out value="${row.review.reviewerName}"/></td>
                        <td style="width:40%;min-width:180px;overflow-wrap:anywhere">
                            <c:if test="${row.flagged}"><span class="pill amber"><i class="bi bi-exclamation-triangle"></i> Chứa từ tục</span></c:if>
                            <p style="white-space:pre-wrap;overflow-wrap:anywhere;margin:6px 0"><c:out value="${row.review.comment}"/></p>
                        </td>
                        <td><span class="pill blue">${row.review.rating}/10</span></td>
                        <td><c:out value="${row.review.date}"/></td>
                        <td><form method="post" action="${pageContext.request.contextPath}/admin/reviews/${row.review.bookId}/${row.review.accountId}/delete" onsubmit="return confirm('Xóa bình luận và đánh giá này?')">
                            <input type="hidden" name="q" value="${fn:escapeXml(q)}"/>
                            <input type="hidden" name="profanity" value="${profanity}"/>
                            <button class="icon-button danger" type="submit" title="Xóa bình luận" aria-label="Xóa bình luận"><i class="bi bi-trash"></i></button>
                        </form></td>
                    </tr>
                </c:forEach>
                <c:if test="${empty reviewRows}"><tr><td colspan="6" class="admin-empty">${profanity or not empty q ? 'Không có bình luận phù hợp.' : 'Chưa có bình luận.'}</td></tr></c:if>
            </tbody>
        </table>
    </div>
</section>
</div></main>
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
