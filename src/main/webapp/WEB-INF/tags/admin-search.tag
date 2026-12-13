<%@ tag pageEncoding="UTF-8" %>
<%@ attribute name="page" required="true" %>
<%@ attribute name="placeholder" required="true" %>
<%@ attribute name="keyword" required="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:url var="searchUrl" value="/admin/${page}" />
<div class="filter-panel">
    <form action="${searchUrl}" method="get" class="search-field">
        <i class="bi bi-search" aria-hidden="true"></i>
        <input type="text" name="keyword" aria-label="${fn:escapeXml(placeholder)}"
               placeholder="${fn:escapeXml(placeholder)}" value="${fn:escapeXml(keyword)}" />
        <c:if test="${not empty keyword}">
            <a href="${searchUrl}" class="search-clear" aria-label="Xóa tìm kiếm">
                <i class="bi bi-x" aria-hidden="true"></i>
            </a>
        </c:if>
    </form>
</div>
