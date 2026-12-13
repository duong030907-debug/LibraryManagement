<%@ tag pageEncoding="UTF-8" %>
<%@ attribute name="page" required="true" %>
<%@ attribute name="placeholder" required="true" %>
<%@ attribute name="keyword" required="false" %>
<%@ attribute name="privateSearch" required="false" type="java.lang.Boolean" %>
<%@ attribute name="overdueOnly" required="false" type="java.lang.Boolean" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:url var="searchUrl" value="/admin/${page}"><c:if test="${overdueOnly}"><c:param name="overdueOnly" value="true" /></c:if></c:url>
<c:url var="submitUrl" value="/admin/${page}${privateSearch ? '/search' : ''}" />
<div class="filter-panel">
    <form action="${submitUrl}" method="${privateSearch ? 'post' : 'get'}" class="search-field">
        <c:if test="${overdueOnly}"><input type="hidden" name="overdueOnly" value="true" /></c:if>
        <i class="bi bi-search" aria-hidden="true"></i>
        <input type="text" name="keyword" aria-label="${fn:escapeXml(placeholder)}"
               placeholder="${fn:escapeXml(placeholder)}" value="${fn:escapeXml(keyword)}" autocomplete="off" />
        <c:if test="${not empty keyword}">
            <a href="${searchUrl}" class="search-clear" aria-label="Xóa tìm kiếm">
                <i class="bi bi-x" aria-hidden="true"></i>
            </a>
        </c:if>
    </form>
</div>
