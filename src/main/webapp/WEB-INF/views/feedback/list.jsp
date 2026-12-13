<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:set var="pageTitle" value="Phản hồi" scope="request" />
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
	href="${pageContext.request.contextPath}/static/app.css?v=20261129-book-cover-url">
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
				<c:if test="${isLoggedIn}"><a href="${pageContext.request.contextPath}/feedback" class="nav-link"><i class="bi bi-chat-dots"></i>Phản hồi</a></c:if></nav>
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
    <div class="breadcrumb"><i class="bi bi-house-door"></i> / Phản hồi</div>
    <div class="page-heading"><div><h1>Phản hồi</h1><p>Gửi ý kiến đến quản trị viên và thủ thư.</p></div></div>
    <c:if test="${not empty success}"><p class="notice" role="status"><c:out value="${success}"/></p></c:if>
    <c:if test="${not empty error}"><p class="notice" role="alert"><c:out value="${error}"/></p></c:if>
    <section class="panel" style="margin-bottom:24px">
        <h2>Gửi phản hồi</h2>
        <form method="post" action="${pageContext.request.contextPath}/feedback" style="display:grid;gap:12px;max-width:720px">
            <label for="feedbackTitle">Tiêu đề</label>
            <input id="feedbackTitle" name="title" required maxlength="150" value="${fn:escapeXml(draftTitle)}"/>
            <label for="feedbackContent">Nội dung</label>
            <textarea id="feedbackContent" name="content" required maxlength="2000" rows="5"><c:out value="${draftContent}"/></textarea>
            <button class="button primary" type="submit"><i class="bi bi-send"></i> Gửi phản hồi</button>
        </form>
    </section>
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
                    <form method="post" action="${pageContext.request.contextPath}/feedback/${f.id}/resolve">
                        <button class="button secondary" type="submit"><i class="bi bi-check-circle"></i> Đánh dấu đã xử lý</button>
                    </form>
                </c:if>
            </article>
        </c:forEach>
    </section>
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
