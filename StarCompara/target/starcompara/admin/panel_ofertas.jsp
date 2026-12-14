<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Panel Admin - ${tienda.nombre}</title>
</head>
<body>
    <nav>
        <a href="${pageContext.request.contextPath}/catalogo">Ver Catálogo Público</a>
    </nav>
    <hr>

    <h1>Panel de Gestión: ${tienda.nombre}</h1>

    <c:if test="${not empty param.ok}">
        <p style="color: green;">Operación realizada: ${param.ok}</p>
    </c:if>
    <c:if test="${not empty param.error}">
        <p style="color: red;">Error: ${param.error}</p>
    </c:if>

    <fieldset>
        <legend>${not empty ofertaEditar ? 'Editar Oferta' : 'Publicar Nueva Oferta'}</legend>

        <form action="${pageContext.request.contextPath}/admin/ofertas" method="post">
            <c:choose>
                <c:when test="${not empty ofertaEditar}">
                    <input type="hidden" name="accion" value="actualizar">
                    <input type="hidden" name="ofertaId" value="${ofertaEditar.id}">
                    <p><strong>Producto:</strong> ${ofertaEditar.producto.nombre}</p>
                </c:when>
                <c:otherwise>
                    <input type="hidden" name="accion" value="crear">
                    <label>Producto:</label>
                    <select name="productoId" required>
                        <c:forEach var="p" items="${productos}">
                            <option value="${p.id}">${p.nombre}</option>
                        </c:forEach>
                    </select>
                </c:otherwise>
            </c:choose>

            <label>Precio (€):</label>
            <input type="number" step="0.01" min="0" name="precio" value="${ofertaEditar.precio}" required>

            <label>Stock:</label>
            <input type="number" min="0" name="stock" value="${ofertaEditar.stock}" required>

            <label>URL Oferta:</label>
            <input type="text" name="urlOferta" value="${ofertaEditar.urlOferta}" placeholder="https://...">

            <button type="submit">${not empty ofertaEditar ? 'Guardar cambios' : 'Crear oferta'}</button>
            <c:if test="${not empty ofertaEditar}">
                <a href="${pageContext.request.contextPath}/admin/ofertas">Cancelar</a>
            </c:if>
        </form>x
    </fieldset>

    <h2>Mis Ofertas Publicadas</h2>

    <table border="1" cellpadding="8" cellspacing="0">
        <thead>
            <tr>
                <th>ID</th>
                <th>Producto</th>
                <th>Precio</th>
                <th>Stock</th>
                <th>Acciones</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="o" items="${ofertas}">
                <tr>
                    <td>${o.id}</td>
                    <td>${o.producto.nombre}</td>
                    <td>${o.precio} €</td>
                    <td>${o.stock}</td>
                    <td>
                        <a href="${pageContext.request.contextPath}/admin/ofertas?accion=editar&id=${o.id}">Editar</a>
                        |
                        <form action="${pageContext.request.contextPath}/admin/ofertas" method="post" style="display:inline;">
                            <input type="hidden" name="accion" value="eliminar">
                            <input type="hidden" name="ofertaId" value="${o.id}">
                            <button type="submit" onclick="return confirm('¿Eliminar esta oferta?');">Eliminar</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
</body>
</html>