<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="com.starcompara.dao.ProductoDAO" %>
<%@ page import="com.starcompara.model.Producto" %>
<%@ page import="com.starcompara.model.Usuario" %>
<%
    Usuario usuarioLogueado = (Usuario) session.getAttribute("usuario");
    String busqueda = request.getParameter("q");
    String errorBD = null;
    List<Producto> productos = new ArrayList<>();

    try {
        ProductoDAO productoDAO = new ProductoDAO();
        productos = (busqueda != null && !busqueda.isBlank())
                ? productoDAO.buscarPorNombre(busqueda.trim())
                : productoDAO.listarTodos();
    } catch (Throwable t) {
        Throwable causa = (t.getCause() != null) ? t.getCause() : t;
        errorBD = causa.getClass().getSimpleName() + ": " + causa.getMessage();
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>StarCompara - Inicio</title>
</head>
<body>
    <nav>
        <a href="<%= request.getContextPath() %>/">Inicio</a> |
        <a href="<%= request.getContextPath() %>/catalogo">Catálogo</a> |
        <a href="<%= request.getContextPath() %>/carrito">Carrito</a> |
        <% if (usuarioLogueado == null) { %>
            <a href="<%= request.getContextPath() %>/login">Iniciar sesión</a> |
            <a href="<%= request.getContextPath() %>/registro">Registrarse</a>
        <% } else { %>
            <span>Hola, <strong><%= usuarioLogueado.getNombre() %></strong></span> |
            <% if (usuarioLogueado.getRol() == Usuario.Rol.ADMIN) { %>
                <a href="<%= request.getContextPath() %>/admin/ofertas">Panel Admin</a> |
            <% } %>
            <a href="<%= request.getContextPath() %>/logout">Cerrar sesión</a>
        <% } %>
    </nav>
    <hr>

    <h1>StarCompara - Comparador de Precios</h1>

    <% if (errorBD != null) { %>
        <p style="color: red; border: 1px solid red; padding: 8px;">
            <strong>Error de conexión con la base de datos:</strong> <%= errorBD %>
        </p>
    <% } %>

    <form action="<%= request.getContextPath() %>/" method="get">
        <input type="text" name="q" value="<%= busqueda != null ? busqueda : "" %>" placeholder="Buscar producto...">
        <button type="submit">Buscar</button>
        <a href="<%= request.getContextPath() %>/">Ver todos</a>
    </form>

    <h2>Productos destacados (<%= productos.size() %>)</h2>
    <table border="1" cellpadding="6" cellspacing="0">
        <thead>
            <tr>
                <th>Nombre</th>
                <th>Categoría</th>
                <th>Acción</th>
            </tr>
        </thead>
        <tbody>
            <% for (Producto p : productos) { %>
                <tr>
                    <td><%= p.getNombre() %></td>
                    <td><%= p.getCategoria() != null ? p.getCategoria().getNombre() : "-" %></td>
                    <td><a href="<%= request.getContextPath() %>/detalle?id=<%= p.getId() %>">Comparar ofertas</a></td>
                </tr>
            <% } %>
        </tbody>
    </table>
</body>
</html>