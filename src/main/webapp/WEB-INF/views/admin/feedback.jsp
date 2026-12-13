<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Quản lý phản hồi" scope="request" />
<c:set var="activeAdminPage" value="feedback" scope="request" />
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
    <div class="admin-sidebar-bottom"><a href="${pageContext.request.contextPath}/books"><i class="bi bi-arrow-left"></i> Về trang thư viện</a></div>
  </aside>
  <div class="admin-content">
<div class="admin-content-top"><div><span class="eyebrow">LIBRARY CONTROL CENTER</span><h1>Quản lý phản hồi</h1><p>Xem và xử lý phản hồi của bạn đọc.</p></div></div>
<c:if test="${not empty success}"><p class="notice" role="status"><c:out value="${success}"/></p></c:if>
<c:if test="${not empty error}"><p class="notice" role="alert"><c:out value="${error}"/></p></c:if>
    <section class="panel">
        <h2>${canManage ? 'Tất cả phản hồi' : 'Phản hồi của tôi'}</h2>
        <c:if test="${empty feedbackItems}"><p class="muted">Chưa có phản hồi.</p></c:if>
        <c:forEach var="f" items="${feedbackItems}">
            <article style="padding:20px 0;border-bottom:1px solid #e2e8f0">
                <span class="pill ${f.resolved ? 'green' : 'amber'}">${f.resolved ? 'Đã xử lý' : 'Chờ xử lý'}</span>
                <h3 style="overflow-wrap:anywhere">#${f.id} · <c:out value="${f.title}"/></h3>
                <p class="muted"><c:out value="${f.senderName}"/> · ${f.createdAtText}</p>
                <p style="white-space:pre-wrap;overflow-wrap:anywhere"><c:out value="${f.content}"/></p>
                <c:if test="${f.resolved}"><p class="muted">Người xử lý: <c:out value="${f.handledBy}"/></p></c:if>
                <c:if test="${canManage and not f.resolved}">
                    <form method="post" action="${pageContext.request.contextPath}/admin/feedback/${f.id}/resolve">
                        <button class="button secondary" type="submit"><i class="bi bi-check-circle"></i> Đánh dấu đã xử lý</button>
                    </form>
                </c:if>
            </article>
        </c:forEach>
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
