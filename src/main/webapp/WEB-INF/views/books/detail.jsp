<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<c:set var="pageTitle" value="Chi tiết sách" scope="request" />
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
	href="${pageContext.request.contextPath}/static/app.css?v=20261213-detail-grid">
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
			<div class="breadcrumb">
				<a href="${pageContext.request.contextPath}/books">Sách</a> / Chi
				tiết sách
			</div>
			<div class="page-heading">
				<div>
					<h1>
						<c:out value="${book.title}" />
					</h1>
					<p>
						<c:out value="${book.author}" />
					</p>
				</div>
				<a class="button secondary"
					href="${pageContext.request.contextPath}/books">Quay lại kho
					sách</a>
			</div>
			<c:if test="${not empty success}">
				<p class="notice" role="status">
					<c:out value="${success}" />
				</p>
			</c:if>
			<c:if test="${not empty error}">
				<p class="notice" role="alert">
					<c:out value="${error}" />
				</p>
			</c:if>
			<section class="panel book-detail-panel">
				<div class="row book-detail-row">
					<div class="col book-detail-cover">
						<c:set var="themeMod" value="${book.id % 6}" />
						<c:choose>
							<c:when test="${themeMod == 0}">
								<c:set var="coverStyle" value="carnegie" />
							</c:when>
							<c:when test="${themeMod == 1}">
								<c:set var="coverStyle" value="alchemist" />
							</c:when>
							<c:when test="${themeMod == 2}">
								<c:set var="coverStyle" value="thinking" />
							</c:when>
							<c:when test="${themeMod == 3}">
								<c:set var="coverStyle" value="youth" />
							</c:when>
							<c:when test="${themeMod == 4}">
								<c:set var="coverStyle" value="forest" />
							</c:when>
							<c:otherwise>
								<c:set var="coverStyle" value="sapiens" />
							</c:otherwise>
						</c:choose>
						<div class="detail-cover-frame">
							<c:choose>
								<c:when test="${book.hasImage}">
									<img
										src="${not empty book.imagePath ? fn:escapeXml(book.imagePath) : pageContext.request.contextPath.concat('/books/').concat(book.id).concat('/cover')}"
										class="book-cover-img" alt="${fn:escapeXml(book.title)}" />
								</c:when>
								<c:otherwise>
									<div class="book-cover ${coverStyle}">
										<div class="cover-art"></div>
										<div class="cover-top">
											<c:out value="${book.author}" />
										</div>
										<div class="cover-title">
											<c:out value="${book.title}" />
										</div>
										<div class="cover-subtitle">
											<c:out
												value="${empty book.category ? 'THƯ VIỆN SÁCH' : book.category}" />
										</div>
										<div class="cover-publisher">
											<c:out
												value="${empty book.publisher ? 'TỦ SÁCH TRI THỨC' : book.publisher}" />
										</div>
									</div>
								</c:otherwise>
							</c:choose>
						</div>
					</div>
					<div class="col book-detail-info">
						<span class="genre-tag"><c:out value="${book.category}"
								default="Thư viện" /></span>
						<h2>Thông tin sách</h2>
						<dl class="book-detail-meta">
							<dt>ISBN-13</dt>
							<dd><c:out value="${book.isbn}" default="Chưa xác minh" /></dd>
							<dt>Mã nội bộ</dt>
							<dd>#${book.id}</dd>
							<dt>Tác giả</dt>
							<dd>
								<c:out value="${book.author}" />
							</dd>
							<dt>Nhà xuất bản</dt>
							<dd>
								<c:out
									value="${empty book.publisher ? 'Chưa cập nhật' : book.publisher}" />
							</dd>
							<dt>Năm xuất bản</dt>
							<dd>
								<c:out
									value="${empty book.publishYear ? 'Chưa cập nhật' : book.publishYear}" />
							</dd>
							<dt>Số lượng</dt>
							<dd>${book.availableCopies}/${book.totalCopies}bản còn sẵn</dd>
							<dt>Thời hạn mượn</dt>
							<dd>14 ngày</dd>
						</dl>
						<h3>Mô tả</h3>
						<p class="book-detail-description">
							<c:out
								value="${empty book.description ? 'Chưa có mô tả.' : book.description}" />
						</p>
						<div class="book-detail-actions">
							<c:choose>
								<c:when test="${alreadyBorrowed}">
									<button class="button primary" disabled>Đã đăng ký /
										đang mượn</button>
								</c:when>
								<c:when test="${not book.available}">
									<button class="button primary" disabled>Tạm hết bản</button>
								</c:when>
								<c:when test="${isLoggedIn}">
									<form method="post"
										action="${pageContext.request.contextPath}/borrow/request">
										<input type="hidden" name="bookId" value="${book.id}" />
										<button class="button primary" type="submit">
											<i class="bi bi-bookmark-plus"></i> Mượn sách
										</button>
									</form>
								</c:when>
								<c:otherwise>
									<a class="button primary"
										href="${pageContext.request.contextPath}/login">Đăng nhập
										để mượn sách</a>
								</c:otherwise>
							</c:choose>
							<c:if test="${canManage}">
								<a class="button secondary"
									href="${pageContext.request.contextPath}/books/edit/${book.id}">Sửa
									sách</a>
							</c:if>
						</div>
					</div>
				</div>
			</section>
			<section class="panel" style="padding: 24px; margin-bottom: 20px">
				<h2>Bình luận và đánh giá</h2>
				<c:choose>
					<c:when test="${reviewCount gt 0}">
						<p>
							<strong><fmt:formatNumber value="${average}"
									maxFractionDigits="1" />/10</strong> · ${reviewCount} lượt đánh giá
						</p>
					</c:when>
					<c:otherwise>
						<p>Chưa có đánh giá.</p>
					</c:otherwise>
				</c:choose>
				<c:choose>
					<c:when test="${canReview}">
						<form method="post"
							action="${pageContext.request.contextPath}/books/${book.id}/reviews"
							style="display: grid; gap: 12px; max-width: 640px">
							<h3>${empty myReview ? 'Viết đánh giá' : 'Chỉnh sửa đánh giá'}</h3>
							<label for="rating">Điểm (1–10)</label> <input id="rating"
								name="rating" type="number" min="1" max="10" step="1" required
								value="${myReview.rating}" /> <label for="comment">Bình
								luận</label>
							<textarea id="comment" name="comment" rows="4" maxlength="1000"
								required><c:out value="${myReview.comment}" /></textarea>
							<button class="button primary" type="submit">Lưu đánh
								giá</button>
						</form>
					</c:when>
					<c:otherwise>
						<p class="muted">Bạn cần đăng nhập, mượn và trả sách trước khi
							đánh giá.</p>
					</c:otherwise>
				</c:choose>
			</section>
			<section class="panel" style="padding: 24px">
				<h2>Đánh giá của bạn đọc</h2>
				<c:if test="${empty reviews}">
					<p class="muted">Chưa có bình luận.</p>
				</c:if>
				<c:forEach var="review" items="${reviews}">
					<article style="padding: 16px 0; border-bottom: 1px solid #e2e8f0">
						<strong><c:out value="${review.reviewerName}" /></strong> <span
							class="pill blue">${review.rating}/10</span>
						<p class="muted">${review.date}</p>
						<p style="white-space: pre-wrap; overflow-wrap: anywhere">
							<c:out value="${review.comment}" />
						</p>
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
