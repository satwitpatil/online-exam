<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Registered Students — Admin Console</title>
</head>
<body>
<c:set var="activeMenu" value="students"/>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/admin-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">Registered Students</h5>
                    <div class="text-muted small">View student profiles and overall examination activity</div>
                </div>
            </div>
            <span class="badge badge-soft-primary px-3 py-2">${fn:length(students)} Total</span>
        </header>

        <main class="content-body">
            <div class="panel-card p-3 mb-4">
                <form method="get" action="${pageContext.request.contextPath}/admin/students" class="row g-2">
                    <div class="col-md-10">
                        <input type="text" name="q" class="form-control form-control-sm"
                               value="<c:out value='${searchQuery}'/>"
                               placeholder="Search by name, roll number, email, or department...">
                    </div>
                    <div class="col-md-2 d-flex gap-2">
                        <button type="submit" class="btn btn-primary btn-sm w-100">Search</button>
                        <a href="${pageContext.request.contextPath}/admin/students" class="btn btn-light border btn-sm" title="Reset">
                            <i class="bi bi-x-lg"></i>
                        </a>
                    </div>
                </form>
            </div>

            <div class="panel-card overflow-hidden">
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Student Name</th>
                                <th>Roll Number</th>
                                <th>Department</th>
                                <th>Phone</th>
                                <th>Attempts</th>
                                <th>Avg Score</th>
                                <th>Registered On</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty students}">
                                    <tr>
                                        <td colspan="8" class="text-center text-muted py-5">
                                            <i class="bi bi-people fs-1 d-block mb-2 opacity-50"></i>
                                            No registered students found.
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="s" items="${students}" varStatus="st">
                                        <tr>
                                            <td class="text-muted small">${st.index + 1}</td>
                                            <td>
                                                <div class="fw-semibold small"><c:out value="${s.fullName}"/></div>
                                                <div class="text-muted" style="font-size: 0.78rem;"><c:out value="${s.email}"/></div>
                                            </td>
                                            <td><span class="badge badge-soft-secondary"><c:out value="${s.rollNumber}"/></span></td>
                                            <td class="small"><c:out value="${s.department}"/></td>
                                            <td class="small text-muted">
                                                <c:choose>
                                                    <c:when test="${not empty s.phone}"><c:out value="${s.phone}"/></c:when>
                                                    <c:otherwise>&mdash;</c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="small fw-semibold">${s.examsAttempted}</td>
                                            <td class="small">
                                                <c:choose>
                                                    <c:when test="${s.examsAttempted > 0}">
                                                        <fmt:formatNumber value="${s.averagePercentage}" maxFractionDigits="1"/>%
                                                    </c:when>
                                                    <c:otherwise><span class="text-muted">&mdash;</span></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="small text-muted">
                                                <fmt:formatDate value="${s.createdAt}" pattern="dd MMM yyyy"/>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
