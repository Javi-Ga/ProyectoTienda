<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.starcompara.model.Producto" %>
<%@ page import="com.starcompara.model.Categoria" %>
<%
    List<Producto> productos = (List<Producto>) request.getAttribute("productos");
    List<Categoria> categorias = (List<Categoria>) request.getAttribute("categorias");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Catálogo - StarCompara</title>
</head>
<body>
    <nav>
        <a href="<%= request.getContextPath() %>/">Inicio</a> |
        <a href="<%= request.getContextPath() %>/catalogo">Catálogo</a> |
        <a href="<%= request.getContextPath() %>/carrito">Carrito</a>
    </nav>
    <hr>

    <h1>Catálogo de Productos</h1>

    <form action="<%= request.getContextPath() %>/catalogo" method="get">
        <input type="text" name="q" placeholder="Nombre del producto..." value="<%= request.getParameter("q") != null ? request.getParameter("q") : "" %>">
        <% if (categorias != null && !categorias.isEmpty()) { %>
            <select name="categoriaId">
                <option value="">Todas las categorías</option>
                <% for (Categoria c : categorias) { %>
                    <option value="<%= c.getId() %>"><%= c.getNombre() %></option>
                <% } %>
            </select>
        <% } %>
        <button type="submit">Filtrar</button>
    </form>
    <br>

    <% if (productos == null || productos.isEmpty()) { %>
        <p>No se encontraron productos.</p>
    <% } else { %>
        <table border="1" cellpadding="6" cellspacing="0">
            <thead>
                <tr>
                    <th>Producto</th>
                    <th>Categoría</th>
                    <th>Descripción</th>
                    <th>Ofertas</th>
                </tr>
            </thead>
            <tbody>
                <% for (Producto p : productos) { %>
                    <tr>
                        <td><strong><%= p.getNombre() %></strong></td>
                        <td><%= p.getCategoria() != null ? p.getCategoria().getNombre() : "-" %></td>
                        <td><%= p.getDescripcion() != null ? p.getDescripcion() : "" %></td>
                        <td><a href="<%= request.getContextPath() %>/detalle?id=<%= p.getId() %>">Ver precios</a></td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    <% } %>
</body>
</html>