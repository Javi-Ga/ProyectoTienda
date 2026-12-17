<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>StarCompara - Catálogo</title>
    <style>
        body { font-family: sans-serif; margin: 0; padding: 16px; background: #f5f6f8; }
        nav a { margin-right: 12px; }
        .rejilla { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 16px; }
        .producto { background: #fff; border: 1px solid #ddd; border-radius: 8px; padding: 12px; }
        .producto img { width: 100%; height: 160px; object-fit: contain; }
        .precio { font-size: 1.3em; font-weight: bold; }
    </style>
</head>
<body>
    <nav>
        <a href="${ctx}/catalogo">Catálogo</a>
        <c:choose>
            <c:when test="${empty sessionScope.usuario}">
                <a href="${ctx}/login">Iniciar sesión</a>
                <a href="${ctx}/registro">Crear cuenta</a>
            </c:when>
            <c:otherwise>
                <a href="${ctx}/logout">Cerrar sesión</a>
            </c:otherwise>
        </c:choose>
    </nav>

    <h1>Catálogo</h1>

    <form action="${ctx}/catalogo" method="get">
        <input type="search" name="q" value="<c:out value='${busquedaActual}'/>" placeholder="Buscar producto">
        <button type="submit">Buscar</button>
    </form>

    <c:if test="${empty productos}">
        <p>No se han encontrado productos.</p>
    </c:if>

    <div class="rejilla">
        <c:forEach var="p" items="${productos}">
            <%-- Precio más bajo entre las ofertas con stock --%>
            <c:set var="mejor" value="${null}" />
            <c:forEach var="o" items="${p.ofertas}">
                <c:if test="${o.stock > 0 and (empty mejor or o.precio < mejor.precio)}">
                    <c:set var="mejor" value="${o}" />
                </c:if>
            </c:forEach>

            <div class="producto">
                <c:if test="${not empty p.imagenUrl}">
                    <img src="${ctx}/assets<c:out value='${p.imagenUrl}'/>" alt="<c:out value='${p.nombre}'/>">
                </c:if>
                <h2><c:out value="${p.nombre}"/></h2>
                <p><c:out value="${p.categoria.nombre}"/></p>
                <p><c:out value="${p.descripcion}"/></p>
                <c:choose>
                    <c:when test="${not empty mejor}">
                        <p class="precio">Desde <fmt:formatNumber value="${mejor.precio}" minFractionDigits="2" maxFractionDigits="2"/> €</p>
                        <p>en <c:out value="${mejor.tienda.nombre}"/></p>
                    </c:when>
                    <c:otherwise>
                        <p>Sin stock</p>
                    </c:otherwise>
                </c:choose>
            </div>
        </c:forEach>
    </div>
</body>
</html>
